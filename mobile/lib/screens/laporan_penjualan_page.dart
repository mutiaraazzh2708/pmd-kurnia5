import 'package:flutter/material.dart';

import '../services/laporan_api.dart';

class LaporanPenjualanPage extends StatefulWidget {
  const LaporanPenjualanPage({super.key});

  @override
  State<LaporanPenjualanPage> createState() => _LaporanPenjualanPageState();
}

class _LaporanPenjualanPageState extends State<LaporanPenjualanPage> {
  String _periode = 'harian';
  late Future<LaporanPenjualan> _future;

  @override
  void initState() {
    super.initState();
    _future = LaporanApi.penjualan(_periode);
  }

  void _muatUlang() {
    setState(() => _future = LaporanApi.penjualan(_periode));
  }

  void _gantiPeriode(String p) {
    _periode = p;
    _muatUlang();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan Penjualan')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'harian', label: Text('Harian')),
                ButtonSegment(value: 'mingguan', label: Text('Mingguan')),
                ButtonSegment(value: 'bulanan', label: Text('Bulanan')),
              ],
              selected: {_periode},
              onSelectionChanged: (s) => _gantiPeriode(s.first),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: FutureBuilder<LaporanPenjualan>(
                future: _future,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snap.hasError) {
                    return _Galat(
                        pesan: snap.error.toString(), onCoba: _muatUlang);
                  }
                  final d = snap.data!;
                  if (d.jumlahTransaksi == 0 && d.rincian.isEmpty) {
                    return const Center(
                        child: Text('Belum ada transaksi pada periode ini'));
                  }
                  return RefreshIndicator(
                    onRefresh: () async => _muatUlang(),
                    child: ListView(
                      children: [
                        Row(
                          children: [
                            Expanded(
                                child: _Kartu(
                                    judul: 'Total penjualan',
                                    nilai: rupiah(d.totalPenjualan))),
                            const SizedBox(width: 12),
                            Expanded(
                                child: _Kartu(
                                    judul: 'Jumlah transaksi',
                                    nilai: '${d.jumlahTransaksi}')),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Text('Rincian',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        ...d.rincian.map((r) => Column(
                          children: [
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(r.label),
                              subtitle: Text('${r.jumlah} transaksi/terjual'),
                              trailing: Text(rupiah(r.total),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                            ),
                            const Divider(height: 1),
                          ],
                        )),
                      ],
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

class _Kartu extends StatelessWidget {
  final String judul;
  final String nilai;
  const _Kartu({required this.judul, required this.nilai});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(judul, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 4),
            Text(nilai,
                style:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class _Galat extends StatelessWidget {
  final String pesan;
  final VoidCallback onCoba;
  const _Galat({required this.pesan, required this.onCoba});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 48),
          const SizedBox(height: 8),
          Text(pesan, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          ElevatedButton(onPressed: onCoba, child: const Text('Coba lagi')),
        ],
      ),
    );
  }
}