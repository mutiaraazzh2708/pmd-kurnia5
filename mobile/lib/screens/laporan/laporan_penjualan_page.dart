import 'package:flutter/material.dart';
import '../../main.dart';
import '../../services/laporan_service.dart';
import '../../utils/format.dart';
import '../../widgets/form_helpers.dart';
import 'laporan_widgets.dart';

class LaporanPenjualanPage extends StatefulWidget {
  const LaporanPenjualanPage({super.key});

  @override
  State<LaporanPenjualanPage> createState() => _LaporanPenjualanPageState();
}

class _LaporanPenjualanPageState extends State<LaporanPenjualanPage> {
  static const List<(String, String)> _opsiPeriode = [
    ('harian', 'Harian'),
    ('mingguan', 'Mingguan'),
    ('bulanan', 'Bulanan'),
  ];

  String _periode = 'harian';
  late DateTime _dari;
  late DateTime _sampai;

  bool _loading = true;
  String? _error;
  LaporanPenjualan? _laporan;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _sampai = DateTime(now.year, now.month, now.day);
    _dari = DateTime(now.year, now.month, 1);
    _muat();
  }

  Future<void> _muat() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final hasil = await LaporanService.getPenjualan(
        periode: _periode,
        dari: tanggalIso(_dari),
        sampai: tanggalIso(_sampai),
      );
      if (!mounted) return;
      setState(() {
        _laporan = hasil;
        _loading = false;
      });
    } on LaporanApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Format data dari server tidak sesuai.';
        _loading = false;
      });
    }
  }

  Future<void> _pilihRentang() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: today,
      initialDateRange: DateTimeRange(start: _dari, end: _sampai),
      helpText: 'Pilih Rentang Tanggal',
      saveText: 'Terapkan',
    );
    if (picked != null) {
      setState(() {
        _dari = picked.start;
        _sampai = picked.end;
      });
      _muat();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        title: const Text('Laporan Penjualan'),
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Pilih rentang tanggal',
            icon: const Icon(Icons.date_range),
            onPressed: _pilihRentang,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<String>(
                    segments: [
                      for (final (key, label) in _opsiPeriode)
                        ButtonSegment(value: key, label: Text(label)),
                    ],
                    selected: {_periode},
                    onSelectionChanged: (s) {
                      final next = s.first;
                      if (_periode == next) return;
                      setState(() => _periode = next);
                      _muat();
                    },
                  ),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: _pilihRentang,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 16, color: kPrimary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${fmtTanggal(tanggalIso(_dari))} – ${fmtTanggal(tanggalIso(_sampai))}',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                        const Text(
                          'Ubah',
                          style: TextStyle(
                            color: kPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _isi()),
        ],
      ),
    );
  }

  Widget _isi() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: kPrimary));
    }
    if (_error != null) {
      return LaporanErrorView(pesan: _error!, onRetry: _muat);
    }

    final l = _laporan!;
    return RefreshIndicator(
      onRefresh: _muat,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: kPrimary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Penjualan',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  rupiah(l.totalPenjualan),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${l.totalTransaksi} transaksi tercatat',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Rincian per Periode',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (l.data.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text('Belum ada transaksi penjualan pada rentang ini.'),
              ),
            ),
          for (final b in l.data)
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: kPrimary.withValues(alpha: 0.1),
                  child: const Icon(Icons.receipt_long, color: kPrimary),
                ),
                title: Text(
                  formatPeriodePenjualan(b.periode, l.periode),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text('${b.jumlahTransaksi} transaksi'),
                trailing: Text(
                  rupiah(b.totalPenjualan),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
