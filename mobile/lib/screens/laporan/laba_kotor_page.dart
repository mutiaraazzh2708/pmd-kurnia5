import 'package:flutter/material.dart';
import '../../main.dart';
import '../../services/laporan_service.dart';
import '../../utils/format.dart';
import '../../widgets/form_helpers.dart';
import 'laporan_widgets.dart';

class LabaKotorPage extends StatefulWidget {
  const LabaKotorPage({super.key});

  @override
  State<LabaKotorPage> createState() => _LabaKotorPageState();
}

class _LabaKotorPageState extends State<LabaKotorPage> {
  String _periode = 'bulan_ini';
  DateTimeRange? _customRange;

  bool _loading = true;
  String? _error;
  LaporanLabaKotor? _laporan;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final hasil = await LaporanService.getLabaKotor(
        periode: _periode == 'kustom' ? null : _periode,
        tanggalMulai:
            _periode == 'kustom' && _customRange != null
                ? tanggalIso(_customRange!.start)
                : null,
        tanggalSelesai:
            _periode == 'kustom' && _customRange != null
                ? tanggalIso(_customRange!.end)
                : null,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        title: const Text('Laba Kotor'),
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          LaporanPeriodeSelector(
            selected: _periode,
            customRange: _customRange,
            onSelectPeriode: (p) {
              setState(() => _periode = p);
              _muat();
            },
            onSelectCustomRange: (range) {
              setState(() {
                _periode = 'kustom';
                _customRange = range;
              });
              _muat();
            },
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
    final positif = l.labaKotor >= 0;

    return RefreshIndicator(
      onRefresh: _muat,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        children: [
          LaporanRentangInfo(
            mulai: l.tanggalMulai,
            selesai: l.tanggalSelesai,
          ),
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
                  'Laba Kotor',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  rupiah(l.labaKotor),
                  style: TextStyle(
                    color: positif ? Colors.white : Colors.red.shade200,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Margin ${l.marginPersen.toStringAsFixed(1)}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${l.jumlahTransaksi} transaksi',
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: LaporanKartuKecil(
                  judul: 'Total Penjualan',
                  nilai: rupiah(l.totalPenjualan),
                  warna: Colors.green.shade700,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: LaporanKartuKecil(
                  judul: 'Total Modal',
                  nilai: rupiah(l.totalModal),
                  warna: Colors.orange.shade800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Rincian per Produk',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (l.rincianProduk.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('Belum ada data penjualan pada periode ini.')),
            ),
          for (final item in l.rincianProduk)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            item.nama,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        Text(
                          rupiah(item.labaKotor),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: item.labaKotor >= 0
                                ? Colors.green.shade700
                                : Colors.red.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Terjual: ${item.qtyTerjual}  •  Penjualan: ${rupiah(item.penjualan)}  •  Modal: ${rupiah(item.modal)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
