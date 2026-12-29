import 'package:flutter/material.dart';
import '../models/retur.dart';
import '../models/transaksi.dart';
import '../services/kasir_service.dart';
import '../utils/format.dart';
import '../widgets/kasir_bottom_nav.dart';

class ReturScreen extends StatefulWidget {
  final Transaksi? transaksiAwal;
  const ReturScreen({super.key, this.transaksiAwal});

  @override
  State<ReturScreen> createState() => _ReturScreenState();
}

class _ReturScreenState extends State<ReturScreen> {
  static const _kPrimary = Color(0xFF1B3252);
  static const _kBg = Color(0xFFF4F6F9);

  int _tabIndex = 0; // 0 = Input Retur, 1 = Riwayat Retur

  // State Input Retur
  final _formKey = GlobalKey<FormState>();
  final _qtyCtrl = TextEditingController(text: '1');
  final _alasanLainnyaCtrl = TextEditingController();
  String? _alasanTerpilih = 'Barang rusak';

  List<Transaksi> _daftarTrx = [];
  Transaksi? _trx;
  TransaksiItem? _item;

  bool _loadingTrx = true;
  bool _loadingDetail = false;
  bool _menyimpan = false;

  // State Riwayat Retur
  final _cariReturCtrl = TextEditingController();
  String _queryRetur = '';
  List<ReturItem> _riwayatRetur = [];
  bool _loadingRiwayat = false;
  String? _errorRiwayat;

  static const List<String> _daftarAlasan = [
    'Barang rusak',
    'Kadaluarsa',
    'Salah produk',
    'Kemasan bocor / cacat',
    'Lainnya',
  ];

  @override
  void initState() {
    super.initState();
    _muatTransaksi();
    _muatRiwayatRetur();
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _alasanLainnyaCtrl.dispose();
    _cariReturCtrl.dispose();
    super.dispose();
  }

