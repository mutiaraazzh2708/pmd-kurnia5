import 'package:flutter/material.dart';
import 'laporan_placeholder_page.dart';

class LaporanMenuPage extends StatelessWidget {
  const LaporanMenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    final menu = <_MenuItem>[
      _MenuItem('Laporan Penjualan', Icons.receipt_long),   // #112
      _MenuItem('Laba Kotor', Icons.trending_up),           // #113
      _MenuItem('Laporan Stok', Icons.inventory_2),         // #114
      _MenuItem('Laporan Keuangan', Icons.account_balance), // #115
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Laporan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final m in menu)
            Card(
              child: ListTile(
                leading: Icon(m.ikon),
                title: Text(m.judul),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LaporanPlaceholderPage(judul: m.judul),
                  ),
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
  final IconData ikon;
  _MenuItem(this.judul, this.ikon);
}