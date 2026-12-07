import 'package:flutter/material.dart';
import '../../main.dart';
import '../../services/laporan_keuangan_service.dart';
import '../../services/laporan_service.dart';
import '../../utils/format.dart';
import '../../widgets/form_helpers.dart';
import 'laporan_widgets.dart';

class LaporanKeuanganPage extends StatefulWidget {
  const LaporanKeuanganPage({super.key});

  @override
  State<LaporanKeuanganPage> createState() => _LaporanKeuanganPageState();
}

class _LaporanKeuanganPageState extends State<LaporanKeuanganPage> {
  String _periode = 'bulan_ini';
  DateTimeRange? _customRange;
  String _tabRincian = 'penjualan'; // 'penjualan' | 'retur' | 'pembelian'

  bool _loading = true;
  String? _error;
  LaporanKeuangan? _laporan;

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
      final hasil = await LaporanKeuanganService.ambil(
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
        title: const Text('Laporan Keuangan'),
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
    final r = l.ringkasan;
    final positif = r.arusKasBersih >= 0;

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
                  'Arus Kas Bersih',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  rupiah(r.arusKasBersih),
                  style: TextStyle(
                    color: positif ? Colors.white : Colors.red.shade200,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Penjualan Bersih: ${rupiah(r.penjualanBersih)}',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: LaporanKartuKecil(
                  judul: 'Penjualan',
                  nilai: rupiah(r.totalPenjualan),
                  warna: Colors.green.shade700,
                  subjudul: '${r.jumlahTransaksi} transaksi',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: LaporanKartuKecil(
                  judul: 'Retur',
                  nilai: rupiah(r.totalRetur),
                  warna: Colors.orange.shade800,
                  subjudul: '${r.jumlahRetur} retur',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LaporanKartuKecil(
            judul: 'Pembelian Barang Masuk',
            nilai: rupiah(r.totalPembelian),
            warna: Colors.red.shade700,
            subjudul: '${r.jumlahBarangMasuk} barang masuk dari supplier',
          ),
          if (l.penjualanPerMetode.isNotEmpty) ...[
            const SizedBox(height: 18),
            const Text(
              'Penjualan per Metode Bayar',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (var i = 0; i < l.penjualanPerMetode.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: LaporanKartuKecil(
                      judul: l.penjualanPerMetode[i].metode.toUpperCase(),
                      nilai: rupiah(l.penjualanPerMetode[i].total),
                      warna: kPrimary,
                      subjudul:
                          '${l.penjualanPerMetode[i].jumlahTransaksi} trx',
                    ),
                  ),
                ],
              ],
            ),
          ],
          const SizedBox(height: 20),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(
                value: 'penjualan',
                label: Text('Penjualan (${l.daftarPenjualan.length})'),
              ),
              ButtonSegment(
                value: 'retur',
                label: Text('Retur (${l.daftarRetur.length})'),
              ),
              ButtonSegment(
                value: 'pembelian',
                label: Text('Beli (${l.daftarPembelian.length})'),
              ),
            ],
            selected: {_tabRincian},
            onSelectionChanged: (s) => setState(() => _tabRincian = s.first),
          ),
          const SizedBox(height: 10),
          ..._daftarRincian(l),
        ],
      ),
    );
  }

  List<Widget> _daftarRincian(LaporanKeuangan l) {
    if (_tabRincian == 'penjualan') {
      if (l.daftarPenjualan.isEmpty) {
        return const [
          Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('Belum ada penjualan pada periode ini.')),
          ),
        ];
      }
      return [
        for (final p in l.daftarPenjualan)
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFE8F5E9),
                child: Icon(Icons.arrow_downward, color: Colors.green),
              ),
              title: Text(
                'Transaksi #${p.id} (${p.metodeBayar.toUpperCase()})',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                '${p.kasir} • ${p.tipePembeli} • ${formatTanggalWaktu(p.createdAt)}',
              ),
              trailing: Text(
                rupiah(p.total),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade700,
                ),
              ),
            ),
          ),
      ];
    }

    if (_tabRincian == 'retur') {
      if (l.daftarRetur.isEmpty) {
        return const [
          Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('Belum ada retur pada periode ini.')),
          ),
        ];
      }
      return [
        for (final r in l.daftarRetur)
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFFFF3E0),
                child: Icon(Icons.assignment_return, color: Colors.orange),
              ),
              title: Text(
                '${r.namaProduk} (${r.jumlah}x)',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                'Trx #${r.transaksiId} • ${r.alasan}\n${formatTanggalWaktu(r.createdAt)}',
              ),
              isThreeLine: true,
              trailing: Text(
                '-${rupiah(r.nilaiRetur)}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.orange.shade800,
                ),
              ),
            ),
          ),
      ];
    }

    if (l.daftarPembelian.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: Text('Belum ada pembelian pada periode ini.')),
        ),
      ];
    }
    return [
      for (final b in l.daftarPembelian)
        Card(
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFFFEBEE),
              child: Icon(Icons.arrow_upward, color: Colors.red),
            ),
            title: Text(
              b.supplier,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              'Nota #${b.id} • ${b.totalItem} item • ${fmtTanggal(b.tanggal)}',
            ),
            trailing: Text(
              '-${rupiah(b.totalNilai)}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.red.shade700,
              ),
            ),
          ),
        ),
    ];
  }
}
