import 'package:flutter/material.dart';

// Halaman sementara. Diganti halaman asli di #112 sampai #115.
class LaporanPlaceholderPage extends StatelessWidget {
  final String judul;
  const LaporanPlaceholderPage({super.key, required this.judul});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(judul)),
      body: Center(child: Text('$judul (segera hadir)')),
    );
  }
}