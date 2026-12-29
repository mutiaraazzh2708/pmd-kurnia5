import '../utils/parse.dart';

class SatuanProduk {
  final int? id; // null untuk satuan dasar
  final String namaSatuan;
  final int isi;
  final int hargaJual;
  final int hargaGrosir;

  SatuanProduk({
    this.id,
    required this.namaSatuan,
    required this.isi,
    required this.hargaJual,
    required this.hargaGrosir,
  });

  factory SatuanProduk.fromJson(Map<String, dynamic> j) {
    final jual = toInt(j['harga_jual']);
    final grosir =
        j['harga_grosir'] != null ? toInt(j['harga_grosir']) : jual;
    return SatuanProduk(
      id: j['id'] != null ? toInt(j['id']) : null,
      namaSatuan: j['nama_satuan']?.toString() ?? '',
      isi: toInt(j['isi']) < 1 ? 1 : toInt(j['isi']),
      hargaJual: jual,
      hargaGrosir: grosir,
    );
  }
}

class Product {
  final int id;
  final String nama;
  final int stok;
  final int hargaEceran;
  final int hargaGrosir;
  final String satuanDasar;
  final List<SatuanProduk> satuanKonversi;

  Product({
    required this.id,
    required this.nama,
    required this.stok,
    required this.hargaEceran,
    required this.hargaGrosir,
    this.satuanDasar = 'Pcs',
    this.satuanKonversi = const [],
  });

  /// Semua pilihan satuan (satuan dasar + satuan konversi).
  List<SatuanProduk> get opsiSatuan => [
        SatuanProduk(
          id: null,
          namaSatuan: satuanDasar,
          isi: 1,
          hargaJual: hargaEceran,
          hargaGrosir: hargaGrosir,
        ),
        ...satuanKonversi,
      ];

  // Harga menyesuaikan tipe pembeli
  int hargaUntuk(String tipe) =>
      tipe.toLowerCase() == 'grosir' ? hargaGrosir : hargaEceran;

  factory Product.fromJson(Map<String, dynamic> j) {
    final jual = toInt(j['harga_jual'] ?? j['harga_eceran'] ?? j['harga']);
    // harga_grosir dari API, fallback ke 90% harga_jual jika tidak ada
    final grosir = j['harga_grosir'] != null
        ? toInt(j['harga_grosir'])
        : (jual * 0.9).round();

    final satuanRaw = j['satuan'];
    final satuanDasar = satuanRaw is Map
        ? (satuanRaw['nama']?.toString() ?? 'Pcs')
        : (satuanRaw?.toString() ?? 'Pcs');

    final konvRaw = j['satuan_konversi'];
    final konversi = konvRaw is List
        ? konvRaw
            .map((e) =>
                SatuanProduk.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList()
        : <SatuanProduk>[];

    return Product(
      id: toInt(j['id']),
      nama: j['nama']?.toString() ?? '',
      stok: toInt(j['stok']),
      hargaEceran: jual,
      hargaGrosir: grosir,
      satuanDasar: satuanDasar.isEmpty ? 'Pcs' : satuanDasar,
      satuanKonversi: konversi,
    );
  }
}
