import '../widgets/laporan_widgets.dart' show parseDouble;

/// Balasan GET /api/laporan/laba
class LabaKotor {
  final double penjualan;
  final double modal;
  final double labaKotor;

  const LabaKotor({
    required this.penjualan,
    required this.modal,
    required this.labaKotor,
  });

  factory LabaKotor.fromJson(Map<String, dynamic> json) => LabaKotor(
    penjualan: parseDouble(json['penjualan']),
    modal: parseDouble(json['modal']),
    labaKotor: parseDouble(json['laba_kotor']),
  );

  bool get kosong => penjualan == 0 && modal == 0 && labaKotor == 0;
}

/// Balasan GET /api/laporan/keuangan
class LaporanKeuangan {
  final double penjualan;
  final double retur;
  final double pembelianBarang;
  final double selisih;

  const LaporanKeuangan({
    required this.penjualan,
    required this.retur,
    required this.pembelianBarang,
    required this.selisih,
  });

  factory LaporanKeuangan.fromJson(Map<String, dynamic> json) => LaporanKeuangan(
    penjualan: parseDouble(json['penjualan']),
    retur: parseDouble(json['retur']),
    pembelianBarang: parseDouble(json['pembelian_barang']),
    selisih: parseDouble(json['selisih']),
  );

  bool get kosong =>
      penjualan == 0 && retur == 0 && pembelianBarang == 0 && selisih == 0;
}