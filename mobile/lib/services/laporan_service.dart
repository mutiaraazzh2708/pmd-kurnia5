import '../screens/models/laporan.dart';
import '../screens/laporan/api_client.dart';

/// Memanggil API laporan (hanya untuk peran pemilik):
///   GET /laporan/laba?dari=YYYY-MM-DD&sampai=YYYY-MM-DD
///   GET /laporan/keuangan?dari=YYYY-MM-DD&sampai=YYYY-MM-DD
///
/// ApiClient.get hanya menerima path, jadi parameter tanggal ditulis di path.
/// Format tanggal YYYY-MM-DD aman dipakai tanpa encoding.
/// Pastikan ApiClient.token sudah diisi token pemilik dari login.
class LaporanService {
  Future<LabaKotor> labaKotor(String dari, String sampai) async {
    final json = await ApiClient.get('/laporan/laba?dari=$dari&sampai=$sampai');
    return LabaKotor.fromJson(Map<String, dynamic>.from(json as Map));
  }

  Future<LaporanKeuangan> keuangan(String dari, String sampai) async {
    final json = await ApiClient.get('/laporan/keuangan?dari=$dari&sampai=$sampai');
    return LaporanKeuangan.fromJson(Map<String, dynamic>.from(json as Map));
  }
}