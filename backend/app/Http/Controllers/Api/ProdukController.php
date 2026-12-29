<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Produk;
use App\Models\ProdukSatuan;
use App\Models\Satuan;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class ProdukController extends Controller
{
    public function index(Request $request)
    {
        $query = Produk::with(['satuan', 'satuanKonversi'])->orderBy('nama');

        if ($request->filled('cari')) {
            $query->where('nama', 'like', '%' . $request->cari . '%');
        }

        return response()->json($query->get());
    }

    public function store(Request $request)
    {
        // Support baik format satuan_dasar (teks dari mobile) maupun satuan_id
        if ($request->filled('satuan_dasar') && !$request->filled('satuan_id')) {
            $satuan = Satuan::firstOrCreate(['nama' => $request->satuan_dasar]);
            $request->merge(['satuan_id' => $satuan->id]);
        }
        if ($request->filled('stok_awal') && !$request->filled('stok')) {
            $request->merge(['stok' => $request->stok_awal]);
        }

        $data = $request->validate([
            'nama'                           => 'required|string|max:255',
            'satuan_id'                      => 'required|integer|exists:satuan,id',
            'harga_beli'                     => 'required|numeric|min:0',
            'harga_jual'                     => 'required|numeric|min:0',
            'harga_grosir'                   => 'nullable|numeric|min:0',
            'stok'                           => 'required|integer|min:0',
            'satuan_konversi'                => 'nullable|array',
            'satuan_konversi.*.nama_satuan'  => 'required|string|max:50',
            'satuan_konversi.*.isi'          => 'required|integer|min:1',
            'satuan_konversi.*.harga_jual'   => 'required|numeric|min:0',
            'satuan_konversi.*.harga_grosir' => 'nullable|numeric|min:0',
        ]);

        $produk = DB::transaction(function () use ($data) {
            $konversi = $data['satuan_konversi'] ?? [];
            unset($data['satuan_konversi']);

            $produk = Produk::create($data);
            $this->syncKonversi($produk, $konversi);

            return $produk;
        });

        return response()->json($produk->load(['satuan', 'satuanKonversi']), 201);
    }

    public function update(Request $request, $id)
    {
        // Support baik format satuan_dasar maupun satuan_id
        if ($request->filled('satuan_dasar') && !$request->filled('satuan_id')) {
            $satuan = Satuan::firstOrCreate(['nama' => $request->satuan_dasar]);
            $request->merge(['satuan_id' => $satuan->id]);
        }
        if ($request->filled('stok_awal') && !$request->filled('stok')) {
            $request->merge(['stok' => $request->stok_awal]);
        }

        $data = $request->validate([
            'nama'                           => 'required|string|max:255',
            'satuan_id'                      => 'required|integer|exists:satuan,id',
            'harga_beli'                     => 'required|numeric|min:0',
            'harga_jual'                     => 'required|numeric|min:0',
            'harga_grosir'                   => 'nullable|numeric|min:0',
            'stok'                           => 'sometimes|integer|min:0',
            'satuan_konversi'                => 'nullable|array',
            'satuan_konversi.*.nama_satuan'  => 'required|string|max:50',
            'satuan_konversi.*.isi'          => 'required|integer|min:1',
            'satuan_konversi.*.harga_jual'   => 'required|numeric|min:0',
            'satuan_konversi.*.harga_grosir' => 'nullable|numeric|min:0',
        ]);

        $produk = Produk::findOrFail($id);

        DB::transaction(function () use ($produk, $data, $request) {
            $hasKonversi = $request->has('satuan_konversi');
            $konversi = $data['satuan_konversi'] ?? [];
            unset($data['satuan_konversi']);

            $produk->update($data);

            if ($hasKonversi) {
                $this->syncKonversi($produk, $konversi);
            }
        });

        return response()->json($produk->load(['satuan', 'satuanKonversi']));
    }

    public function destroy($id)
    {
        $produk = Produk::findOrFail($id);
        $produk->delete();

        return response()->json(['message' => 'Produk berhasil dihapus']);
    }

    public function autocomplete(Request $request)
    {
        $data = $request->validate([
            'q' => 'required|string|min:2',
        ], [
            'q.required' => 'Kata kunci wajib diisi',
            'q.min' => 'Ketik minimal 2 huruf',
        ]);

        $hasil = Produk::with(['satuan:id,nama', 'satuanKonversi'])
            ->where('nama', 'like', '%' . $data['q'] . '%')
            ->orderBy('nama')
            ->limit(10)
            ->get()
            ->map(fn ($p) => [
                'id'              => $p->id,
                'nama'            => $p->nama,
                'satuan'          => $p->satuan?->nama ?? 'pcs',
                'harga_jual'      => $p->harga_jual,
                'harga_grosir'    => $p->harga_grosir ?? $p->harga_jual,
                'stok'            => $p->stok,
                'satuan_konversi' => $p->satuanKonversi,
            ]);

        return response()->json($hasil);
    }

    private function syncKonversi(Produk $produk, array $konversi): void
    {
        $produk->satuanKonversi()->delete();

        foreach ($konversi as $k) {
            ProdukSatuan::create([
                'produk_id'    => $produk->id,
                'nama_satuan'  => trim($k['nama_satuan']),
                'isi'          => (int) $k['isi'],
                'harga_jual'   => $k['harga_jual'],
                'harga_grosir' => $k['harga_grosir'] ?? null,
            ]);
        }
    }
}
