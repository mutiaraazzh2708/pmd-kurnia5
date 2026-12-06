<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Services\LaporanPenjualanService;
use Illuminate\Http\Request;

class LaporanController extends Controller
{
    public function penjualan(Request $request, LaporanPenjualanService $service)
    {
        $data = $request->validate([
            'periode' => 'required|in:harian,mingguan,bulanan',
            'dari'    => 'required|date',
            'sampai'  => 'required|date|after_or_equal:dari',
        ]);

        $rows = $service->ringkasan($data['periode'], $data['dari'], $data['sampai']);

        return response()->json([
            'periode'         => $data['periode'],
            'dari'            => $data['dari'],
            'sampai'          => $data['sampai'],
            'total_transaksi' => $rows->sum('jumlah_transaksi'),
            'total_penjualan' => $rows->sum('total_penjualan'),
            'data'            => $rows,
        ]);
    }
}