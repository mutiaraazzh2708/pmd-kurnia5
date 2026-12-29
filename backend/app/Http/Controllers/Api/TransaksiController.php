<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Transaksi;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class TransaksiController extends Controller
{
    public function index(Request $request)
    {
        $query = Transaksi::with(['kasir:id,name,username', 'detail.produk:id,nama'])->latest();

        if ($request->filled('metode_bayar')) {
            $query->where('metode_bayar', $request->metode_bayar);
        }

        if ($request->filled('tanggal')) {
            $query->whereDate('created_at', $request->tanggal);
        }

        return response()->json($query->get());
    }

    public function show($id)
    {
        $transaksi = Transaksi::with(['kasir:id,name,username', 'detail.produk:id,nama'])
            ->findOrFail($id);

        // Hitung total retur per produk pada transaksi ini agar UI retur
        // bisa menyembunyikan barang yang sudah habis diretur.
        $returPerProduk = DB::table('retur')
            ->where('transaksi_id', $transaksi->id)
            ->selectRaw('produk_id, SUM(jumlah) as total_retur')
            ->groupBy('produk_id')
            ->pluck('total_retur', 'produk_id');

        $totalQtyPerProduk = $transaksi->detail
            ->groupBy('produk_id')
            ->map(fn ($rows) => (int) $rows->sum('jumlah'));

        $sisaProduk = [];
        foreach ($totalQtyPerProduk as $produkId => $totalQty) {
            $sudah = (int) ($returPerProduk[$produkId] ?? 0);
            $sisaProduk[$produkId] = max(0, $totalQty - $sudah);
        }

        // Alokasikan sisa retur per baris (satuan terkecil lebih dulu sesuai ReturStokService)
        $sisaSkipPerProduk = [];
        foreach ($returPerProduk as $produkId => $totalRetur) {
            $sisaSkipPerProduk[$produkId] = (int) $totalRetur;
        }

        $urutDetail = $transaksi->detail
            ->sortBy(fn ($d) => [max(1, (int) $d->isi_satuan), $d->id]);

        $sisaPerDetail = [];
        foreach ($urutDetail as $d) {
            $pid = $d->produk_id;
            $qty = (int) $d->jumlah;
            $skip = $sisaSkipPerProduk[$pid] ?? 0;

            if ($skip >= $qty) {
                $sisaPerDetail[$d->id] = 0;
                $sisaSkipPerProduk[$pid] = $skip - $qty;
            } else {
                $sisaPerDetail[$d->id] = max(0, $qty - $skip);
                $sisaSkipPerProduk[$pid] = 0;
            }
        }

        foreach ($transaksi->detail as $d) {
            $sisaBaris = $sisaPerDetail[$d->id] ?? (int) $d->jumlah;
            $sisaMaks = min($sisaBaris, $sisaProduk[$d->produk_id] ?? $sisaBaris);
            $d->setAttribute('sisa_retur', $sisaMaks);
            $d->setAttribute('sudah_retur', max(0, (int) $d->jumlah - $sisaMaks));
        }

        return response()->json($transaksi);
    }

    public function store(Request $request)
    {
        $data = $request->validate([
            'tipe_pembeli' => 'required|in:umum,reseller',
            'metode_bayar' => 'required|in:tunai,transfer,qris',
            'items' => 'required|array|min:1',
            'items.*.produk_id' => 'required|integer|exists:produk,id',
            'items.*.produk_satuan_id' => 'nullable|integer|exists:produk_satuan,id',
            'items.*.jumlah' => 'required|integer|min:1',
        ], [
            'tipe_pembeli.required' => 'Tipe pembeli wajib dipilih',
            'metode_bayar.required' => 'Metode bayar wajib dipilih',
            'items.required' => 'Keranjang tidak boleh kosong',
            'items.min' => 'Keranjang tidak boleh kosong',
            'items.*.jumlah.min' => 'Jumlah harus lebih dari 0',
        ]);

        $id = DB::transaction(function () use ($data, $request) {
            $total = 0;
            $baris = [];
            $seen = [];

            foreach ($data['items'] as $i => $item) {
                $satuanId = $item['produk_satuan_id'] ?? null;
                $pairKey = $item['produk_id'] . ':' . ($satuanId ?? 'base');
                if (isset($seen[$pairKey])) {
                    throw ValidationException::withMessages(["items.$i.produk_id" => 'Produk dengan satuan yang sama tidak boleh dobel di keranjang']);
                }
                $seen[$pairKey] = true;

                $produk = DB::table('produk')
                    ->leftJoin('satuan', 'satuan.id', '=', 'produk.satuan_id')
                    ->where('produk.id', $item['produk_id'])
                    ->whereNull('produk.deleted_at')
                    ->select('produk.*', 'satuan.nama as satuan_nama')
                    ->lockForUpdate()
                    ->first();

                if (!$produk) {
                    throw ValidationException::withMessages(["items.$i.produk_id" => 'Produk tidak tersedia']);
                }

                $isi = 1;
                $namaSatuan = $produk->satuan_nama ?? 'pcs';
                $hargaJual = $produk->harga_jual;
                $hargaGrosir = $produk->harga_grosir ?? $produk->harga_jual;

                if ($satuanId !== null) {
                    $ps = DB::table('produk_satuan')
                        ->where('id', $satuanId)
                        ->where('produk_id', $produk->id)
                        ->first();
                    if (!$ps) {
                        throw ValidationException::withMessages(["items.$i.produk_satuan_id" => 'Satuan tidak valid untuk produk ini']);
                    }
                    $isi = max(1, (int) $ps->isi);
                    $namaSatuan = $ps->nama_satuan;
                    $hargaJual = $ps->harga_jual;
                    $hargaGrosir = $ps->harga_grosir ?? $ps->harga_jual;
                }

                $qtyDasar = $item['jumlah'] * $isi;

                if ($produk->stok < $qtyDasar) {
                    $maksUnit = intdiv((int) $produk->stok, $isi);
                    throw ValidationException::withMessages(["items.$i.jumlah" => 'Stok tidak cukup (tersisa ' . $maksUnit . ' ' . $namaSatuan . ')']);
                }

                DB::table('produk')->where('id', $produk->id)->decrement('stok', $qtyDasar);

                $hargaSatuan = ($data['tipe_pembeli'] === 'reseller' && $hargaGrosir > 0)
                    ? $hargaGrosir
                    : $hargaJual;

                $subtotal = $hargaSatuan * $item['jumlah'];
                $total += $subtotal;
                $baris[] = [
                    'produk_id' => $produk->id,
                    'nama_satuan' => $namaSatuan,
                    'isi_satuan' => $isi,
                    'jumlah' => $item['jumlah'],
                    'harga' => $hargaSatuan,
                    'harga_beli' => ($produk->harga_beli ?? 0) * $isi,
                    'subtotal' => $subtotal,
                    'created_at' => now(),
                    'updated_at' => now(),
                ];
            }

            $transaksiId = DB::table('transaksi')->insertGetId([
                'user_id' => $request->user()->id,
                'tipe_pembeli' => $data['tipe_pembeli'],
                'metode_bayar' => $data['metode_bayar'],
                'total' => $total,
                'created_at' => now(),
                'updated_at' => now(),
            ]);

            foreach ($baris as $b) {
                DB::table('detail_transaksi')->insert($b + ['transaksi_id' => $transaksiId]);
            }

            return $transaksiId;
        });

        $transaksi = Transaksi::with(['kasir:id,name,username', 'detail.produk:id,nama'])->find($id);

        return response()->json([
            'message' => 'Transaksi berhasil disimpan',
            'transaksi' => $transaksi,
            'detail' => $transaksi->detail,
        ], 201);
    }
}
