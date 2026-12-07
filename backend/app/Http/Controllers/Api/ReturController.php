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
            Retur::with('produk:id,nama')->latest()->get()
        );
    }

    public function store(Request $request, ReturStokService $service)
    {
        $data = $request->validate([
            'transaksi_id' => 'required|exists:transaksi,id',
            'produk_id'    => 'required|exists:produk,id',
            'jumlah'       => 'required|integer|min:1',
            'alasan'       => 'required|string|max:255',
        ]);

        $hasil = DB::transaction(function () use ($data, $service) {
            $nominal = $service->validasi($data['transaksi_id'], $data['produk_id'], $data['jumlah']);

            $retur = Retur::create($data);

            $service->terapkanStok($data['produk_id'], $data['jumlah']);

            return ['retur' => $retur, 'nominal_refund' => $nominal];
        });

        return response()->json($hasil, 201);
    }
}
