import 'laporan_service.dart';

class RingkasanKeuangan {
  final double totalPenjualan;
  final int jumlahTransaksi;
  final double totalRetur;
  final int jumlahRetur;
  final double penjualanBersih;
  final double totalPembelian;
  final int jumlahBarangMasuk;
  final double arusKasBersih;

  RingkasanKeuangan({
    required this.totalPenjualan,
    required this.jumlahTransaksi,
    required this.totalRetur,
    required this.jumlahRetur,
    required this.penjualanBersih,
    required this.totalPembelian,
    required this.jumlahBarangMasuk,
    required this.arusKasBersih,
  });

  factory RingkasanKeuangan.fromJson(Map<String, dynamic> j) {
    return RingkasanKeuangan(
      totalPenjualan: LaporanApi.angka(j['total_penjualan']),
      jumlahTransaksi: LaporanApi.bulat(j['jumlah_transaksi']),
      totalRetur: LaporanApi.angka(j['total_retur']),
      jumlahRetur: LaporanApi.bulat(j['jumlah_retur']),
      penjualanBersih: LaporanApi.angka(j['penjualan_bersih']),
      totalPembelian: LaporanApi.angka(j['total_pembelian']),
      jumlahBarangMasuk: LaporanApi.bulat(j['jumlah_barang_masuk']),
      arusKasBersih: LaporanApi.angka(j['arus_kas_bersih']),
    );
  }
}

class MetodePembayaranRingkasan {
  final String metode;
  final int jumlahTransaksi;
  final double total;

  MetodePembayaranRingkasan({
    required this.metode,
    required this.jumlahTransaksi,
    required this.total,
  });

  factory MetodePembayaranRingkasan.fromJson(
    String metode,
    Map<String, dynamic> j,
  ) {
    return MetodePembayaranRingkasan(
      metode: metode,
      jumlahTransaksi: LaporanApi.bulat(j['jumlah_transaksi']),
      total: LaporanApi.angka(j['total']),
    );
  }
}

class ItemPenjualanKeuangan {
  final int id;
  final String tipePembeli;
  final String metodeBayar;
  final double total;
  final String createdAt;
  final String kasir;

  ItemPenjualanKeuangan({
    required this.id,
    required this.tipePembeli,
    required this.metodeBayar,
    required this.total,
    required this.createdAt,
    required this.kasir,
  });

  factory ItemPenjualanKeuangan.fromJson(Map<String, dynamic> j) {
    return ItemPenjualanKeuangan(
      id: LaporanApi.bulat(j['id']),
      tipePembeli: '${j['tipe_pembeli'] ?? '-'}',
      metodeBayar: '${j['metode_bayar'] ?? '-'}',
      total: LaporanApi.angka(j['total']),
      createdAt: '${j['created_at'] ?? ''}',
      kasir: '${j['kasir'] ?? '-'}',
    );
  }
}

class ItemReturKeuangan {
  final int id;
  final int transaksiId;
  final int produkId;
  final String namaProduk;
  final int jumlah;
  final String alasan;
  final String createdAt;
  final double nilaiRetur;

  ItemReturKeuangan({
    required this.id,
    required this.transaksiId,
    required this.produkId,
    required this.namaProduk,
    required this.jumlah,
    required this.alasan,
    required this.createdAt,
    required this.nilaiRetur,
  });

  factory ItemReturKeuangan.fromJson(Map<String, dynamic> j) {
    return ItemReturKeuangan(
      id: LaporanApi.bulat(j['id']),
      transaksiId: LaporanApi.bulat(j['transaksi_id']),
      produkId: LaporanApi.bulat(j['produk_id']),
      namaProduk: '${j['nama_produk'] ?? '-'}',
      jumlah: LaporanApi.bulat(j['jumlah']),
      alasan: '${j['alasan'] ?? '-'}',
      createdAt: '${j['created_at'] ?? ''}',
      nilaiRetur: LaporanApi.angka(j['nilai_retur']),
    );
  }
}

