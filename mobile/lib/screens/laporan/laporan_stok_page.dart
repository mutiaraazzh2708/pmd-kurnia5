import 'package:flutter/material.dart';
import '../../main.dart';
import '../../services/laporan_service.dart';
import 'laporan_widgets.dart';

class LaporanStokPage extends StatefulWidget {
  const LaporanStokPage({super.key});

  @override
  State<LaporanStokPage> createState() => _LaporanStokPageState();
}

class _LaporanStokPageState extends State<LaporanStokPage> {
  static const List<int> _opsiBatas = [5, 10, 20, 50];

  bool _hanyaMenipis = false;
  int _batas = 10;
  String _query = '';

  bool _loading = true;
  String? _error;
  List<ItemLaporanStok> _items = [];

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
      final List<ItemLaporanStok> hasil;
      if (_hanyaMenipis) {
        final res = await LaporanService.getStokMenipis(batas: _batas);
        hasil = res.data;
      } else {
        hasil = await LaporanService.getStok();
      }
      if (!mounted) return;
      setState(() {
        _items = hasil;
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

  Future<void> _ubahBatasKustom() async {
    final ctrl = TextEditingController(text: '$_batas');
    final baru = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Batas Stok Menipis'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Batas maksimal total stok',
            hintText: 'Contoh: 15',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final n = int.tryParse(ctrl.text.trim());
              if (n != null && n >= 0) {
                Navigator.pop(ctx, n);
              }
            },
            child: const Text('Terapkan'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (baru != null && baru != _batas) {
      setState(() => _batas = baru);
      _muat();
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? _items
        : _items.where((e) => e.nama.toLowerCase().contains(q)).toList();

    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        title: const Text('Laporan Stok'),
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Semua Stok')),
                  ButtonSegment(value: true, label: Text('Stok Menipis')),
                ],
                selected: {_hanyaMenipis},
                onSelectionChanged: (s) {
                  final next = s.first;
                  if (_hanyaMenipis == next) return;
                  setState(() => _hanyaMenipis = next);
                  _muat();
                },
              ),
            ),
          ),
          if (_hanyaMenipis)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Row(
                children: [
                  Text(
                    'Batas ≤ ',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  for (final b in _opsiBatas) ...[
                    ChoiceChip(
                      label: Text('$b'),
                      selected: _batas == b,
                      onSelected: (_) {
                        if (_batas == b) return;
                        setState(() => _batas = b);
                        _muat();
                      },
                    ),
                    const SizedBox(width: 6),
                  ],
                  ActionChip(
                    avatar: const Icon(Icons.edit, size: 16),
                    label: Text(
                      _opsiBatas.contains(_batas) ? 'Kustom' : 'Kustom ($_batas)',
                    ),
                    onPressed: _ubahBatasKustom,
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'Cari nama produk...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(child: _isi(filtered)),
        ],
      ),
    );
  }

  Widget _isi(List<ItemLaporanStok> data) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: kPrimary));
    }
    if (_error != null) {
      return LaporanErrorView(pesan: _error!, onRetry: _muat);
    }

    final totalGudang = _items.fold<int>(0, (s, e) => s + e.stokGudang);
    final totalToko = _items.fold<int>(0, (s, e) => s + e.stokToko);

    return RefreshIndicator(
      onRefresh: _muat,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        children: [
          Row(
            children: [
              Expanded(
                child: LaporanKartuKecil(
                  judul: _hanyaMenipis ? 'Produk Menipis' : 'Total Produk',
                  nilai: '${_items.length}',
                  warna: _hanyaMenipis ? Colors.red.shade700 : kPrimary,
                  subjudul: _hanyaMenipis ? 'Batas total ≤ $_batas' : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: LaporanKartuKecil(
                  judul: 'Stok Gudang',
                  nilai: '$totalGudang',
                  warna: Colors.blueGrey.shade700,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: LaporanKartuKecil(
                  judul: 'Stok Toko',
                  nilai: '$totalToko',
                  warna: Colors.teal.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (data.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  _hanyaMenipis
                      ? 'Tidak ada produk dengan stok menipis (≤ $_batas).'
                      : 'Produk tidak ditemukan.',
                ),
              ),
            ),
          for (final item in data) _kartuProduk(item),
        ],
      ),
    );
  }

  Widget _kartuProduk(ItemLaporanStok item) {
    final habis = item.total <= 0;
    final menipis = item.total <= _batas;
    final Color statusColor = habis
        ? Colors.red
        : menipis
            ? Colors.orange.shade800
            : Colors.green.shade700;
    final String statusLabel = habis
        ? 'Habis'
        : menipis
            ? 'Menipis'
            : 'Aman';
    final satuanSuffix = item.satuan.isEmpty ? '' : ' ${item.satuan}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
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
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    statusLabel,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _kolomLokasi('Gudang', '${item.stokGudang}$satuanSuffix'),
                _kolomLokasi('Toko', '${item.stokToko}$satuanSuffix'),
                _kolomLokasi(
                  'Total',
                  '${item.total}$satuanSuffix',
                  highlightColor: menipis ? statusColor : kPrimary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _kolomLokasi(String label, String nilai, {Color? highlightColor}) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 2),
          Text(
            nilai,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: highlightColor ?? Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
