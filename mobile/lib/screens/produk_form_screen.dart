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
      );
    } else {
      result = await ApiService.tambahProduk(
        nama: nama,
        satuanDasar: satuanDasar,
        hargaBeli: hargaBeli,
        hargaJual: hargaJual,
        hargaGrosir: hargaGrosir,
        stokAwal: stok,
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

                    // SATUAN PRODUK (Dropdown standar)
                    _buildLabel('SATUAN PRODUK'),
                    DropdownButtonFormField<String>(
                      value: _satuanTerpilih,
                      decoration: _inputDecoration(),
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
                    const SizedBox(height: 28),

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
}
