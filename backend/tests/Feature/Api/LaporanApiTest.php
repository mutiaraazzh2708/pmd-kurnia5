<?php

namespace Tests\Feature\Api;

use App\Models\BarangMasuk;
use App\Models\DetailBarangMasuk;
use App\Models\Produk;
use App\Models\Retur;
use App\Models\Satuan;
use App\Models\Supplier;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class LaporanApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_pemilik_dapat_melihat_laba_kotor(): void
    {
        $pemilik = User::factory()->create(['role' => 'pemilik']);
        $kasir = User::factory()->create(['role' => 'kasir']);
        $satuan = Satuan::create(['nama' => 'Pcs']);
        $produk = Produk::create([
            'nama' => 'Gula Pasir',
            'satuan_id' => $satuan->id,
            'harga_beli' => 12000,
            'harga_jual' => 15000,
            'stok' => 50,
        ]);

        // Catat transaksi 2 pcs: penjualan 30.000, modal 24.000 -> laba kotor 6.000
        $this->actingAs($kasir)->postJson('/api/transaksi', [
            'tipe_pembeli' => 'umum',
            'metode_bayar' => 'tunai',
            'items' => [
                ['produk_id' => $produk->id, 'jumlah' => 2],
            ],
        ])->assertCreated();

        $res = $this->actingAs($pemilik)->getJson('/api/laba-kotor?periode=hari_ini');

        $res->assertOk()
            ->assertJsonPath('jumlah_transaksi', 1)
            ->assertJsonPath('total_penjualan', 30000)
            ->assertJsonPath('total_modal', 24000)
            ->assertJsonPath('laba_kotor', 6000);
    }

    public function test_non_pemilik_ditolak_akses_laporan(): void
    {
        $kasir = User::factory()->create(['role' => 'kasir']);

        $this->actingAs($kasir)->getJson('/api/laba-kotor')->assertForbidden();
        $this->actingAs($kasir)->getJson('/api/laporan-keuangan')->assertForbidden();
    }

    public function test_pemilik_dapat_melihat_laporan_keuangan_lengkap(): void
    {
        $pemilik = User::factory()->create(['role' => 'pemilik']);
        $kasir = User::factory()->create(['role' => 'kasir']);
        $satuan = Satuan::create(['nama' => 'Pcs']);
        $supplier = Supplier::create(['nama' => 'PT Sumber Jaya']);
        $produk = Produk::create([
            'nama' => 'Minyak Goreng',
            'satuan_id' => $satuan->id,
            'harga_beli' => 14000,
            'harga_jual' => 18000,
            'stok' => 20,
            'stok_gudang' => 10,
        ]);

        // Penjualan 3 pcs = 54.000
        $trxRes = $this->actingAs($kasir)->postJson('/api/transaksi', [
            'tipe_pembeli' => 'umum',
            'metode_bayar' => 'qris',
            'items' => [
                ['produk_id' => $produk->id, 'jumlah' => 3],
            ],
        ])->assertCreated();

        $trxId = $trxRes->json('transaksi.id');

        // Retur 1 pcs = 18.000
        Retur::create([
            'transaksi_id' => $trxId,
            'produk_id' => $produk->id,
            'jumlah' => 1,
            'alasan' => 'Kemasan bocor',
        ]);

        // Pembelian barang masuk 5 pcs * 14.000 = 70.000
        $bm = BarangMasuk::create([
            'supplier_id' => $supplier->id,
            'user_id' => $pemilik->id,
            'tanggal' => now()->toDateString(),
        ]);
        DetailBarangMasuk::create([
            'barang_masuk_id' => $bm->id,
            'produk_id' => $produk->id,
            'jumlah' => 5,
            'harga_beli' => 14000,
        ]);

        $res = $this->actingAs($pemilik)->getJson('/api/laporan-keuangan?periode=hari_ini');

        $res->assertOk()
            ->assertJsonPath('ringkasan.total_penjualan', 54000)
            ->assertJsonPath('ringkasan.total_retur', 18000)
            ->assertJsonPath('ringkasan.penjualan_bersih', 36000)
            ->assertJsonPath('ringkasan.total_pembelian', 70000)
            ->assertJsonPath('ringkasan.arus_kas_bersih', -34000);
    }
}
