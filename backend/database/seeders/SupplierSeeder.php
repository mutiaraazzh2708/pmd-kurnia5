<?php

namespace Database\Seeders;

use App\Models\Supplier;
use Illuminate\Database\Seeder;

class SupplierSeeder extends Seeder
{
    public function run(): void
    {
        $data = [
            ['nama' => 'UD Maju Jaya',           'telepon' => '081234567890', 'alamat' => 'Jl. Pasar Raya No. 12, Padang'],
            ['nama' => 'CV Sumber Rezeki',       'telepon' => '081298765432', 'alamat' => 'Jl. Soekarno Hatta No. 45, Bukittinggi'],
            ['nama' => 'PT Indofood Distribusi', 'telepon' => '081166554433', 'alamat' => 'Kawasan Industri Bypass KM 8, Padang'],
            ['nama' => 'UD Berkah Sembako',      'telepon' => '082177889900', 'alamat' => 'Jl. Prof. Dr. Hamka No. 88, Padang'],
            ['nama' => 'CV Bintang Nusantara',   'telepon' => '081344556677', 'alamat' => 'Jl. Sudirman No. 21, Payakumbuh'],
            ['nama' => 'PT Sinar Pangan Abadi',  'telepon' => '085266778899', 'alamat' => 'Jl. Khatib Sulaiman No. 5, Padang'],
            ['nama' => 'Toko Grosir Harapan',    'telepon' => '081270001122', 'alamat' => 'Jl. Raya Solok-Padang KM 3, Solok'],
            ['nama' => 'CV Karya Mandiri',       'telepon' => '082288990011', 'alamat' => 'Jl. Imam Bonjol No. 34, Pariaman'],
            ['nama' => 'UD Tani Makmur',         'telepon' => '085311223344', 'alamat' => 'Jl. Raya Batusangkar No. 19, Tanah Datar'],
            ['nama' => 'PT Tirta Segar Jaya',    'telepon' => '081900112233', 'alamat' => 'Jl. Adinegoro No. 77, Lubuk Buaya, Padang'],
        ];

        foreach ($data as $s) {
            Supplier::firstOrCreate(['nama' => $s['nama']], $s);
        }
    }
}
