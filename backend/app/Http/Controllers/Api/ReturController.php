<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Retur;
use App\Services\ReturStokService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class ReturController extends Controller
{
    public function index()
    {
        return response()->json(
            Retur::with([
                'produk:id,nama',
                'transaksi:id,total,metode_bayar,tipe_pembeli,created_at',
            ])->latest()->get()
        );
    }

    public function store(Request $request, ReturStokService $service)
    {
        $data = $request->validate([
            'transaksi_id'        => 'required|exists:transaksi,id',
            'produk_id'           => 'required|exists:produk,id',
            'detail_transaksi_id' => 'nullable|integer|exists:detail_transaksi,id',
            'jumlah'              => 'required|integer|min:1',
            'alasan'              => 'required|string|max:255',
        ]);

        $hasil = DB::transaction(function () use ($data, $service) {
            $detailId = isset($data['detail_transaksi_id']) ? (int) $data['detail_transaksi_id'] : null;
            $sudahRetur = (int) Retur::where('transaksi_id', $data['transaksi_id'])
                ->where('produk_id', $data['produk_id'])
                ->sum('jumlah');

            $nominal = $service->validasi(
                (int) $data['transaksi_id'],
                (int) $data['produk_id'],
                (int) $data['jumlah'],
                $detailId
            );
            $stokKembali = $service->hitungStokKembali(
                (int) $data['transaksi_id'],
                (int) $data['produk_id'],
                (int) $data['jumlah'],
                $sudahRetur,
                $detailId
            );

            $retur = Retur::create([
                'transaksi_id' => $data['transaksi_id'],
                'produk_id'    => $data['produk_id'],
                'jumlah'       => $data['jumlah'],
                'alasan'       => $data['alasan'],
            ]);

            $service->terapkanStok($data['produk_id'], $stokKembali);

            return [
                'message' => 'Retur berhasil disimpan',
                'retur' => $retur,
                'nominal_refund' => $nominal,
                'stok_kembali' => $stokKembali,
            ];
        });

        return response()->json($hasil, 201);
    }
}
