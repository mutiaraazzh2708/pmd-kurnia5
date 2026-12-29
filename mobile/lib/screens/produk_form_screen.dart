import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../main.dart';
import '../services/api_service.dart';

class ProdukFormScreen extends StatefulWidget {
  final Map<String, dynamic>? produk;
  const ProdukFormScreen({super.key, this.produk});

  @override
  State<ProdukFormScreen> createState() => _ProdukFormScreenState();
}

class _ProdukFormScreenState extends State<ProdukFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _namaController;
  late TextEditingController _hargaBeliController;
  late TextEditingController _hargaJualController;
  late TextEditingController _hargaGrosirController;
  late TextEditingController _stokController;

  static const List<String> _daftarSatuan = [
    'Pcs',
    'Dus',
    'Renceng',
    'Kg',
    'Pack',
  ];

  late String _satuanTerpilih;
  final List<Map<String, dynamic>> _konversi = [];
  bool _isLoading = false;
  String _userRole = 'pemilik';

  bool get isEdit => widget.produk != null;

  @override
  void initState() {
    super.initState();
    final p = widget.produk;
    _namaController = TextEditingController(text: p?['nama'] ?? '');

    final satuanAwal = (p?['satuan_dasar'] ??
            (p?['satuan'] != null ? p!['satuan']['nama'] : null))
        ?.toString()
        .trim();
    _satuanTerpilih =
        (satuanAwal != null && satuanAwal.isNotEmpty) ? satuanAwal : 'Pcs';

    _hargaBeliController = TextEditingController(
        text: p?['harga_beli'] != null ? _angkaBulat(p!['harga_beli']) : '');
    _hargaJualController = TextEditingController(
        text: p?['harga_jual'] != null ? _angkaBulat(p!['harga_jual']) : '');
    _hargaGrosirController = TextEditingController(
        text: p?['harga_grosir'] != null ? _angkaBulat(p!['harga_grosir']) : '');
    _stokController = TextEditingController(
        text: p?['stok'] != null ? p!['stok'].toString() : '0');

    final konvRaw = p?['satuan_konversi'];
    if (konvRaw is List) {
      for (final item in konvRaw) {
        if (item is Map) {
          _konversi.add({
            'nama_satuan': item['nama_satuan']?.toString() ?? 'Dus',
            'isi': int.tryParse('${item['isi']}') ?? 1,
            'harga_jual': double.tryParse('${item['harga_jual']}') ?? 0,
            'harga_grosir': item['harga_grosir'] != null
                ? double.tryParse('${item['harga_grosir']}')
                : null,
          });
        }
      }
    }
    _loadRole();
  }

  Future<void> _loadRole() async {
    final role = await ApiService.getUserRole();
    if (mounted && role != null) setState(() => _userRole = role);
  }

  String _angkaBulat(dynamic val) {
    final d = double.tryParse(val.toString()) ?? 0;
    return d.toStringAsFixed(0);
  }

  String get _roleLabel {
    switch (_userRole) {
      case 'kasir':
        return 'KASIR';
      case 'karyawan_toko':
        return 'KARYAWAN TOKO';
      default:
        return 'PEMILIK';
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _hargaBeliController.dispose();
    _hargaJualController.dispose();
    _hargaGrosirController.dispose();
    _stokController.dispose();
    super.dispose();
  }

  void _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final nama = _namaController.text.trim();
    final satuanDasar = _satuanTerpilih;
    final hargaBeli = double.tryParse(_hargaBeliController.text.trim()) ?? 0;
    final hargaJual = double.tryParse(_hargaJualController.text.trim()) ?? 0;
    final grosirText = _hargaGrosirController.text.trim();
    final hargaGrosir =
        grosirText.isEmpty ? null : double.tryParse(grosirText);
    final stok = int.tryParse(_stokController.text.trim()) ?? 0;

    Map<String, dynamic> result;
    if (isEdit) {
      result = await ApiService.updateProduk(
        id: widget.produk!['id'],
        nama: nama,
        satuanDasar: satuanDasar,
        hargaBeli: hargaBeli,
        hargaJual: hargaJual,
        hargaGrosir: hargaGrosir,
        stok: stok,
        satuanKonversi: _konversi,
      );
    } else {
      result = await ApiService.tambahProduk(
        nama: nama,
        satuanDasar: satuanDasar,
        hargaBeli: hargaBeli,
        hargaJual: hargaJual,
        hargaGrosir: hargaGrosir,
        stokAwal: stok,
        satuanKonversi: _konversi,
      );
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['success']) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(result['message'] ?? 'Gagal menyimpan produk.'),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  void _hapusProduk() {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.delete_outline,
                    color: Colors.red, size: 28),
              ),
              const SizedBox(height: 16),
              const Text('Hapus produk?',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(
                '${widget.produk!['nama']} akan dihapus dan tidak tampil lagi di daftar produk.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                        side: BorderSide(color: Colors.grey.shade400),
                      ),
                      child: const Text('Batal',
                          style: TextStyle(color: Colors.black87)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(ctx);
                        final ok = await ApiService.deleteProduk(
                            widget.produk!['id']);
                        if (!mounted) return;
                        if (ok) {
                          Navigator.pop(context, true);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Gagal menghapus produk.'),
                              backgroundColor: Colors.red,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('Hapus',
                          style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pilihanSatuan = <String>{..._daftarSatuan, _satuanTerpilih}.toList();

    return Scaffold(
      backgroundColor: kBackground,
      body: Column(
        children: [
          // Header curved navy
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: kPrimary,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 20, 20),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 4),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _roleLabel,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 11,
                            letterSpacing: 1.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isEdit ? 'Edit Produk' : 'Tambah Produk',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Form
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(context).padding.bottom + 24,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // NAMA PRODUK
                    _buildLabel('NAMA PRODUK'),
                    TextFormField(
                      controller: _namaController,
                      decoration: _inputDecoration(
                          hint: isEdit ? '' : 'Contoh: Minyak Goreng 2 L'),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Nama produk wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 16),

                    // SATUAN PRODUK (Satuan Terkecil / Dasar)
                    _buildLabel('SATUAN TERKECIL (DASAR)'),
                    DropdownButtonFormField<String>(
                      value: _satuanTerpilih,
                      decoration: _inputDecoration(
                        helperText:
                            'Pilih satuan terkecil (misal: Pcs atau Kg). Kemasan lebih besar (Renceng/Pack/Dus) ditambah di bawah.',
                      ),
                      items: pilihanSatuan
                          .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _satuanTerpilih = v);
                      },
                    ),
                    const SizedBox(height: 16),

                    // HARGA BELI (MODAL)
                    _buildLabel('HARGA BELI (MODAL)'),
                    TextFormField(
                      controller: _hargaBeliController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: _inputDecoration(
                        hint: 'Contoh: 12000',
                        prefixText: 'Rp ',
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Harga beli wajib diisi';
                        }
                        if (double.tryParse(v.trim()) == null) {
                          return 'Harga beli harus berupa angka';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // HARGA JUAL ECERAN
                    _buildLabel('HARGA JUAL ECERAN'),
                    TextFormField(
                      controller: _hargaJualController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: _inputDecoration(
                        hint: 'Contoh: 15000',
                        prefixText: 'Rp ',
                        helperText: 'Harga untuk pembeli biasa (eceran)',
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Harga jual wajib diisi';
                        }
                        if (double.tryParse(v.trim()) == null) {
                          return 'Harga jual harus berupa angka';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // HARGA GROSIR (DIJUAL LAGI)
                    _buildLabel('HARGA GROSIR (DIJUAL LAGI) — OPSIONAL'),
                    TextFormField(
                      controller: _hargaGrosirController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: _inputDecoration(
                        hint: 'Contoh: 13500',
                        prefixText: 'Rp ',
                        helperText:
                            'Harga untuk pembeli yang dijual lagi (kosongkan jika otomatis 90%)',
                      ),
                      validator: (v) {
                        if (v != null &&
                            v.trim().isNotEmpty &&
                            double.tryParse(v.trim()) == null) {
                          return 'Harga grosir harus berupa angka';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // STOK AWAL TOKO
                    _buildLabel(isEdit ? 'STOK TOKO' : 'STOK AWAL TOKO'),
                    TextFormField(
                      controller: _stokController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: _inputDecoration(
                        hint: '0',
                        helperText: isEdit
                            ? 'Jumlah stok saat ini di etalase toko'
                            : 'Boleh 0 jika stok masuk dicatat lewat Gudang (Barang Masuk)',
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Stok wajib diisi';
                        }
                        if (int.tryParse(v.trim()) == null) {
                          return 'Stok harus berupa angka bulat';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // SATUAN TAMBAHAN & KONVERSI
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: _buildLabel('SATUAN TAMBAHAN (OPSIONAL)'),
                        ),
                        const SizedBox(width: 8),
                        TextButton.icon(
                          onPressed: _tambahKonversiDialog,
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Tambah Satuan'),
                          style: TextButton.styleFrom(
                            foregroundColor: kPrimary,
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            visualDensity: VisualDensity.compact,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Satuan dasar saat ini: $_satuanTerpilih. Contoh bertingkat: tambah Renceng (isi 12 $_satuanTerpilih), lalu tambah Dus (isi 12 Renceng).',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
                    ),
                    const SizedBox(height: 8),
                    if (_konversi.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Text(
                          'Belum ada satuan tambahan (hanya dijual per $_satuanTerpilih).',
                          style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                        ),
                      )
                    else
                      ..._konversi.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final k = entry.value;
                        final grosir = k['harga_grosir'];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _formatKonversiLabel(k),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: kPrimary,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Eceran Rp ${(k['harga_jual'] as num).toStringAsFixed(0)}'
                                      '${grosir != null ? ' • Grosir Rp ${(grosir as num).toStringAsFixed(0)}' : ''}',
                                      style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                                onPressed: () => setState(() => _konversi.removeAt(idx)),
                              ),
                            ],
                          ),
                        );
                      }),
                    const SizedBox(height: 24),

                    // Tombol Simpan
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _simpan,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : Text(
                                isEdit ? 'Simpan Perubahan' : 'Simpan',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600),
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Tombol Hapus Produk (mode Edit) atau Batal (mode Tambah)
                    if (isEdit)
                      OutlinedButton.icon(
                        onPressed: _hapusProduk,
                        icon: const Icon(Icons.delete_outline,
                            color: Colors.red, size: 18),
                        label: const Text('Hapus Produk',
                            style: TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.w600)),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          side: const BorderSide(color: Colors.red),
                        ),
                      )
                    else
                      OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          side: BorderSide(color: Colors.grey.shade400),
                        ),
                        child: const Text('Batal',
                            style: TextStyle(
                                color: Colors.black87,
                                fontWeight: FontWeight.w500,
                                fontSize: 16)),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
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

  InputDecoration _inputDecoration({
    String hint = '',
    String? prefixText,
    String? helperText,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
      prefixText: prefixText,
      helperText: helperText,
      helperMaxLines: 2,
      helperStyle: TextStyle(color: Colors.grey.shade600, fontSize: 11),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: kPrimary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }

  String _formatKonversiLabel(Map<String, dynamic> k) {
    final nama = k['nama_satuan']?.toString() ?? '';
    final isi = (k['isi'] as num?)?.toInt() ?? 1;

    Map<String, dynamic>? sub;
    int subIsi = 0;
    for (final other in _konversi) {
      final oIsi = (other['isi'] as num?)?.toInt() ?? 1;
      if (oIsi > 1 && oIsi < isi && isi % oIsi == 0 && oIsi > subIsi) {
        sub = other;
        subIsi = oIsi;
      }
    }

    if (sub != null) {
      final jumlahSub = isi ~/ subIsi;
      return '1 $nama = $jumlahSub ${sub['nama_satuan']} ($isi $_satuanTerpilih)';
    }
    return '1 $nama = $isi $_satuanTerpilih';
  }

  Future<void> _tambahKonversiDialog() async {
    final formKey = GlobalKey<FormState>();
    final pilihanNama = _daftarSatuan.where((s) => s != _satuanTerpilih).toList();
    final opsiNama = pilihanNama.isNotEmpty ? pilihanNama : _daftarSatuan;
    String namaSatuan = opsiNama.first;

    // Opsi "isi per": satuan dasar + satuan tambahan yang sudah ditambahkan
    final opsiBasis = <Map<String, dynamic>>[
      {'label': '$_satuanTerpilih (satuan dasar)', 'nama': _satuanTerpilih, 'isi': 1},
      ..._konversi
          .where((k) => ((k['isi'] as num?)?.toInt() ?? 1) >= 1)
          .map((k) {
            final n = k['nama_satuan']?.toString() ?? '';
            final f = (k['isi'] as num?)?.toInt() ?? 1;
            return {
              'label': '$n (isi $f $_satuanTerpilih)',
              'nama': n,
              'isi': f,
            };
          }),
    ];
    int basisIndex = 0;

    final isiCtrl = TextEditingController();
    final jualCtrl = TextEditingController();
    final grosirCtrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final basis = opsiBasis[basisIndex];
          final faktor = basis['isi'] as int;
          final namaBasis = basis['nama'] as String;
          final qty = int.tryParse(isiCtrl.text.trim()) ?? 0;
          final totalDasar = qty * faktor;

          return AlertDialog(
            title: const Text('Tambah Satuan Konversi'),
            content: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: namaSatuan,
                      decoration: const InputDecoration(labelText: 'Nama Satuan'),
                      items: opsiNama
                          .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) {
                          setDialogState(() => namaSatuan = v);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    if (opsiBasis.length > 1) ...[
                      DropdownButtonFormField<int>(
                        initialValue: basisIndex,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Hitung Isi Berdasarkan'),
                        items: opsiBasis.asMap().entries.map((entry) {
                          return DropdownMenuItem<int>(
                            value: entry.key,
                            child: Text(
                              entry.value['label'] as String,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (v) {
                          if (v != null) {
                            setDialogState(() => basisIndex = v);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      controller: isiCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        labelText: 'Isi (jumlah $namaBasis)',
                        hintText: faktor > 1 ? 'Contoh: 12' : 'Contoh: 12',
                        helperText: (faktor > 1 && qty > 0)
                            ? 'Total: 1 $namaSatuan = $qty $namaBasis ($totalDasar $_satuanTerpilih)'
                            : null,
                      ),
                      onChanged: (_) => setDialogState(() {}),
                      validator: (v) {
                        final n = int.tryParse(v ?? '');
                        if (n == null || n < 1) return 'Isi minimal 1';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: jualCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Harga Jual Eceran',
                        prefixText: 'Rp ',
                      ),
                      validator: (v) {
                        final n = double.tryParse(v ?? '');
                        if (n == null || n < 0) return 'Harga wajib diisi';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: grosirCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Harga Grosir (Opsional)',
                        prefixText: 'Rp ',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    Navigator.pop(ctx, true);
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: kPrimary),
                child: const Text('Tambah', style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );

    if (ok == true && mounted) {
      final faktor = opsiBasis[basisIndex]['isi'] as int;
      final isiDasar = int.parse(isiCtrl.text.trim()) * faktor;
      setState(() {
        _konversi.add({
          'nama_satuan': namaSatuan,
          'isi': isiDasar,
          'harga_jual': double.parse(jualCtrl.text.trim()),
          'harga_grosir': grosirCtrl.text.trim().isEmpty
              ? null
              : double.parse(grosirCtrl.text.trim()),
        });
      });
    }
  }
}
