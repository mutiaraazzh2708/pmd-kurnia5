import 'package:flutter/material.dart';
import '../../models/transaksi.dart';
import '../../services/kasir_service.dart';
import '../../utils/format.dart';

class QrisStaticScreen extends StatefulWidget {
  final int total;
  final String tipePembeli; // 'eceran' atau 'grosir'
  final int jumlahItem;
  final List<Map<String, dynamic>> itemsPayload;

  const QrisStaticScreen({
    super.key,
    required this.total,
    required this.tipePembeli,
    required this.jumlahItem,
    required this.itemsPayload,
  });

  @override
  State<QrisStaticScreen> createState() => _QrisStaticScreenState();
}

class _QrisStaticScreenState extends State<QrisStaticScreen> {
  static const _kPrimary = Color(0xFF1B3252);
  static const _kBg = Color(0xFFF4F6F9);
  static const _kQrisAsset = 'assets/images/qris_toko.png';

  bool _menyimpan = false;

  void _snack(String pesan, {bool error = true}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor: error ? Colors.red : Colors.green,
      ),
    );
  }

  Future<void> _simpanPembayaran() async {
    if (_menyimpan) return;
    setState(() => _menyimpan = true);
    try {
      final Transaksi trx = await KasirService.simpanTransaksi(
        items: widget.itemsPayload,
        tipe: widget.tipePembeli,
        metode: 'qris',
        bayar: widget.total,
      );

      if (!mounted) return;
      Navigator.pop(context, trx);
    } catch (e) {
      if (mounted) {
        setState(() => _menyimpan = false);
        _snack(e.toString());
      }
    }
  }

  void _konfirmasiSudahBayar() {
    if (_menyimpan) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Sudah terima pembayaran?',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: _kPrimary,
            fontSize: 19,
          ),
        ),
        content: Text(
          'Pastikan mutasi/notifikasi QRIS sebesar ${rupiah(widget.total)} sudah benar-benar masuk. Setelah dikonfirmasi, transaksi disimpan dan stok toko berkurang.',
          style: TextStyle(color: Colors.grey.shade700, fontSize: 14, height: 1.4),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _kPrimary,
                    side: const BorderSide(color: _kPrimary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text(
                    'Belum',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _simpanPembayaran();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kPrimary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Ya, Simpan',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tipeLabel = widget.tipePembeli == 'eceran' ? 'Eceran' : 'Grosir';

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
                padding: const EdgeInsets.fromLTRB(12, 10, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: _menyimpan ? null : () => Navigator.pop(context),
                      padding: EdgeInsets.zero,
                      alignment: Alignment.centerLeft,
                    ),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PEMBAYARAN',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'QRIS Statis',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Status badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8E1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFFE082)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.schedule, color: Color(0xFFF57F17), size: 20),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Menunggu konfirmasi pembayaran kasir',
                          style: TextStyle(
                            color: Color(0xFF795548),
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Total card
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEBF3FC),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFD4E6FA)),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'TOTAL PEMBAYARAN',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        rupiah(widget.total),
                        style: const TextStyle(
                          color: _kPrimary,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$tipeLabel • ${widget.jumlahItem} item',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // QRIS Image Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'SCAN QRIS TOKO',
                        style: TextStyle(
                          color: _kPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          _kQrisAsset,
                          width: 240,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 240,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 28,
                              ),
                              decoration: BoxDecoration(
                                color: _kBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.grey.shade300,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.qr_code_2,
                                    size: 96,
                                    color: _kPrimary.withValues(alpha: 0.75),
                                  ),
                                  const SizedBox(height: 10),
                                  const Text(
                                    'Gambar QRIS toko belum dipasang',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: _kPrimary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Simpan gambar QRIS Anda di:\nmobile/assets/images/qris_toko.png',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 11,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Minta pembeli memasukkan nominal ${rupiah(widget.total)} dengan benar.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Petunjuk cek manual
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Langkah Konfirmasi',
                        style: TextStyle(
                          color: _kPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _stepItem('1', 'Pembeli scan QRIS toko dan transfer sesuai total.'),
                      const SizedBox(height: 6),
                      _stepItem('2', 'Cek notifikasi/mutasi masuk di aplikasi merchant.'),
                      const SizedBox(height: 6),
                      _stepItem('3', 'Tekan "Konfirmasi Sudah Dibayar" hanya jika dana sudah masuk.'),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Tombol Konfirmasi Sudah Dibayar
                SizedBox(
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _menyimpan ? null : _konfirmasiSudahBayar,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _kPrimary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    icon: _menyimpan
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_circle_outline, size: 20),
                    label: Text(
                      _menyimpan ? 'Menyimpan...' : 'Konfirmasi Sudah Dibayar',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // Tombol Batal / Kembali
                SizedBox(
                  height: 50,
                  child: OutlinedButton(
                    onPressed: _menyimpan ? null : () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _kPrimary,
                      side: const BorderSide(color: _kPrimary, width: 1.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Batal / Kembali',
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
          ),
        ],
      ),
    );
  }

  Widget _stepItem(String nomor, String teks) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 20,
          height: 20,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFE5EDF6),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            nomor,
            style: const TextStyle(
              color: _kPrimary,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            teks,
            style: TextStyle(
              color: Colors.grey.shade700,
              fontSize: 12,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