class ItemPembelianKeuangan {
  final int id;
  final String tanggal;
  final String supplier;
  final int totalItem;
  final double totalNilai;

  ItemPembelianKeuangan({
    required this.id,
    required this.tanggal,
    required this.supplier,
    required this.totalItem,
    required this.totalNilai,
  });

  factory ItemPembelianKeuangan.fromJson(Map<String, dynamic> j) {
    return ItemPembelianKeuangan(
      id: LaporanApi.bulat(j['id']),
      tanggal: '${j['tanggal'] ?? ''}',
      supplier: '${j['supplier'] ?? 'Supplier tidak tercatat'}',
      totalItem: LaporanApi.bulat(j['total_item']),
      totalNilai: LaporanApi.angka(j['total_nilai']),
    );
  }
}

class LaporanKeuangan {
  final String periode;
  final String? tanggalMulai;
  final String? tanggalSelesai;
  final RingkasanKeuangan ringkasan;
  final List<MetodePembayaranRingkasan> penjualanPerMetode;
  final List<ItemPenjualanKeuangan> daftarPenjualan;
  final List<ItemReturKeuangan> daftarRetur;
  final List<ItemPembelianKeuangan> daftarPembelian;

  LaporanKeuangan({
    required this.periode,
    required this.tanggalMulai,
    required this.tanggalSelesai,
    required this.ringkasan,
    required this.penjualanPerMetode,
    required this.daftarPenjualan,
    required this.daftarRetur,
    required this.daftarPembelian,
  });

  factory LaporanKeuangan.fromJson(Map<String, dynamic> j) {
    final ringkasanMap = j['ringkasan'] is Map
        ? Map<String, dynamic>.from(j['ringkasan'] as Map)
        : <String, dynamic>{};

    final metodeMap = j['penjualan_per_metode'] is Map
        ? Map<String, dynamic>.from(j['penjualan_per_metode'] as Map)
        : <String, dynamic>{};

    final metodeList = <MetodePembayaranRingkasan>[];
    for (final entry in metodeMap.entries) {
      if (entry.value is Map) {
        metodeList.add(
          MetodePembayaranRingkasan.fromJson(
            entry.key,
            Map<String, dynamic>.from(entry.value as Map),
          ),
        );
      }
    }

    return LaporanKeuangan(
      periode: '${j['periode'] ?? 'bulan_ini'}',
      tanggalMulai: j['tanggal_mulai']?.toString(),
      tanggalSelesai: j['tanggal_selesai']?.toString(),
      ringkasan: RingkasanKeuangan.fromJson(ringkasanMap),
      penjualanPerMetode: metodeList,
      daftarPenjualan: ((j['daftar_penjualan'] as List?) ?? [])
          .whereType<Map>()
          .map((e) => ItemPenjualanKeuangan.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      daftarRetur: ((j['daftar_retur'] as List?) ?? [])
          .whereType<Map>()
          .map((e) => ItemReturKeuangan.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      daftarPembelian: ((j['daftar_pembelian'] as List?) ?? [])
          .whereType<Map>()
          .map((e) => ItemPembelianKeuangan.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

class LaporanKeuanganService {
  /// US-19: Mengambil laporan keuangan dari GET /api/laporan-keuangan.
  /// [periode]: 'hari_ini' | 'minggu_ini' | 'bulan_ini' | 'semua'
  static Future<LaporanKeuangan> ambil({
    String? periode,
    String? tanggalMulai,
    String? tanggalSelesai,
  }) async {
    final query = LaporanService.buildPeriodeQuery(
      periode: periode,
      tanggalMulai: tanggalMulai,
      tanggalSelesai: tanggalSelesai,
    );
    final body = await LaporanApi.get('/laporan-keuangan', query: query);
    if (body is! Map) {
      throw const LaporanApiException('Format data laporan keuangan tidak sesuai.');
    }
    return LaporanKeuangan.fromJson(Map<String, dynamic>.from(body));
  }
}
