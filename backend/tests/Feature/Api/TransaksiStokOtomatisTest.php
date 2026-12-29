<?php

namespace Tests\Feature\Api;

use App\Models\Produk;
use App\Models\Satuan;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class TransaksiStokOtomatisTest extends TestCase
{
    use RefreshDatabase;

    public function test_stok_toko_berkurang_otomatis_dan_harga_beli_tersimpan(): void
    {
        $kasir = User::factory()->create(['role' => 'kasir']);
        $satuan = Satuan::create(['nama' => 'Pcs']);
        $produk = Produk::create([
            'nama' => 'Gula Pasir',
            'satuan_id' => $satuan->id,
            'harga_beli' => 12000,
            'harga_jual' => 15000,
            'harga_grosir' => 14000,
            'stok' => 20,
        ]);

        $response = $this->actingAs($kasir)->postJson('/api/transaksi', [
            'tipe_pembeli' => 'umum',
            'metode_bayar' => 'tunai',
            'items' => [
                ['produk_id' => $produk->id, 'jumlah' => 5],
            ],
        ]);

        $response->assertCreated();
        $this->assertDatabaseHas('produk', [
            'id' => $produk->id,
            'stok' => 15,
        ]);
        $this->assertDatabaseHas('detail_transaksi', [
            'produk_id' => $produk->id,
            'jumlah' => 5,
            'harga' => 15000,
            'harga_beli' => 12000,
            'subtotal' => 75000,
        ]);
    }

    public function test_transaksi_gagal_dan_stok_rollback_jika_stok_tidak_cukup(): void
    {
        $kasir = User::factory()->create(['role' => 'kasir']);
        $satuan = Satuan::create(['nama' => 'Pcs']);
        $produkA = Produk::create([
            'nama' => 'Beras',
            'satuan_id' => $satuan->id,
            'harga_beli' => 50000,
            'harga_jual' => 60000,
            'stok' => 10,
        ]);
        $produkB = Produk::create([
            'nama' => 'Minyak',
            'satuan_id' => $satuan->id,
            'harga_beli' => 14000,
            'harga_jual' => 17000,
            'stok' => 2,
        ]);

        $response = $this->actingAs($kasir)->postJson('/api/transaksi', [
            'tipe_pembeli' => 'umum',
            'metode_bayar' => 'tunai',
            'items' => [
                ['produk_id' => $produkA->id, 'jumlah' => 3],
                ['produk_id' => $produkB->id, 'jumlah' => 5],
            ],
        ]);

        $response->assertUnprocessable()
            ->assertJsonValidationErrors('items.1.jumlah');

        // Produk A tidak ikut berkurang karena rollback transaksi database
        $this->assertDatabaseHas('produk', ['id' => $produkA->id, 'stok' => 10]);
        $this->assertDatabaseHas('produk', ['id' => $produkB->id, 'stok' => 2]);
        $this->assertDatabaseCount('transaksi', 0);
    }

    public function test_transaksi_multi_satuan_mengurangi_stok_sesuai_konversi(): void
    {
        $pemilik = User::factory()->create(['role' => 'pemilik']);
        $kasir = User::factory()->create(['role' => 'kasir']);
        $satuan = Satuan::create(['nama' => 'Pcs']);

        $resProduk = $this->actingAs($pemilik)->postJson('/api/produk', [
            'nama' => 'Kopi Sachet',
            'satuan_id' => $satuan->id,
            'harga_beli' => 1000,
            'harga_jual' => 1500,
            'harga_grosir' => 1300,
            'stok' => 50,
            'satuan_konversi' => [
                [
                    'nama_satuan' => 'Renceng',
                    'isi' => 10,
                    'harga_jual' => 14000,
                    'harga_grosir' => 12000,
                ],
            ],
        ])->assertCreated();

        $produkId = $resProduk->json('id');
        $konvId = $resProduk->json('satuan_konversi.0.id');

        // Jual 2 Renceng ke pembeli grosir (reseller): stok berkurang 2 * 10 = 20, harga 2 * 12000 = 24000
        $this->actingAs($kasir)->postJson('/api/transaksi', [
            'tipe_pembeli' => 'reseller',
            'metode_bayar' => 'qris',
            'items' => [
                [
                    'produk_id' => $produkId,
                    'produk_satuan_id' => $konvId,
                    'jumlah' => 2,
                ],
            ],
        ])->assertCreated()
            ->assertJsonPath('transaksi.total', 24000);

        $this->assertDatabaseHas('produk', [
            'id' => $produkId,
            'stok' => 30,
        ]);
        $this->assertDatabaseHas('detail_transaksi', [
            'produk_id' => $produkId,
            'nama_satuan' => 'Renceng',
            'isi_satuan' => 10,
            'jumlah' => 2,
            'harga' => 12000,
            'harga_beli' => 10000,
            'subtotal' => 24000,
        ]);
    }
}
