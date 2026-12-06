<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class LaporanStokController extends Controller
{
    private function dasar()
    {
        return DB::table('produk')
            ->leftJoin('satuan', 'satuan.id', '=', 'produk.satuan_id')
            ->whereNull('produk.deleted_at')
            ->orderBy('produk.nama')
            ->select(
                'produk.id',
                'produk.nama',
                'satuan.nama as satuan',
                'produk.stok_gudang',
                'produk.stok as stok_toko'
            );
    }

    private function format($p): array
    {
        return [
            'id'          => $p->id,
            'nama'        => $p->nama,
            'satuan'      => $p->satuan,
            'stok_gudang' => (int) $p->stok_gudang,
            'stok_toko'   => (int) $p->stok_toko,
            'total'       => (int) $p->stok_gudang + (int) $p->stok_toko,
        ];
    }

    public function stok()
    {
        $data = $this->dasar()->get()->map(fn ($p) => $this->format($p));

        return response()->json($data);
    }

    public function stokMenipis(Request $request)
    {
        $request->validate([
            'batas' => 'nullable|integer|min:0',
        ]);

        $batas = (int) $request->query('batas', 10);

        $data = $this->dasar()
            ->whereRaw('(produk.stok + produk.stok_gudang) <= ?', [$batas])
            ->get()
            ->map(fn ($p) => $this->format($p));

        return response()->json([
            'batas' => $batas,
            'data'  => $data,
        ]);
    }
}