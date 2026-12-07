<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Services\LaporanPenjualanService;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class LaporanController extends Controller
{
    /**
     * US-16: REST API laporan penjualan harian, mingguan, bulanan.
     */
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

    /**
     * US-17: REST API laba kotor per periode.
     */
    public function labaKotor(Request $request)
    {
        [$mulai, $selesai, $label] = $this->resolvePeriode($request);

        $query = DB::table('detail_transaksi')
            ->join('transaksi', 'transaksi.id', '=', 'detail_transaksi.transaksi_id')
            ->join('produk', 'produk.id', '=', 'detail_transaksi.produk_id');

        if ($mulai && $selesai) {
            $query->whereBetween('transaksi.created_at', [$mulai, $selesai]);
        }

        $baris = $query->select(
            'detail_transaksi.transaksi_id',
            'detail_transaksi.produk_id',
            'produk.nama as nama_produk',
            'detail_transaksi.jumlah',
            'detail_transaksi.subtotal',
            DB::raw('CASE WHEN detail_transaksi.harga_beli > 0 THEN detail_transaksi.harga_beli ELSE produk.harga_beli END as harga_beli_pakai')
        )->get();

        $totalPenjualan = 0.0;
        $totalModal = 0.0;
        $transaksiIds = [];
        $perProduk = [];

        foreach ($baris as $b) {
            $penjualan = (float) $b->subtotal;
            $modal = (float) $b->harga_beli_pakai * (int) $b->jumlah;
            $laba = $penjualan - $modal;

            $totalPenjualan += $penjualan;
            $totalModal += $modal;
            $transaksiIds[$b->transaksi_id] = true;

            $pid = (int) $b->produk_id;
            if (!isset($perProduk[$pid])) {
                $perProduk[$pid] = [
                    'produk_id'   => $pid,
                    'nama'        => $b->nama_produk,
                    'qty_terjual' => 0,
                    'penjualan'   => 0.0,
                    'modal'       => 0.0,
                    'laba_kotor'  => 0.0,
                ];
            }
            $perProduk[$pid]['qty_terjual'] += (int) $b->jumlah;
            $perProduk[$pid]['penjualan'] += $penjualan;
            $perProduk[$pid]['modal'] += $modal;
            $perProduk[$pid]['laba_kotor'] += $laba;
        }

        $labaKotor = $totalPenjualan - $totalModal;
        $marginPersen = $totalPenjualan > 0
            ? round(($labaKotor / $totalPenjualan) * 100, 2)
            : 0.0;

        $rincian = array_values($perProduk);
        usort($rincian, fn ($a, $b) => $b['laba_kotor'] <=> $a['laba_kotor']);

        return response()->json([
            'periode'          => $label,
            'tanggal_mulai'    => $mulai?->toDateString(),
            'tanggal_selesai'  => $selesai?->toDateString(),
            'jumlah_transaksi' => count($transaksiIds),
            'total_penjualan'  => round($totalPenjualan, 2),
            'total_modal'      => round($totalModal, 2),
            'laba_kotor'       => round($labaKotor, 2),
            'margin_persen'    => $marginPersen,
            'rincian_produk'   => $rincian,
        ]);
    }

    /**
     * US-19: REST API laporan keuangan (penjualan, retur, pembelian barang).
     */
    public function laporanKeuangan(Request $request)
    {
        [$mulai, $selesai, $label] = $this->resolvePeriode($request);

        // 1. Penjualan (transaksi)
        $trxQuery = DB::table('transaksi')
            ->leftJoin('users', 'users.id', '=', 'transaksi.user_id');
        if ($mulai && $selesai) {
            $trxQuery->whereBetween('transaksi.created_at', [$mulai, $selesai]);
        }
        $daftarPenjualan = $trxQuery->select(
            'transaksi.id',
            'transaksi.tipe_pembeli',
            'transaksi.metode_bayar',
            'transaksi.total',
            'transaksi.created_at',
            'users.name as kasir'
        )->orderByDesc('transaksi.created_at')->get();

        $totalPenjualan = (float) $daftarPenjualan->sum('total');

        $penjualanPerMetode = [];
        foreach (['tunai', 'transfer', 'qris'] as $metode) {
            $subset = $daftarPenjualan->where('metode_bayar', $metode);
            $penjualanPerMetode[$metode] = [
                'jumlah_transaksi' => $subset->count(),
                'total'            => round((float) $subset->sum('total'), 2),
            ];
        }

        // 2. Retur
        $returQuery = DB::table('retur')
            ->join('produk', 'produk.id', '=', 'retur.produk_id')
            ->leftJoin('detail_transaksi', function ($join) {
                $join->on('detail_transaksi.transaksi_id', '=', 'retur.transaksi_id')
                    ->on('detail_transaksi.produk_id', '=', 'retur.produk_id');
            });
        if ($mulai && $selesai) {
            $returQuery->whereBetween('retur.created_at', [$mulai, $selesai]);
        }
        $daftarRetur = $returQuery->select(
            'retur.id',
            'retur.transaksi_id',
            'retur.produk_id',
            'produk.nama as nama_produk',
            'retur.jumlah',
            'retur.alasan',
            'retur.created_at',
            DB::raw('retur.jumlah * COALESCE(detail_transaksi.harga, produk.harga_jual) as nilai_retur')
        )->orderByDesc('retur.created_at')->get();

        $totalRetur = (float) $daftarRetur->sum('nilai_retur');

        // 3. Pembelian barang (barang_masuk & detail_barang_masuk)
        $beliQuery = DB::table('barang_masuk')
            ->join('detail_barang_masuk', 'detail_barang_masuk.barang_masuk_id', '=', 'barang_masuk.id')
            ->leftJoin('supplier', 'supplier.id', '=', 'barang_masuk.supplier_id');
        if ($mulai && $selesai) {
            $beliQuery->whereBetween('barang_masuk.tanggal', [
                $mulai->toDateString(),
                $selesai->toDateString(),
            ]);
        }
        $daftarPembelian = $beliQuery->select(
            'barang_masuk.id',
            'barang_masuk.tanggal',
            'supplier.nama as supplier',
            DB::raw('SUM(detail_barang_masuk.jumlah) as total_item'),
            DB::raw('SUM(detail_barang_masuk.jumlah * detail_barang_masuk.harga_beli) as total_nilai')
        )
            ->groupBy('barang_masuk.id', 'barang_masuk.tanggal', 'supplier.nama')
            ->orderByDesc('barang_masuk.tanggal')
            ->get();

        $totalPembelian = (float) $daftarPembelian->sum('total_nilai');
        $penjualanBersih = $totalPenjualan - $totalRetur;
        $arusKasBersih = $penjualanBersih - $totalPembelian;

        return response()->json([
            'periode'         => $label,
            'tanggal_mulai'   => $mulai?->toDateString(),
            'tanggal_selesai' => $selesai?->toDateString(),
            'ringkasan'       => [
                'total_penjualan'     => round($totalPenjualan, 2),
                'jumlah_transaksi'    => $daftarPenjualan->count(),
                'total_retur'         => round($totalRetur, 2),
                'jumlah_retur'        => $daftarRetur->count(),
                'penjualan_bersih'    => round($penjualanBersih, 2),
                'total_pembelian'     => round($totalPembelian, 2),
                'jumlah_barang_masuk' => $daftarPembelian->count(),
                'arus_kas_bersih'     => round($arusKasBersih, 2),
            ],
            'penjualan_per_metode' => $penjualanPerMetode,
            'daftar_penjualan'     => $daftarPenjualan,
            'daftar_retur'         => $daftarRetur,
            'daftar_pembelian'     => $daftarPembelian,
        ]);
    }

    /**
     * Resolve rentang tanggal dari query ?periode=... atau ?tanggal_mulai=...&tanggal_selesai=...
     *
     * @return array{0: ?Carbon, 1: ?Carbon, 2: string}
     */
    private function resolvePeriode(Request $request): array
    {
        $request->validate([
            'periode'         => 'nullable|in:hari_ini,minggu_ini,bulan_ini,semua',
            'tanggal_mulai'   => 'nullable|date',
            'tanggal_selesai' => 'nullable|date|after_or_equal:tanggal_mulai',
        ]);

        if ($request->filled('tanggal_mulai') || $request->filled('tanggal_selesai')) {
            $mulai = Carbon::parse($request->input('tanggal_mulai', $request->input('tanggal_selesai')))
                ->startOfDay();
            $selesai = Carbon::parse($request->input('tanggal_selesai', $request->input('tanggal_mulai')))
                ->endOfDay();

            return [$mulai, $selesai, 'kustom'];
        }

        $periode = $request->input('periode', 'bulan_ini');
        $now = Carbon::now();

        return match ($periode) {
            'hari_ini'   => [$now->copy()->startOfDay(), $now->copy()->endOfDay(), 'hari_ini'],
            'minggu_ini' => [$now->copy()->startOfWeek(), $now->copy()->endOfWeek(), 'minggu_ini'],
            'bulan_ini'  => [$now->copy()->startOfMonth(), $now->copy()->endOfMonth(), 'bulan_ini'],
            'semua'      => [null, null, 'semua'],
        };
    }
}