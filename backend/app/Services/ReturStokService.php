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
    public function validasi(int $transaksiId, int $produkId, int $jumlah): float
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

        // Uang kembali penuh: harga satuan saat transaksi dikali jumlah retur
        $hargaSatuan = $items->sum('subtotal') / $terjual;

        return round($hargaSatuan * $jumlah, 2);
    }

    /**
     * Aturan mitra: barang retur kembali ke stok toko.
     */
    public function terapkanStok(int $produkId, int $jumlah): void
    {
        Produk::withTrashed()->where('id', $produkId)->increment('stok', $jumlah);
    }
}
