import 'package:flutter/material.dart';
import '../../main.dart';
import 'laba_kotor_page.dart';
import 'laporan_keuangan_page.dart';
import 'laporan_penjualan_page.dart';
import 'laporan_stok_page.dart';

class LaporanMenuPage extends StatelessWidget {
  const LaporanMenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    final menu = <_MenuItem>[
      _MenuItem(
        'Laporan Penjualan',
        'Ringkasan penjualan harian, mingguan, dan bulanan',
        Icons.receipt_long,
        const LaporanPenjualanPage(),
      ),
      _MenuItem(
        'Laba Kotor',
        'Penjualan, modal, margin, dan laba per produk',
        Icons.trending_up,
        const LabaKotorPage(),
      ),
      _MenuItem(
        'Laporan Stok',
        'Stok gudang, stok toko, dan daftar stok menipis',
        Icons.inventory_2,
        const LaporanStokPage(),
      ),
      _MenuItem(
        'Laporan Keuangan',
        'Penjualan, retur, pembelian, dan arus kas bersih',
        Icons.account_balance,
        const LaporanKeuanganPage(),
      ),
    ];

    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        title: const Text('Laporan'),
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final m in menu)
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: kPrimary.withValues(alpha: 0.1),
                  child: Icon(m.ikon, color: kPrimary),
                ),
                title: Text(
                  m.judul,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  m.subjudul,
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => m.halaman),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MenuItem {
  final String judul;
  final String subjudul;
  final IconData ikon;
  final Widget halaman;
  _MenuItem(this.judul, this.subjudul, this.ikon, this.halaman);
}
