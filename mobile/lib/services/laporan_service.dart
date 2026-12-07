import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_service.dart';

/// Exception khusus pemanggilan endpoint laporan.
class LaporanApiException implements Exception {
  final String message;
  const LaporanApiException(this.message);

  @override
  String toString() => message;
}

/// Helper parsing angka dan request HTTP terautentikasi untuk modul laporan.
class LaporanApi {
  static double angka(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    return double.tryParse('$v') ?? 0;
  }

  static int bulat(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return num.tryParse('$v')?.toInt() ?? 0;
  }

  static Future<dynamic> get(
    String path, {
    Map<String, String>? query,
  }) async {
    final uri = Uri.parse('${ApiService.baseUrl}$path').replace(
      queryParameters: (query != null && query.isNotEmpty) ? query : null,
    );
    final token = await ApiService.getToken();

    final http.Response res;
    try {
      res = await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 15));
    } on SocketException {
      throw const LaporanApiException(
        'Tidak dapat terhubung ke server. Periksa koneksi Anda.',
      );
    } on TimeoutException {
      throw const LaporanApiException('Koneksi timeout. Silakan coba lagi.');
    } catch (_) {
      throw const LaporanApiException('Gagal terhubung ke server.');
    }

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }
    if (res.statusCode == 401) {
      throw const LaporanApiException('Sesi habis, silakan login ulang.');
    }
    if (res.statusCode == 403) {
      throw const LaporanApiException('Anda tidak punya akses ke laporan ini.');
    }

    String pesan = 'Gagal memuat laporan (kode ${res.statusCode}).';
    try {
      final body = jsonDecode(res.body);
      if (body is Map && body['message'] != null) {
        pesan = body['message'].toString();
      }
    } catch (_) {}
    throw LaporanApiException(pesan);
  }
}

// ============================================================================
// US-16: Laporan Penjualan (GET /api/laporan/penjualan)
// ============================================================================

class BarisPenjualan {
  final String periode;
  final int jumlahTransaksi;
  final double totalPenjualan;

  BarisPenjualan({
    required this.periode,
    required this.jumlahTransaksi,
    required this.totalPenjualan,
  });

  factory BarisPenjualan.fromJson(Map<String, dynamic> j) {
    return BarisPenjualan(
      periode: '${j['periode'] ?? '-'}',
      jumlahTransaksi: LaporanApi.bulat(j['jumlah_transaksi']),
      totalPenjualan: LaporanApi.angka(j['total_penjualan']),
    );
  }
}

class LaporanPenjualan {
  final String periode;
  final String dari;
  final String sampai;
  final int totalTransaksi;
  final double totalPenjualan;
  final List<BarisPenjualan> data;

  LaporanPenjualan({
    required this.periode,
    required this.dari,
    required this.sampai,
    required this.totalTransaksi,
    required this.totalPenjualan,
    required this.data,
  });

