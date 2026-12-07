import 'package:flutter/material.dart';

import '../services/laporan_api.dart';

class LaporanStokPage extends StatefulWidget {
  const LaporanStokPage({super.key});

  @override
  State<LaporanStokPage> createState() => _LaporanStokPageState();
}

class _LaporanStokPageState extends State<LaporanStokPage> {
  // Dipakai HANYA kalau server tidak mengirim penanda "menipis".
  // Satuan: satuan terkecil (eceran). Tanyakan angka resminya ke Rafa/Mutiara.
  static const int batasMenipis = 20;

  String _lokasi = 'gudang';
  late Future<List<BarisStok>> _future;

  @override
  void initState() {
    super.initState();
    _future = LaporanApi.stok(_lokasi);
  }

  void _muatUlang() {
    setState(() => _future = LaporanApi.stok(_lokasi));
  }

  void _gantiLokasi(String l) {
    _lokasi = l;
    _muatUlang();
  }

  bool _menipis(BarisStok s) =>
      s.menipisDariServer ?? (s.jumlahTerkecil <= batasMenipis);

  String _teksKonversi(BarisStok s) {
    final bagian = s.konversi.entries
        .where((e) => e.value > 0)
        .map((e) => '${e.value} ${e.key}')
        .toList();
    return bagian.isEmpty ? '0' : bagian.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan Stok')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'gudang', label: Text('Gudang')),
                ButtonSegment(value: 'toko', label: Text('Toko')),
              ],
              selected: {_lokasi},
              onSelectionChanged: (s) => _gantiLokasi(s.first),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: FutureBuilder<List<BarisStok>>(
                future: _future,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snap.hasError) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.error_outline, size: 48),
                          const SizedBox(height: 8),
                          Text(snap.error.toString(),
                              textAlign: TextAlign.center),
                          const SizedBox(height: 8),
                          ElevatedButton(
                              onPressed: _muatUlang,
                              child: const Text('Coba lagi')),
                        ],
                      ),
                    );
                  }
                  final daftar = snap.data!;
                  if (daftar.isEmpty) {
                    return const Center(
                        child: Text('Belum ada data stok di lokasi ini'));
                  }
                  return RefreshIndicator(
                    onRefresh: () async => _muatUlang(),
                    child: ListView.builder(
                      itemCount: daftar.length,
                      itemBuilder: (context, i) {
                        final s = daftar[i];
                        final menipis = _menipis(s);
                        return Card(
                          child: ListTile(
                            title: Text(s.nama),
                            subtitle: Text(_teksKonversi(s)),
                            trailing: menipis
                                ? Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.warning_amber,
                                      size: 16, color: Colors.red),
                                  SizedBox(width: 4),
                                  Text('Stok menipis',
                                      style: TextStyle(
                                          color: Colors.red,
                                          fontSize: 12)),
                                ],
                              ),
                            )
                                : null,
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}