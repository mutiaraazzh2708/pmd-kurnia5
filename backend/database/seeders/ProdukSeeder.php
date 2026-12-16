<?php

namespace Database\Seeders;

use App\Models\Produk;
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
            ['nama' => 'Gula Pasir 1 kg',          'satuan_id' => $kg,      'harga_beli' => 12500,  'harga_jual' => 15000,  'harga_grosir' => 13500,  'stok' => 50,  'stok_gudang' => 100],
            ['nama' => 'Minyak Goreng 1L',         'satuan_id' => $pcs,     'harga_beli' => 15000,  'harga_jual' => 18000,  'harga_grosir' => 16500,  'stok' => 30,  'stok_gudang' => 80],
            ['nama' => 'Beras 5 kg',               'satuan_id' => $kg,      'harga_beli' => 55000,  'harga_jual' => 65000,  'harga_grosir' => 59000,  'stok' => 100, 'stok_gudang' => 200],
            ['nama' => 'Tepung Terigu 1 kg',       'satuan_id' => $kg,      'harga_beli' => 9500,   'harga_jual' => 12000,  'harga_grosir' => 10500,  'stok' => 45,  'stok_gudang' => 90],
            ['nama' => 'Telur Ayam 1 kg',          'satuan_id' => $kg,      'harga_beli' => 24000,  'harga_jual' => 28000,  'harga_grosir' => 25500,  'stok' => 8,   'stok_gudang' => 25],
            ['nama' => 'Kopi Bubuk 250g',          'satuan_id' => $pcs,     'harga_beli' => 10000,  'harga_jual' => 13500,  'harga_grosir' => 12000,  'stok' => 5,   'stok_gudang' => 40],
            ['nama' => 'Teh Celup Kotak',          'satuan_id' => $pcs,     'harga_beli' => 6000,   'harga_jual' => 8500,   'harga_grosir' => 7500,   'stok' => 40,  'stok_gudang' => 60],
            ['nama' => 'Mie Instan Goreng (Dus)',  'satuan_id' => $dus,     'harga_beli' => 105000, 'harga_jual' => 120000, 'harga_grosir' => 110000, 'stok' => 15,  'stok_gudang' => 50],
            ['nama' => 'Mie Instan Soto (Dus)',    'satuan_id' => $dus,     'harga_beli' => 102000, 'harga_jual' => 118000, 'harga_grosir' => 108000, 'stok' => 12,  'stok_gudang' => 45],
            ['nama' => 'Susu Kental Manis Kaleng', 'satuan_id' => $pcs,     'harga_beli' => 11000,  'harga_jual' => 14000,  'harga_grosir' => 12500,  'stok' => 7,   'stok_gudang' => 36],
            ['nama' => 'Garam Dapur 250g',         'satuan_id' => $pcs,     'harga_beli' => 2000,   'harga_jual' => 3500,   'harga_grosir' => 3000,   'stok' => 60,  'stok_gudang' => 120],
            ['nama' => 'Kopi Sachet Kapal Api',    'satuan_id' => $renceng, 'harga_beli' => 11000,  'harga_jual' => 14000,  'harga_grosir' => 12500,  'stok' => 24,  'stok_gudang' => 75],
            ['nama' => 'Sabun Cuci Piring 750ml',  'satuan_id' => $pcs,     'harga_beli' => 11500,  'harga_jual' => 14500,  'harga_grosir' => 13000,  'stok' => 18,  'stok_gudang' => 48],
            ['nama' => 'Detergen Bubuk 800g',      'satuan_id' => $pcs,     'harga_beli' => 16000,  'harga_jual' => 20000,  'harga_grosir' => 18000,  'stok' => 20,  'stok_gudang' => 60],
            ['nama' => 'Kecap Manis Botol 520ml',  'satuan_id' => $pcs,     'harga_beli' => 17500,  'harga_jual' => 21000,  'harga_grosir' => 19000,  'stok' => 14,  'stok_gudang' => 40],
            ['nama' => 'Saus Sambal Botol 335ml',  'satuan_id' => $pcs,     'harga_beli' => 11000,  'harga_jual' => 14000,  'harga_grosir' => 12500,  'stok' => 16,  'stok_gudang' => 36],
            ['nama' => 'Air Mineral 600ml (Dus)',  'satuan_id' => $dus,     'harga_beli' => 42000,  'harga_jual' => 52000,  'harga_grosir' => 47000,  'stok' => 20,  'stok_gudang' => 90],
            ['nama' => 'Shampo Sachet',            'satuan_id' => $renceng, 'harga_beli' => 9000,   'harga_jual' => 12000,  'harga_grosir' => 10500,  'stok' => 30,  'stok_gudang' => 100],
            ['nama' => 'Tisu Wajah 250 Sheets',    'satuan_id' => $pack,    'harga_beli' => 9500,   'harga_jual' => 13000,  'harga_grosir' => 11000,  'stok' => 25,  'stok_gudang' => 70],
            ['nama' => 'Margarin Sachet 200g',     'satuan_id' => $pack,    'harga_beli' => 6500,   'harga_jual' => 8500,   'harga_grosir' => 7500,   'stok' => 22,  'stok_gudang' => 55],
        ];

        foreach ($daftar as $p) {
            Produk::firstOrCreate(['nama' => $p['nama']], $p);
        }
    }
}