  factory LaporanPenjualan.fromJson(Map<String, dynamic> j) {
    final list = (j['data'] as List?) ?? [];
    return LaporanPenjualan(
      periode: '${j['periode'] ?? 'harian'}',
      dari: '${j['dari'] ?? ''}',
      sampai: '${j['sampai'] ?? ''}',
      totalTransaksi: LaporanApi.bulat(j['total_transaksi']),
      totalPenjualan: LaporanApi.angka(j['total_penjualan']),
      data: list
          .whereType<Map>()
          .map((e) => BarisPenjualan.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

// ============================================================================
// US-17: Laba Kotor (GET /api/laba-kotor)
// ============================================================================

class RincianLabaProduk {
  final int produkId;
  final String nama;
  final int qtyTerjual;
  final double penjualan;
  final double modal;
  final double labaKotor;

  RincianLabaProduk({
    required this.produkId,
    required this.nama,
    required this.qtyTerjual,
    required this.penjualan,
    required this.modal,
    required this.labaKotor,
  });

  factory RincianLabaProduk.fromJson(Map<String, dynamic> j) {
    return RincianLabaProduk(
      produkId: LaporanApi.bulat(j['produk_id']),
      nama: '${j['nama'] ?? '-'}',
      qtyTerjual: LaporanApi.bulat(j['qty_terjual']),
      penjualan: LaporanApi.angka(j['penjualan']),
      modal: LaporanApi.angka(j['modal']),
      labaKotor: LaporanApi.angka(j['laba_kotor']),
    );
  }
}

class LaporanLabaKotor {
  final String periode;
  final String? tanggalMulai;
  final String? tanggalSelesai;
  final int jumlahTransaksi;
  final double totalPenjualan;
  final double totalModal;
  final double labaKotor;
  final double marginPersen;
  final List<RincianLabaProduk> rincianProduk;

  LaporanLabaKotor({
    required this.periode,
    required this.tanggalMulai,
    required this.tanggalSelesai,
    required this.jumlahTransaksi,
    required this.totalPenjualan,
    required this.totalModal,
    required this.labaKotor,
    required this.marginPersen,
    required this.rincianProduk,
  });

  factory LaporanLabaKotor.fromJson(Map<String, dynamic> j) {
    final list = (j['rincian_produk'] as List?) ?? [];
    return LaporanLabaKotor(
      periode: '${j['periode'] ?? 'bulan_ini'}',
      tanggalMulai: j['tanggal_mulai']?.toString(),
      tanggalSelesai: j['tanggal_selesai']?.toString(),
      jumlahTransaksi: LaporanApi.bulat(j['jumlah_transaksi']),
      totalPenjualan: LaporanApi.angka(j['total_penjualan']),
      totalModal: LaporanApi.angka(j['total_modal']),
      labaKotor: LaporanApi.angka(j['laba_kotor']),
      marginPersen: LaporanApi.angka(j['margin_persen']),
      rincianProduk: list
          .whereType<Map>()
          .map((e) => RincianLabaProduk.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

// ============================================================================
// US-18: Laporan Stok & Stok Menipis (/api/laporan/stok & /laporan/stok-menipis)
// ============================================================================

class ItemLaporanStok {
  final int id;
  final String nama;
  final String satuan;
  final int stokGudang;
  final int stokToko;
  final int total;

  ItemLaporanStok({
    required this.id,
    required this.nama,
    required this.satuan,
    required this.stokGudang,
    required this.stokToko,
    required this.total,
  });

  factory ItemLaporanStok.fromJson(Map<String, dynamic> j) {
    final gudang = LaporanApi.bulat(j['stok_gudang']);
    final toko = LaporanApi.bulat(j['stok_toko']);
    final total = j['total'] != null ? LaporanApi.bulat(j['total']) : gudang + toko;
    return ItemLaporanStok(
      id: LaporanApi.bulat(j['id']),
      nama: '${j['nama'] ?? '-'}',
      satuan: '${j['satuan'] ?? ''}',
      stokGudang: gudang,
      stokToko: toko,
      total: total,
    );
  }
}

class LaporanStokMenipis {
  final int batas;
  final List<ItemLaporanStok> data;

  LaporanStokMenipis({required this.batas, required this.data});

  factory LaporanStokMenipis.fromJson(Map<String, dynamic> j) {
    final list = (j['data'] as List?) ?? [];
    return LaporanStokMenipis(
      batas: LaporanApi.bulat(j['batas']),
      data: list
          .whereType<Map>()
          .map((e) => ItemLaporanStok.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

// ============================================================================
// Service Methods
// ============================================================================

class LaporanService {
  /// US-16: Mengambil ringkasan penjualan (harian, mingguan, bulanan).
  static Future<LaporanPenjualan> getPenjualan({
    required String periode,
    required String dari,
    required String sampai,
  }) async {
    final body = await LaporanApi.get(
      '/laporan/penjualan',
      query: {
        'periode': periode,
        'dari': dari,
        'sampai': sampai,
      },
    );
    if (body is! Map) {
      throw const LaporanApiException('Format data laporan penjualan tidak sesuai.');
    }
    return LaporanPenjualan.fromJson(Map<String, dynamic>.from(body));
  }

  /// US-17: Mengambil laporan laba kotor berdasarkan periode atau rentang tanggal.
  static Future<LaporanLabaKotor> getLabaKotor({
    String? periode,
    String? tanggalMulai,
    String? tanggalSelesai,
  }) async {
    final query = buildPeriodeQuery(
      periode: periode,
      tanggalMulai: tanggalMulai,
      tanggalSelesai: tanggalSelesai,
    );
    final body = await LaporanApi.get('/laba-kotor', query: query);
    if (body is! Map) {
      throw const LaporanApiException('Format data laba kotor tidak sesuai.');
    }
    return LaporanLabaKotor.fromJson(Map<String, dynamic>.from(body));
  }

  /// US-18: Mengambil daftar stok semua produk (gudang, toko, total).
  static Future<List<ItemLaporanStok>> getStok() async {
    final body = await LaporanApi.get('/laporan/stok');
    final List list;
    if (body is List) {
      list = body;
    } else if (body is Map && body['data'] is List) {
      list = body['data'] as List;
    } else {
      throw const LaporanApiException('Format data laporan stok tidak sesuai.');
    }
    return list
        .whereType<Map>()
        .map((e) => ItemLaporanStok.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// US-18: Mengambil daftar produk dengan stok <= [batas].
  static Future<LaporanStokMenipis> getStokMenipis({int batas = 10}) async {
    final body = await LaporanApi.get(
      '/laporan/stok-menipis',
      query: {'batas': '$batas'},
    );
    if (body is! Map) {
      throw const LaporanApiException('Format data stok menipis tidak sesuai.');
    }
    return LaporanStokMenipis.fromJson(Map<String, dynamic>.from(body));
  }

  static Map<String, String> buildPeriodeQuery({
    String? periode,
    String? tanggalMulai,
    String? tanggalSelesai,
  }) {
    if (tanggalMulai != null && tanggalMulai.isNotEmpty) {
      return {
        'tanggal_mulai': tanggalMulai,
        'tanggal_selesai':
            (tanggalSelesai != null && tanggalSelesai.isNotEmpty)
                ? tanggalSelesai
                : tanggalMulai,
      };
    }
    if (periode != null && periode.isNotEmpty) {
      return {'periode': periode};
    }
    return {};
  }
}
