<?php

namespace App\Services;

use Illuminate\Support\Facades\DB;

class LaporanPenjualanService
{
    public function ringkasan(string $periode, string $dari, string $sampai)
    {
        $kelompok = match ($periode) {
            'harian'   => 'DATE(created_at)',
            'mingguan' => 'YEARWEEK(created_at, 1)',
            'bulanan'  => "DATE_FORMAT(created_at, '%Y-%m')",
        };

        return DB::table('transaksi')
            ->selectRaw("$kelompok as periode, COUNT(*) as jumlah_transaksi, SUM(total) as total_penjualan")
            ->whereBetween('created_at', [$dari . ' 00:00:00', $sampai . ' 23:59:59'])
            ->groupBy('periode')
            ->orderBy('periode')
            ->get();
    }
}