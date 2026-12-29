import '../utils/parse.dart';

class TransaksiItem {
  final int? id; // detail_transaksi.id
  final int productId;
  final String nama;
  final String? namaSatuan;
  final int isiSatuan;
  final int qty;
  final int? sisaRetur;
  final int harga;

  TransaksiItem({
    this.id,
    required this.productId,
    required this.nama,
    this.namaSatuan,
    this.isiSatuan = 1,
    required this.qty,
    this.sisaRetur,
    required this.harga,
  });

  /// Sisa unit yang masih boleh diretur untuk baris ini.
  int get maksRetur => sisaRetur ?? qty;

  /// Nama produk lengkap dengan satuan, misal: "Air Mineral 600ml (Dus)".
  String get labelProduk {
    final base = nama.isNotEmpty ? nama : 'Produk #$productId';
    final sat = namaSatuan?.trim() ?? '';
    if (sat.isEmpty) return base;
    if (base.toLowerCase().contains('(${sat.toLowerCase()})')) return base;
    return '$base ($sat)';
  }

  // Mendukung nama field kontrak (produk_id, jumlah) dan nama lama.
  factory TransaksiItem.fromJson(Map<String, dynamic> j) => TransaksiItem(
    id: j['id'] != null ? toInt(j['id']) : null,
    productId: toInt(j['produk_id'] ?? j['product_id']),
    nama: j['nama']?.toString() ??
        j['produk']?['nama']?.toString() ??
        j['product']?['nama']?.toString() ??
        '',
    namaSatuan: j['nama_satuan']?.toString(),
    isiSatuan: toInt(j['isi_satuan']) < 1 ? 1 : toInt(j['isi_satuan']),
    qty: toInt(j['jumlah'] ?? j['qty']),
    sisaRetur: j['sisa_retur'] != null ? toInt(j['sisa_retur']) : null,
    harga: toInt(j['harga']),
  );
}

class Transaksi {
  final int id;
  final String nomor;
  final DateTime tanggal;
  final int total;
  final int bayar;
  final int kembalian;
  final String metodeBayar;
  final String tipePembeli;
  final List<TransaksiItem> items;

  Transaksi({
    required this.id,
    required this.nomor,
    required this.tanggal,
    required this.total,
    this.bayar = 0,
    this.kembalian = 0,
    required this.metodeBayar,
    required this.tipePembeli,
    required this.items,
  });

  factory Transaksi.fromJson(Map<String, dynamic> j) {
    // Backend mengembalikan items dengan key 'detail' (relasi hasMany)
    // atau 'items' (dari KasirService.simpanTransaksi yang sudah memetakan ulang)
    final rawItems = j['detail'] ?? j['items'] ?? [];
    return Transaksi(
      id: toInt(j['id']),
      nomor: j['nomor']?.toString() ?? 'TRX-${j['id']}',
      tanggal: DateTime.tryParse(j['created_at']?.toString() ?? '') ??
          DateTime.now(),
      total: toInt(j['total']),
      bayar: toInt(j['bayar']),
      kembalian: toInt(j['kembalian']),
      metodeBayar: j['metode_bayar']?.toString() ?? '-',
      tipePembeli: j['tipe_pembeli']?.toString() ?? '-',
      items: (rawItems as List)
          .map((e) => TransaksiItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }
}
