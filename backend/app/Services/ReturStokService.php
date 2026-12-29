<?php

namespace App\Services;

use App\Models\DetailTransaksi;
use App\Models\Produk;
use App\Models\Retur;
use App\Models\Transaksi;
use Illuminate\Validation\ValidationException;

class ReturStokService
{
    /**
     * Cek aturan retur. Mengembalikan nominal uang yang dikembalikan (penuh).
     */
    public function validasi(int $transaksiId, int $produkId, int $jumlah, ?int $detailTransaksiId = null): float
    {
        $transaksi = Transaksi::findOrFail($transaksiId);

        // Aturan mitra: retur hanya di hari yang sama dengan transaksi
        if (!$transaksi->created_at->isSameDay(now())) {
            throw ValidationException::withMessages([
                'transaksi_id' => 'Retur hanya bisa dilakukan di hari yang sama dengan transaksi.',
            ]);
        }

        $items = DetailTransaksi::where('transaksi_id', $transaksiId)
            ->where('produk_id', $produkId)
            ->get();

        $terjual = (int) $items->sum('jumlah');

        if ($terjual === 0) {
            throw ValidationException::withMessages([
                'produk_id' => 'Produk tidak ada di transaksi ini.',
            ]);
        }

        $sudahRetur = (int) Retur::where('transaksi_id', $transaksiId)
            ->where('produk_id', $produkId)
            ->sum('jumlah');

        $sisa = $terjual - $sudahRetur;

        if ($jumlah > $sisa) {
            throw ValidationException::withMessages([
                'jumlah' => "Jumlah retur melebihi sisa yang bisa diretur ($sisa).",
            ]);
        }

        if ($detailTransaksiId !== null) {
            $detail = $items->firstWhere('id', $detailTransaksiId);
            if (!$detail) {
                throw ValidationException::withMessages([
                    'detail_transaksi_id' => 'Baris item transaksi tidak cocok dengan transaksi/produk ini.',
                ]);
            }
            if ($jumlah > (int) $detail->jumlah) {
                $label = $detail->nama_satuan ? " {$detail->nama_satuan}" : '';
                throw ValidationException::withMessages([
                    'jumlah' => "Jumlah retur melebihi pembelian satuan tersebut ({$detail->jumlah}{$label}).",
                ]);
            }

            $hargaUnit = ((float) $detail->subtotal) / max(1, (int) $detail->jumlah);

            return round($hargaUnit * $jumlah, 2);
        }

        // Uang kembali penuh mengikuti unit & harga transaksi (mendukung multi-satuan)
        $alokasi = $this->alokasiRetur($items, $sudahRetur, $jumlah);

        return round($alokasi['nominal_refund'], 2);
    }

    /**
     * Hitung jumlah stok dalam satuan dasar yang dikembalikan ke toko (mendukung multi-satuan).
     */
    public function hitungStokKembali(
        int $transaksiId,
        int $produkId,
        int $jumlah,
        int $sudahReturSebelumnya = 0,
        ?int $detailTransaksiId = null
    ): int {
        $items = DetailTransaksi::where('transaksi_id', $transaksiId)
            ->where('produk_id', $produkId)
            ->get();

        if ($items->isEmpty()) {
            return $jumlah;
        }

        if ($detailTransaksiId !== null) {
            $detail = $items->firstWhere('id', $detailTransaksiId);
            if ($detail) {
                return $jumlah * max(1, (int) $detail->isi_satuan);
            }
        }

        $alokasi = $this->alokasiRetur($items, $sudahReturSebelumnya, $jumlah);

        return $alokasi['stok_kembali'];
    }

    /**
     * @param  \Illuminate\Support\Collection<int, DetailTransaksi>  $items
     * @return array{nominal_refund: float, stok_kembali: int}
     */
    private function alokasiRetur($items, int $skip, int $ambil): array
    {
        $nominal = 0.0;
        $stokKembali = 0;
        $sisaSkip = $skip;
        $sisaAmbil = $ambil;

        $urut = $items->sortBy(fn (DetailTransaksi $d) => [max(1, (int) $d->isi_satuan), $d->id]);

        foreach ($urut as $detail) {
            if ($sisaAmbil <= 0) {
                break;
            }

            $qtyBaris = (int) $detail->jumlah;
            if ($qtyBaris <= 0) {
                continue;
            }

            if ($sisaSkip >= $qtyBaris) {
                $sisaSkip -= $qtyBaris;
                continue;
            }

            $tersedia = $qtyBaris - $sisaSkip;
            $sisaSkip = 0;

            $dipakai = min($tersedia, $sisaAmbil);
            $isi = max(1, (int) $detail->isi_satuan);
            $hargaUnit = ((float) $detail->subtotal) / $qtyBaris;

            $nominal += $hargaUnit * $dipakai;
            $stokKembali += $dipakai * $isi;
            $sisaAmbil -= $dipakai;
        }

        return [
            'nominal_refund' => $nominal,
            'stok_kembali' => $stokKembali,
        ];
    }

    /**
     * Aturan mitra: barang retur kembali ke stok toko.
     */
    public function terapkanStok(int $produkId, int $jumlah): void
    {
        Produk::withTrashed()->where('id', $produkId)->increment('stok', $jumlah);
    }
}
