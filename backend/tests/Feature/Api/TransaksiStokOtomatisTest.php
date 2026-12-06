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
}
