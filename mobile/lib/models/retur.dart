import '../utils/parse.dart';

class ReturItem {
  final int id;
  final int transaksiId;
  final int produkId;
  final String namaProduk;
  final int jumlah;
  final String alasan;
  final DateTime tanggal;
  final String? metodeBayar;
  final int? totalTransaksi;

  ReturItem({
    required this.id,
    required this.transaksiId,
    required this.produkId,
    required this.namaProduk,
    required this.jumlah,
    required this.alasan,
    required this.tanggal,
    this.metodeBayar,
    this.totalTransaksi,
  });

  String get nomorTransaksi => 'TRX-$transaksiId';

  factory ReturItem.fromJson(Map<String, dynamic> j) {
    final trx = j['transaksi'] is Map ? j['transaksi'] as Map : null;
    final prod = j['produk'] is Map ? j['produk'] as Map : null;
    return ReturItem(
      id: toInt(j['id']),
      transaksiId: toInt(j['transaksi_id']),
      produkId: toInt(j['produk_id']),
      namaProduk: prod?['nama']?.toString() ??
          j['nama_produk']?.toString() ??
          'Produk #${toInt(j['produk_id'])}',
      jumlah: toInt(j['jumlah']),
      alasan: j['alasan']?.toString() ?? '-',
      tanggal: DateTime.tryParse(j['created_at']?.toString() ?? '') ??
          DateTime.now(),
      metodeBayar: trx?['metode_bayar']?.toString(),
      totalTransaksi: trx != null && trx['total'] != null
          ? toInt(trx['total'])
          : null,
    );
  }
}
