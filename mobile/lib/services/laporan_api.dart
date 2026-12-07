import 'api_client.dart';

// SESUAIKAN: alamat endpoint dari Rafa (cek: php artisan route:list --path=laporan).
// Alamat server dan token memakai ApiClient yang sudah ada.
const String kPathLaporanPenjualan = '/laporan/penjualan';
const String kPathLaporanStok = '/laporan/stok';

num _angka(dynamic v) {
  if (v == null) return 0;
  if (v is num) return v;
  return num.tryParse(v.toString()) ?? 0;
}

String rupiah(num angka) {
  final s = angka.round().abs().toString();
  final hasil =
  s.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.');
  return '${angka < 0 ? '-' : ''}Rp $hasil';
}

// ---------- Model laporan penjualan ----------

class BarisPenjualan {
  final String label;
  final num jumlah;
  final num total;
  BarisPenjualan(this.label, this.jumlah, this.total);

  // Kalau nama field di JSON Rafa berbeda, ubah di sini saja.
  factory BarisPenjualan.fromJson(Map<String, dynamic> j) => BarisPenjualan(
    (j['label'] ?? j['tanggal'] ?? j['nama'] ?? '-').toString(),
    _angka(j['jumlah'] ?? j['qty'] ?? j['jumlah_transaksi']),
    _angka(j['total']),
  );
}

class LaporanPenjualan {
  final num totalPenjualan;
  final int jumlahTransaksi;
  final List<BarisPenjualan> rincian;
  LaporanPenjualan(this.totalPenjualan, this.jumlahTransaksi, this.rincian);

  // Kalau nama field di JSON Rafa berbeda, ubah di sini saja.
  factory LaporanPenjualan.fromJson(Map<String, dynamic> j) {
    final list = (j['rincian'] ?? j['data'] ?? []) as List;
    return LaporanPenjualan(
      _angka(j['total_penjualan'] ?? j['total']),
      _angka(j['jumlah_transaksi'] ?? j['jumlah']).toInt(),
      list
          .map((e) => BarisPenjualan.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

// ---------- Model laporan stok ----------

class BarisStok {
  final String nama;
  final String lokasi;
  final num jumlahTerkecil;
  final Map<String, num> konversi; // contoh: {dus: 5, renceng: 2, eceran: 3}
  final bool? menipisDariServer; // null kalau server tidak mengirim penanda
  BarisStok(this.nama, this.lokasi, this.jumlahTerkecil, this.konversi,
      this.menipisDariServer);

  factory BarisStok.fromJson(Map<String, dynamic> j) {
    final k = <String, num>{};
    final raw = j['konversi'];
    if (raw is Map) {
      raw.forEach((key, v) => k[key.toString()] = _angka(v));
    }
    final m = j['menipis'] ?? j['stok_menipis'];
    return BarisStok(
      (j['nama'] ?? '-').toString(),
      (j['lokasi'] ?? '').toString(),
      _angka(j['jumlah_terkecil'] ?? j['jumlah']),
      k,
      m == null ? null : (m == true || m == 1),
    );
  }
}

// ---------- Pemanggil API (lewat ApiClient yang sudah ada) ----------

class LaporanApi {
  /// periode: 'harian', 'mingguan', atau 'bulanan'
  static Future<LaporanPenjualan> penjualan(String periode) async {
    final data =
    await ApiClient.get('$kPathLaporanPenjualan?periode=$periode');
    return LaporanPenjualan.fromJson(data as Map<String, dynamic>);
  }

  /// lokasi: 'gudang' atau 'toko'
  static Future<List<BarisStok>> stok(String lokasi) async {
    final data = await ApiClient.get('$kPathLaporanStok?lokasi=$lokasi');
    final List list = data is List
        ? data
        : (data is Map ? (data['data'] as List? ?? []) : []);
    return list
        .map((e) => BarisStok.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}