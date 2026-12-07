<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\BarangMasukController;
use App\Http\Controllers\Api\LaporanController;
use App\Http\Controllers\Api\MutasiController;
use App\Http\Controllers\Api\ProdukController;
use App\Http\Controllers\Api\ReturController;
use App\Http\Controllers\Api\RiwayatHargaController;
use App\Http\Controllers\Api\SatuanController;
use App\Http\Controllers\Api\StokController;
use App\Http\Controllers\Api\SupplierController;
use App\Http\Controllers\Api\TransaksiController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\LaporanStokController;

Route::post('/login', [AuthController::class, 'login']);

Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/me', fn (Request $r) => $r->user());
    Route::get('/retur', [ReturController::class, 'index']);
    Route::post('/retur', [ReturController::class, 'store']);

    // Produk & Stok — semua role yang login
    Route::get('/produk', [ProdukController::class, 'index']);
    Route::get('/stok', [StokController::class, 'index']);

    // Transaksi — semua role yang login
    Route::get('/transaksi', [TransaksiController::class, 'index']);
    Route::get('/transaksi/{id}', [TransaksiController::class, 'show']);

    // Retur baca — semua role yang login
    Route::get('/retur', [ReturController::class, 'index']);

    // Khusus pemilik
    Route::middleware('role:pemilik')->group(function () {
        Route::post('/satuan', [SatuanController::class, 'store']);
        Route::post('/produk', [ProdukController::class, 'store']);
        Route::put('/produk/{id}', [ProdukController::class, 'update']);
        Route::delete('/produk/{id}', [ProdukController::class, 'destroy']);
        Route::get('/riwayat-harga', [RiwayatHargaController::class, 'index']);
        Route::get('/laba-kotor', [LaporanController::class, 'labaKotor']);
        Route::get('/laporan-keuangan', [LaporanController::class, 'laporanKeuangan']);
        Route::get('/laporan/penjualan', [LaporanController::class, 'penjualan']);
        Route::get('/laporan/stok', [LaporanStokController::class, 'stok']);
        Route::get('/laporan/stok-menipis', [LaporanStokController::class, 'stokMenipis']);
    });

    // Pemilik & Karyawan Toko (Supplier, Barang Masuk, Mutasi)
    Route::middleware('role:pemilik,karyawan_toko')->group(function () {
        Route::get('/supplier', [SupplierController::class, 'index']);
        Route::post('/supplier', [SupplierController::class, 'store']);
        Route::put('/supplier/{id}', [SupplierController::class, 'update']);

        Route::get('/barang-masuk', [BarangMasukController::class, 'index']);
        Route::post('/barang-masuk', [BarangMasukController::class, 'store']);

        Route::get('/mutasi', [MutasiController::class, 'index']);
        Route::post('/mutasi', [MutasiController::class, 'store']);
    });

    // Khusus kasir & pemilik (baca autocomplete)
    Route::middleware('role:kasir,pemilik')->group(function () {
        Route::get('/produk/autocomplete', [ProdukController::class, 'autocomplete']);
    });

    // Khusus kasir saja (transaksi & retur)
    Route::middleware('role:kasir')->group(function () {
        Route::post('/transaksi', [TransaksiController::class, 'store']);
        Route::post('/retur', [ReturController::class, 'store']);
    });
});
