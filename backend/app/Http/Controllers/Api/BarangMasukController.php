<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\BarangMasuk;
use App\Models\DetailBarangMasuk;
use App\Models\Produk;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

class BarangMasukController extends Controller
{
    public function index()
    {
        $list = BarangMasuk::with(['supplier:id,nama', 'detail.produk:id,nama'])
            ->latest()
            ->get();

        $rows = [];
        foreach ($list as $bm) {
            foreach ($bm->detail as $d) {
                $rows[] = [
                    'id'          => $bm->id,
                    'supplier_id' => $bm->supplier_id,
                    'supplier'    => $bm->supplier ? ['nama' => $bm->supplier->nama] : null,
                    'produk_id'   => $d->produk_id,
                    'produk'      => $d->produk ? ['nama' => $d->produk->nama] : null,
                    'jumlah'      => $d->jumlah,
                    'harga_beli'  => $d->harga_beli,
                    'tanggal'     => $bm->tanggal,
                    'nomor_nota'  => $bm->nomor_nota ?? '',
                    'keterangan'  => $bm->catatan ?? '',
                ];
            }
        }

        return response()->json($rows);
    }

    public function store(Request $request)
    {
        // Dukung payload flat dari mobile maupun format array items
        if (!$request->has('items') && $request->filled('produk_id')) {
            $request->merge([
                'items' => [[
                    'produk_id'  => $request->input('produk_id'),
                    'jumlah'     => $request->input('jumlah'),
                    'harga_beli' => $request->input('harga_beli'),
                ]],
            ]);
        }
        if (!$request->filled('catatan') && $request->filled('keterangan')) {
            $request->merge(['catatan' => $request->input('keterangan')]);
        }

        $data = $request->validate([
            'supplier_id'        => 'nullable|exists:supplier,id',
            'nomor_nota'         => 'nullable|string|max:100',
            'tanggal'            => 'required|date',
            'catatan'            => 'nullable|string|max:255',
            'items'              => 'required|array|min:1',
            'items.*.produk_id'  => 'required|exists:produk,id',
            'items.*.jumlah'     => 'required|integer|min:1',
            'items.*.harga_beli' => 'required|numeric|min:0',
        ]);

        $masuk = DB::transaction(function () use ($data, $request) {
            $payload = [
                'supplier_id' => $data['supplier_id'] ?? null,
                'user_id'     => $request->user()->id,
                'tanggal'     => $data['tanggal'],
                'catatan'     => $data['catatan'] ?? null,
            ];
            if (Schema::hasColumn('barang_masuk', 'nomor_nota')) {
                $payload['nomor_nota'] = $data['nomor_nota'] ?? null;
            }

            $bm = BarangMasuk::create($payload);

            foreach ($data['items'] as $item) {
                DetailBarangMasuk::create([
                    'barang_masuk_id' => $bm->id,
                    'produk_id'       => $item['produk_id'],
                    'jumlah'          => $item['jumlah'],
                    'harga_beli'      => $item['harga_beli'],
                ]);

                Produk::where('id', $item['produk_id'])
                    ->increment('stok_gudang', $item['jumlah']);
            }

            return $bm->load(['supplier:id,nama', 'detail.produk:id,nama']);
        });

        return response()->json($masuk, 201);
    }
}