  void _snack(String m, {bool error = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(m),
      backgroundColor: error ? Colors.red : Colors.green,
    ));
  }

  Future<void> _muatTransaksi() async {
    setState(() => _loadingTrx = true);
    try {
      final data = await KasirService.riwayat('semua');
      if (!mounted) return;
      setState(() {
        _daftarTrx = data;
        if (widget.transaksiAwal != null) {
          final target = data.firstWhere(
            (t) => t.id == widget.transaksiAwal!.id,
            orElse: () => widget.transaksiAwal!,
          );
          _pilihTransaksi(target);
        } else if (data.isNotEmpty) {
          _pilihTransaksi(data.first);
        }
      });
    } catch (e) {
      _snack(e.toString());
    } finally {
      if (mounted) setState(() => _loadingTrx = false);
    }
  }

  Future<void> _muatRiwayatRetur() async {
    setState(() {
      _loadingRiwayat = true;
      _errorRiwayat = null;
    });
    try {
      final data = await KasirService.riwayatRetur();
      if (!mounted) return;
      setState(() => _riwayatRetur = data);
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorRiwayat = e.toString());
    } finally {
      if (mounted) setState(() => _loadingRiwayat = false);
    }
  }

  List<TransaksiItem> get _itemBisaRetur =>
      (_trx?.items ?? []).where((e) => e.maksRetur > 0).toList();

  Future<void> _pilihTransaksi(Transaksi? t) async {
    if (t == null) return;
    setState(() {
      _trx = t;
      _item = null;
      _loadingDetail = true;
    });
    try {
      final detail = await KasirService.detail(t.id);
      if (!mounted) return;
      final sisaItems = detail.items.where((e) => e.maksRetur > 0).toList();
      setState(() {
        _trx = detail;
        _item = sisaItems.isNotEmpty ? sisaItems.first : null;
        _qtyCtrl.text = '1';
      });
    } catch (e) {
      _snack(e.toString());
    } finally {
      if (mounted) setState(() => _loadingDetail = false);
    }
  }

  Future<void> _bukaPemilihTransaksi() async {
    final dipilih = await showModalBottomSheet<Transaksi>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _TransaksiPickerSheet(
        daftar: _daftarTrx,
        terpilihId: _trx?.id,
      ),
    );
    if (dipilih != null && mounted) {
      _pilihTransaksi(dipilih);
    }
  }

  int get _nilaiRetur {
    if (_item == null) return 0;
    final qty = int.tryParse(_qtyCtrl.text.trim()) ?? 0;
    return _item!.harga * qty;
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    if (_trx == null) {
      _snack('Transaksi wajib dipilih');
      return;
    }
    if (_item == null) {
      _snack('Pilih produk yang akan diretur');
      return;
    }

    setState(() => _menyimpan = true);
    try {
      final alasanFinal = _alasanTerpilih == 'Lainnya'
          ? _alasanLainnyaCtrl.text.trim()
          : (_alasanTerpilih ?? 'Barang rusak');

      await KasirService.simpanRetur(
        transaksiId: _trx!.id,
        productId: _item!.productId,
        detailTransaksiId: _item!.id,
        qty: int.parse(_qtyCtrl.text.trim()),
        alasan: alasanFinal,
      );
      if (!mounted) return;
      _snack('Retur berhasil disimpan', error: false);

      if (widget.transaksiAwal != null) {
        Navigator.pop(context);
        return;
      }

      _qtyCtrl.text = '1';
      _alasanLainnyaCtrl.clear();
      await _pilihTransaksi(_trx);
      await _muatRiwayatRetur();
      if (mounted) setState(() => _tabIndex = 1);
    } catch (e) {
      _snack(e.toString());
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      body: Column(
        children: [
          // Header curved navy
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: _kPrimary,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 20, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'KASIR',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Retur Barang',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Tab Segmented Pill: Input Retur | Riwayat Retur
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Container(
              height: 44,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFE5EDF6),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  _tabPill(0, 'Input Retur'),
                  _tabPill(1, 'Riwayat Retur'),
                ],
              ),
            ),
          ),

          // Konten Tab
          Expanded(
            child: _tabIndex == 0 ? _buildFormTab() : _buildRiwayatTab(),
          ),

          // Floating Bottom Nav
          const KasirBottomNav(currentIndex: 1),
        ],
      ),
    );
  }

  Widget _tabPill(int index, String label) {
    final active = _tabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => _tabIndex = index);
          if (index == 1 && _riwayatRetur.isEmpty && !_loadingRiwayat) {
            _muatRiwayatRetur();
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: active ? _kPrimary : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: active ? Colors.white : _kPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormTab() {
    if (_loadingTrx) {
      return const Center(child: CircularProgressIndicator(color: _kPrimary));
    }
    if (_daftarTrx.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.receipt_long_outlined,
                size: 56, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              'Belum ada transaksi untuk diretur',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
            ),
          ],
        ),
      );
    }

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Pemilih Transaksi Cepat (Searchable)
          _label('TRANSAKSI'),
          InkWell(
            onTap: _bukaPemilihTransaksi,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: _kPrimary, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _trx == null
                        ? Text(
                            'Cari no. struk atau nama produk...',
                            style: TextStyle(
                                color: Colors.grey.shade400, fontSize: 14),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_trx!.nomor} – ${tanggal(_trx!.tanggal)}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: _kPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${rupiah(_trx!.total)} • ${_trx!.metodeBayar.toUpperCase()} • Ketuk untuk ganti/cari',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                  ),
                  Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade600),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          if (_loadingDetail)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Center(
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: _kPrimary),
              ),
            ),

          // Label PRODUK
          _label('PRODUK'),
          if (!_loadingDetail && _trx != null && _itemBisaRetur.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFFE082)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Color(0xFFF57F17), size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Semua barang pada transaksi ini sudah diretur.',
                      style: TextStyle(
                        color: Color(0xFF795548),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            DropdownButtonFormField<TransaksiItem>(
              key: ValueKey('${_trx?.id}_${_itemBisaRetur.length}'),
              initialValue: _itemBisaRetur.contains(_item) ? _item : null,
              isExpanded: true,
              decoration: _inputDecoration('Pilih produk'),
              items: _itemBisaRetur
                  .map((e) => DropdownMenuItem(
                        value: e,
                        child: Text(
                          '${e.labelProduk} • sisa ${e.maksRetur} • ${rupiah(e.harga)}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ))
                  .toList(),
              onChanged: (v) {
                setState(() {
                  _item = v;
                  if (v != null) {
                    _qtyCtrl.text = '1';
                  }
                });
              },
              validator: (v) => v == null ? 'Pilih produk yang diretur' : null,
            ),

          const SizedBox(height: 16),

          // Label JUMLAH RETUR
          _label('JUMLAH RETUR'),
          TextFormField(
            controller: _qtyCtrl,
            enabled: _itemBisaRetur.isNotEmpty,
            keyboardType: TextInputType.number,
            decoration: _inputDecoration('Jumlah retur').copyWith(
              helperText: _item != null
                  ? 'Maksimal ${_item!.maksRetur}${_item!.namaSatuan != null && _item!.namaSatuan!.isNotEmpty ? " ${_item!.namaSatuan}" : ""} (sisa yang bisa diretur)'
                  : null,
            ),
            onChanged: (_) => setState(() {}),
            validator: (v) {
              if (_itemBisaRetur.isEmpty) return null;
              final n = int.tryParse(v ?? '');
              if (n == null) return 'Jumlah harus berupa angka';
              if (n < 1) return 'Jumlah harus lebih dari 0';
              if (_item != null && n > _item!.maksRetur) {
                return 'Jumlah melebihi sisa retur (${_item!.maksRetur})';
              }
              return null;
            },
          ),

          const SizedBox(height: 16),

          // Label ALASAN RETUR
          _label('ALASAN RETUR'),
          DropdownButtonFormField<String>(
            initialValue: _alasanTerpilih,
            isExpanded: true,
            decoration: _inputDecoration('Pilih alasan retur'),
            items: _daftarAlasan
                .map((a) => DropdownMenuItem(
                      value: a,
                      child: Text(a, style: const TextStyle(fontSize: 14)),
                    ))
                .toList(),
            onChanged: (v) => setState(() => _alasanTerpilih = v),
            validator: (v) =>
                (v == null || v.isEmpty) ? 'Alasan retur wajib dipilih' : null,
          ),

          if (_alasanTerpilih == 'Lainnya') ...[
            const SizedBox(height: 12),
            _label('TULIS ALASAN RETUR'),
            TextFormField(
              controller: _alasanLainnyaCtrl,
              maxLines: 2,
              decoration:
                  _inputDecoration('Contoh: Kemasan penyok saat pengiriman'),
              validator: (v) {
                if (_alasanTerpilih == 'Lainnya' &&
                    (v == null || v.trim().isEmpty)) {
                  return 'Alasan retur wajib diisi';
                }
                return null;
              },
            ),
          ],

          const SizedBox(height: 20),

          // Label NILAI RETUR
          _label('NILAI RETUR'),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFEBF3FC),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFD4E6FA)),
            ),
            child: Text(
              rupiah(_nilaiRetur),
              style: const TextStyle(
                color: _kPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 28),

          // Tombol Simpan Retur
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed:
                  (_menyimpan || _itemBisaRetur.isEmpty) ? null : _simpan,
              style: ElevatedButton.styleFrom(
                backgroundColor: _kPrimary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: _menyimpan
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Text(
                      'Simpan Retur',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),

          const SizedBox(height: 12),

          // Tombol Batal
          SizedBox(
            height: 50,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: _kPrimary,
                side: const BorderSide(color: _kPrimary, width: 1.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Batal',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildRiwayatTab() {
    final q = _queryRetur.toLowerCase();
    final filtered = _riwayatRetur.where((r) {
      if (q.isEmpty) return true;
      return r.nomorTransaksi.toLowerCase().contains(q) ||
          '${r.transaksiId}'.contains(q) ||
          r.namaProduk.toLowerCase().contains(q) ||
          r.alasan.toLowerCase().contains(q) ||
          tanggal(r.tanggal).toLowerCase().contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: TextField(
              controller: _cariReturCtrl,
              onChanged: (v) => setState(() => _queryRetur = v.trim()),
              decoration: InputDecoration(
                prefixIcon:
                    Icon(Icons.search, color: Colors.grey.shade500, size: 22),
                hintText: 'Cari no. struk, produk, atau alasan...',
                hintStyle:
                    TextStyle(color: Colors.grey.shade400, fontSize: 14),
                border: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
          ),
        ),
        Expanded(
          child: _loadingRiwayat
              ? const Center(
                  child: CircularProgressIndicator(color: _kPrimary))
              : _errorRiwayat != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(_errorRiwayat!, textAlign: TextAlign.center),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: _muatRiwayatRetur,
                              child: const Text('Coba Lagi'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.assignment_return_outlined,
                                  size: 56, color: Colors.grey.shade400),
                              const SizedBox(height: 10),
                              Text(
                                q.isEmpty
                                    ? 'Belum ada riwayat retur'
                                    : 'Retur tidak ditemukan',
                                style: TextStyle(
                                    color: Colors.grey.shade600, fontSize: 14),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _muatRiwayatRetur,
                          color: _kPrimary,
                          child: ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                            itemCount: filtered.length,
                            itemBuilder: (_, i) {
                              final r = filtered[i];
                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border:
                                      Border.all(color: Colors.grey.shade200),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFD8EAFD),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Text(
                                            'QTY',
                                            style: TextStyle(
                                              color: _kPrimary,
                                              fontSize: 9,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          Text(
                                            '${r.jumlah}',
                                            style: const TextStyle(
                                              color: _kPrimary,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            r.namaProduk,
                                            style: const TextStyle(
                                              color: _kPrimary,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            '${r.nomorTransaksi} • ${tanggal(r.tanggal)}${r.metodeBayar != null ? " • ${r.metodeBayar!.toUpperCase()}" : ""}',
                                            style: TextStyle(
                                              color: Colors.grey.shade600,
                                              fontSize: 11,
                                            ),
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            'Alasan: ${r.alasan}',
                                            style: TextStyle(
                                              color: Colors.grey.shade800,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
        ),
      ],
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.grey.shade700,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _kPrimary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }
}

// ─── Bottom Sheet: Pencarian Cepat Transaksi untuk Retur ─────────────────────

class _TransaksiPickerSheet extends StatefulWidget {
  final List<Transaksi> daftar;
  final int? terpilihId;

  const _TransaksiPickerSheet({
    required this.daftar,
    this.terpilihId,
  });

  @override
  State<_TransaksiPickerSheet> createState() => _TransaksiPickerSheetState();
}

class _TransaksiPickerSheetState extends State<_TransaksiPickerSheet> {
  static const _kPrimary = Color(0xFF1B3252);

  final _cariCtrl = TextEditingController();
  String _query = '';
  bool _hanyaHariIni = true;

  @override
  void dispose() {
    _cariCtrl.dispose();
    super.dispose();
  }

  bool _isHariIni(DateTime d) {
    final now = DateTime.now();
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.toLowerCase();
    final hasil = widget.daftar.where((t) {
      if (_hanyaHariIni && !_isHariIni(t.tanggal)) return false;
      if (q.isEmpty) return true;
      final cocokNomor =
          t.nomor.toLowerCase().contains(q) || '${t.id}'.contains(q);
      final cocokItem =
          t.items.any((i) => i.labelProduk.toLowerCase().contains(q));
      final cocokTanggal = tanggal(t.tanggal).toLowerCase().contains(q);
      final cocokMetode = t.metodeBayar.toLowerCase().contains(q);
      return cocokNomor || cocokItem || cocokTanggal || cocokMetode;
    }).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      expand: false,
      builder: (_, controller) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Cari Transaksi',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: _kPrimary,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _cariCtrl,
              autofocus: true,
              onChanged: (v) => setState(() => _query = v.trim()),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search, color: _kPrimary),
                hintText: 'Ketik TRX-10, nama produk, atau metode...',
                filled: true,
                fillColor: const Color(0xFFF4F6F9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                ChoiceChip(
                  label: const Text('Hari ini'),
                  selected: _hanyaHariIni,
                  onSelected: (_) => setState(() => _hanyaHariIni = true),
                  selectedColor: const Color(0xFFD8EAFD),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Semua'),
                  selected: !_hanyaHariIni,
                  onSelected: (_) => setState(() => _hanyaHariIni = false),
                  selectedColor: const Color(0xFFD8EAFD),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: hasil.isEmpty
                  ? Center(
                      child: Text(
                        _hanyaHariIni
                            ? 'Tidak ada transaksi hari ini yang cocok.\nCoba pilih "Semua".'
                            : 'Transaksi tidak ditemukan',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    )
                  : ListView.builder(
                      controller: controller,
                      itemCount: hasil.length,
                      itemBuilder: (_, i) {
                        final t = hasil[i];
                        final selected = t.id == widget.terpilihId;
                        final ringkasan = t.items.isEmpty
                            ? '-'
                            : t.items
                                .take(2)
                                .map((it) => '${it.labelProduk} x${it.qty}')
                                .join(', ') +
                                (t.items.length > 2
                                    ? ' (+${t.items.length - 2} lagi)'
                                    : '');
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          elevation: 0,
                          color: selected
                              ? const Color(0xFFEBF3FC)
                              : Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: selected
                                  ? _kPrimary
                                  : Colors.grey.shade200,
                            ),
                          ),
                          child: ListTile(
                            onTap: () => Navigator.pop(context, t),
                            title: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  t.nomor,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: _kPrimary,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  rupiah(t.total),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: _kPrimary,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                '${tanggal(t.tanggal)} • ${t.metodeBayar.toUpperCase()}\n$ringkasan',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade700,
                                  height: 1.3,
                                ),
                              ),
                            ),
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
