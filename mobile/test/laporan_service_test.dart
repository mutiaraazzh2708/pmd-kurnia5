import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pmd_kurnia5/screens/laporan/laporan_menu_page.dart';
import 'package:pmd_kurnia5/screens/laporan/laporan_widgets.dart';
import 'package:pmd_kurnia5/services/laporan_keuangan_service.dart';
import 'package:pmd_kurnia5/services/laporan_service.dart';

void main() {
  group('LaporanPenjualan.fromJson (US-16)', () {
    test('parse respons harian/mingguan dengan angka string', () {
      final res = LaporanPenjualan.fromJson({
        'periode': 'harian',
        'dari': '2026-12-01',
        'sampai': '2026-12-07',
        'total_transaksi': '5',
        'total_penjualan': '750000.00',
        'data': [
          {
            'periode': '2026-12-07',
            'jumlah_transaksi': 3,
            'total_penjualan': '450000.00',
          },
          {
            'periode': 202650,
            'jumlah_transaksi': '2',
            'total_penjualan': 300000,
          },
        ],
      });

      expect(res.periode, 'harian');
      expect(res.totalTransaksi, 5);
      expect(res.totalPenjualan, 750000);
      expect(res.data, hasLength(2));
      expect(res.data[0].periode, '2026-12-07');
      expect(res.data[0].totalPenjualan, 450000);
      expect(res.data[1].periode, '202650');
      expect(res.data[1].jumlahTransaksi, 2);
    });
  });

  group('LaporanLabaKotor.fromJson (US-17)', () {
    test('parse ringkasan dan rincian produk', () {
      final res = LaporanLabaKotor.fromJson({
        'periode': 'hari_ini',
        'tanggal_mulai': '2026-12-07',
        'tanggal_selesai': '2026-12-07',
        'jumlah_transaksi': 1,
        'total_penjualan': 30000,
        'total_modal': 24000,
        'laba_kotor': 6000,
        'margin_persen': 20,
        'rincian_produk': [
          {
            'produk_id': 1,
            'nama': 'Gula Pasir',
            'qty_terjual': 2,
            'penjualan': 30000,
            'modal': 24000,
            'laba_kotor': 6000,
          },
        ],
      });

      expect(res.labaKotor, 6000);
      expect(res.marginPersen, 20);
      expect(res.rincianProduk.single.nama, 'Gula Pasir');
      expect(res.rincianProduk.single.qtyTerjual, 2);
    });
  });

  group('LaporanStok (US-18)', () {
    test('parse item stok dan stok menipis', () {
      final item = ItemLaporanStok.fromJson({
        'id': 2,
        'nama': 'Minyak Goreng',
        'satuan': null,
        'stok_gudang': 2,
        'stok_toko': '3',
        'total': 5,
      });
      expect(item.satuan, '');
      expect(item.stokGudang, 2);
      expect(item.stokToko, 3);
      expect(item.total, 5);

      final menipis = LaporanStokMenipis.fromJson({
        'batas': 10,
        'data': [
          {
            'id': 2,
            'nama': 'Minyak Goreng',
            'satuan': 'Liter',
            'stok_gudang': 2,
            'stok_toko': 3,
            'total': 5,
          },
        ],
      });
      expect(menipis.batas, 10);
      expect(menipis.data.single.nama, 'Minyak Goreng');
    });
  });

  group('LaporanKeuangan.fromJson (US-19)', () {
    test('parse ringkasan, metode bayar, dan daftar', () {
      final res = LaporanKeuangan.fromJson({
        'periode': 'hari_ini',
        'tanggal_mulai': '2026-12-07',
        'tanggal_selesai': '2026-12-07',
        'ringkasan': {
          'total_penjualan': 54000,
          'jumlah_transaksi': 1,
          'total_retur': 18000,
          'jumlah_retur': 1,
          'penjualan_bersih': 36000,
          'total_pembelian': 70000,
          'jumlah_barang_masuk': 1,
          'arus_kas_bersih': -34000,
        },
        'penjualan_per_metode': {
          'tunai': {'jumlah_transaksi': 0, 'total': 0},
          'transfer': {'jumlah_transaksi': 0, 'total': 0},
          'qris': {'jumlah_transaksi': 1, 'total': 54000},
        },
        'daftar_penjualan': [
          {
            'id': 10,
            'tipe_pembeli': 'umum',
            'metode_bayar': 'qris',
            'total': '54000.00',
            'created_at': '2026-12-07 10:00:00',
            'kasir': 'Kasir 1',
          },
        ],
        'daftar_retur': [
          {
            'id': 1,
            'transaksi_id': 10,
            'produk_id': 1,
            'nama_produk': 'Minyak Goreng',
            'jumlah': 1,
            'alasan': 'Kemasan bocor',
            'created_at': '2026-12-07 11:00:00',
            'nilai_retur': '18000.00',
          },
        ],
        'daftar_pembelian': [
          {
            'id': 3,
            'tanggal': '2026-12-07',
            'supplier': 'PT Sumber Jaya',
            'total_item': '5',
            'total_nilai': '70000.00',
          },
        ],
      });

      expect(res.ringkasan.arusKasBersih, -34000);
      expect(res.ringkasan.penjualanBersih, 36000);
      expect(res.penjualanPerMetode, hasLength(3));
      expect(res.daftarPenjualan.single.kasir, 'Kasir 1');
      expect(res.daftarRetur.single.nilaiRetur, 18000);
      expect(res.daftarPembelian.single.totalNilai, 70000);
    });
  });

  group('Helper format dan query', () {
    test('buildPeriodeQuery memprioritaskan tanggal_mulai', () {
      expect(
        LaporanService.buildPeriodeQuery(
          periode: 'bulan_ini',
          tanggalMulai: '2026-12-01',
          tanggalSelesai: '2026-12-07',
        ),
        {'tanggal_mulai': '2026-12-01', 'tanggal_selesai': '2026-12-07'},
      );
      expect(
        LaporanService.buildPeriodeQuery(periode: 'hari_ini'),
        {'periode': 'hari_ini'},
      );
    });

    test('formatPeriodePenjualan memformat harian, mingguan, bulanan', () {
      expect(formatPeriodePenjualan('2026-12-07', 'harian'), '07/12/2026');
      expect(formatPeriodePenjualan('202650', 'mingguan'), 'Minggu 50, 2026');
      expect(formatPeriodePenjualan('2026-12', 'bulanan'), 'Desember 2026');
    });

    test('formatTanggalWaktu memformat timestamp', () {
      expect(formatTanggalWaktu('2026-12-07 14:30:00'), '07/12/2026 14:30');
    });
  });

  testWidgets('LaporanMenuPage menampilkan 4 menu laporan', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LaporanMenuPage()));
    expect(find.text('Laporan Penjualan'), findsOneWidget);
    expect(find.text('Laba Kotor'), findsOneWidget);
    expect(find.text('Laporan Stok'), findsOneWidget);
    expect(find.text('Laporan Keuangan'), findsOneWidget);
  });
}
