<?php

namespace Database\Seeders;

use App\Models\Produk;
use App\Models\ProdukSatuan;
use App\Models\Satuan;
use Illuminate\Database\Seeder;

class ProdukSeeder extends Seeder
{
    public function run(): void
    {
        $pcs = Satuan::firstOrCreate(['nama' => 'Pcs'])->id;
        $dus = Satuan::firstOrCreate(['nama' => 'Dus'])->id;
        $renceng = Satuan::firstOrCreate(['nama' => 'Renceng'])->id;
        $kg = Satuan::firstOrCreate(['nama' => 'Kg'])->id;
        $pack = Satuan::firstOrCreate(['nama' => 'Pack'])->id;

        $daftar = [
            [
                'nama' => 'Minyak Goreng 1L',
                'satuan_id' => $pcs,
                'harga_beli' => 14500,
                'harga_jual' => 17000,
                'harga_grosir' => 16000,
                'stok' => 48,
                'stok_gudang' => 120,
                'konversi' => [
                    ['nama_satuan' => 'Dus', 'isi' => 12, 'harga_jual' => 198000, 'harga_grosir' => 186000],
                ],
            ],
            [
                'nama' => 'Air Mineral 600ml',
                'satuan_id' => $pcs,
                'harga_beli' => 1800,
                'harga_jual' => 3000,
                'harga_grosir' => 2500,
                'stok' => 72,
                'stok_gudang' => 240,
                'konversi' => [
                    ['nama_satuan' => 'Dus', 'isi' => 24, 'harga_jual' => 52000, 'harga_grosir' => 47000],
                ],
            ],
            [
                'nama' => 'Kopi Kapal Api Sachet',
                'satuan_id' => $pcs,
                'harga_beli' => 1100,
                'harga_jual' => 1500,
                'harga_grosir' => 1300,
                'stok' => 225,
                'stok_gudang' => 600,
                'konversi' => [
                    ['nama_satuan' => 'Renceng', 'isi' => 10, 'harga_jual' => 14000, 'harga_grosir' => 12500],
                    ['nama_satuan' => 'Dus', 'isi' => 200, 'harga_jual' => 260000, 'harga_grosir' => 240000],
                ],
            ],
            [
                'nama' => 'Mie Instan Goreng',
                'satuan_id' => $pcs,
                'harga_beli' => 2600,
                'harga_jual' => 3500,
                'harga_grosir' => 3000,
                'stok' => 120,
                'stok_gudang' => 400,
                'konversi' => [
                    ['nama_satuan' => 'Pack', 'isi' => 5, 'harga_jual' => 16500, 'harga_grosir' => 14500],
                    ['nama_satuan' => 'Dus', 'isi' => 40, 'harga_jual' => 120000, 'harga_grosir' => 110000],
                ],
            ],
            [
                'nama' => 'Mie Instan Soto',
                'satuan_id' => $pcs,
                'harga_beli' => 2550,
                'harga_jual' => 3500,
                'harga_grosir' => 2900,
                'stok' => 80,
                'stok_gudang' => 320,
                'konversi' => [
                    ['nama_satuan' => 'Pack', 'isi' => 5, 'harga_jual' => 16000, 'harga_grosir' => 14000],
                    ['nama_satuan' => 'Dus', 'isi' => 40, 'harga_jual' => 118000, 'harga_grosir' => 108000],
                ],
            ],
            [
                'nama' => 'Shampo Sachet',
                'satuan_id' => $pcs,
                'harga_beli' => 750,
                'harga_jual' => 1000,
                'harga_grosir' => 900,
                'stok' => 144,
                'stok_gudang' => 480,
                'konversi' => [
                    ['nama_satuan' => 'Renceng', 'isi' => 12, 'harga_jual' => 11500, 'harga_grosir' => 10500],
                    ['nama_satuan' => 'Dus', 'isi' => 144, 'harga_jual' => 125000, 'harga_grosir' => 115000],
                ],
            ],
            [
                'nama' => 'Susu Kental Manis Kaleng',
                'satuan_id' => $pcs,
                'harga_beli' => 11000,
                'harga_jual' => 14000,
                'harga_grosir' => 12500,
                'stok' => 24,
                'stok_gudang' => 96,
                'konversi' => [
                    ['nama_satuan' => 'Dus', 'isi' => 48, 'harga_jual' => 624000, 'harga_grosir' => 580000],
                ],
            ],
            [
                'nama' => 'Teh Celup Kotak',
                'satuan_id' => $pcs,
                'harga_beli' => 6000,
                'harga_jual' => 8500,
                'harga_grosir' => 7500,
                'stok' => 40,
                'stok_gudang' => 100,
                'konversi' => [
                    ['nama_satuan' => 'Pack', 'isi' => 10, 'harga_jual' => 80000, 'harga_grosir' => 72000],
                ],
            ],
            [
                'nama' => 'Gula Pasir',
                'satuan_id' => $kg,
                'harga_beli' => 13500,
                'harga_jual' => 16000,
                'harga_grosir' => 15000,
                'stok' => 50,
                'stok_gudang' => 150,
                'konversi' => [],
            ],
            [
                'nama' => 'Beras Premium',
                'satuan_id' => $kg,
                'harga_beli' => 12000,
                'harga_jual' => 14500,
                'harga_grosir' => 13500,
                'stok' => 100,
                'stok_gudang' => 250,
                'konversi' => [
                    ['nama_satuan' => 'Pack', 'isi' => 5, 'harga_jual' => 70000, 'harga_grosir' => 65000],
                ],
            ],
            [
                'nama' => 'Tepung Terigu',
                'satuan_id' => $kg,
                'harga_beli' => 9500,
                'harga_jual' => 12000,
                'harga_grosir' => 10500,
                'stok' => 45,
                'stok_gudang' => 90,
                'konversi' => [],
            ],
            [
                'nama' => 'Telur Ayam',
                'satuan_id' => $kg,
                'harga_beli' => 24000,
                'harga_jual' => 28000,
                'harga_grosir' => 26000,
                'stok' => 8,
                'stok_gudang' => 25,
                'konversi' => [],
            ],
            [
                'nama' => 'Sabun Cuci Piring 750ml',
                'satuan_id' => $pcs,
                'harga_beli' => 11500,
                'harga_jual' => 14500,
                'harga_grosir' => 13000,
                'stok' => 18,
                'stok_gudang' => 48,
                'konversi' => [],
            ],
            [
                'nama' => 'Kecap Manis Botol 520ml',
                'satuan_id' => $pcs,
                'harga_beli' => 17500,
                'harga_jual' => 21000,
                'harga_grosir' => 19000,
                'stok' => 14,
                'stok_gudang' => 40,
                'konversi' => [],
            ],
            [
                'nama' => 'Garam Dapur 250g',
                'satuan_id' => $pcs,
                'harga_beli' => 2000,
                'harga_jual' => 3500,
                'harga_grosir' => 3000,
                'stok' => 60,
                'stok_gudang' => 120,
                'konversi' => [],
            ],
        ];

        // Pastikan satuan standar tersedia walau tidak dipakai di atas
        unset($dus, $renceng, $pack);

        foreach ($daftar as $item) {
            $konversi = $item['konversi'];
            unset($item['konversi']);

            $produk = Produk::create($item);

            foreach ($konversi as $k) {
                ProdukSatuan::create([
                    'produk_id'    => $produk->id,
                    'nama_satuan'  => $k['nama_satuan'],
                    'isi'          => $k['isi'],
                    'harga_jual'   => $k['harga_jual'],
                    'harga_grosir' => $k['harga_grosir'],
                ]);
            }
        }
    }
}
