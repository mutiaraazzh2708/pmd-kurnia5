import 'package:flutter/material.dart';

import '../../models/laporan.dart';
import '../../services/api_client.dart';
import '../../services/laporan_service.dart';
import '../../widgets/laporan_widgets.dart';

/// US-17: tampilan laba kotor (khusus Pemilik).
class LabaKotorScreen extends StatefulWidget {
  const LabaKotorScreen({super.key});

  @override
  State<LabaKotorScreen> createState() => _LabaKotorScreenState();
}

class _LabaKotorScreenState extends State<LabaKotorScreen> {
  final _service = LaporanService();

  late DateTime _dari;
  late DateTime _sampai;
  LabaKotor? _data;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _dari = DateTime(now.year, now.month, 1);
    _sampai = DateTime(now.year, now.month, now.day);
    _tampilkan();
  }

  String? get _errorTanggal => _sampai.isBefore(_dari)
      ? 'Tanggal sampai tidak boleh lebih awal dari tanggal dari'
      : null;

  Future<void> _pilihTanggal({required bool dari}) async {
    final awal = dari ? _dari : _sampai;
    final hasil = await showDatePicker(
      context: context,
      initialDate: awal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (hasil == null) return;
    setState(() => dari ? _dari = hasil : _sampai = hasil);
  }

  Future<void> _tampilkan() async {
    if (_errorTanggal != null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _service.labaKotor(
        formatTanggalApi(_dari),
        formatTanggalApi(_sampai),
      );
      if (!mounted) return;
      setState(() => _data = data);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _data = null;
        _error = e is ApiException
            ? e.message
            : 'Gagal memuat laba kotor. Periksa koneksi lalu coba lagi.';
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    return LaporanScaffold(
      judul: 'Laba Kotor',
      children: [
        RentangTanggal(
          dari: _dari,
          sampai: _sampai,
          errorText: _errorTanggal,
          loading: _loading,
          onPilihDari: () => _pilihTanggal(dari: true),
          onPilihSampai: () => _pilihTanggal(dari: false),
          onTampilkan: _tampilkan,
        ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.only(top: 32),
            child: Center(child: CircularProgressIndicator(color: kNavy)),
          )
        else if (_error != null)
          ErrorLaporan(pesan: _error!, onCobaLagi: _tampilkan)
        else if (data != null) ...[
            RingkasanCard(label: 'Penjualan', nilai: formatRupiah(data.penjualan)),
            RingkasanCard(label: 'Modal', nilai: formatRupiah(data.modal)),
            RingkasanCard(label: 'Laba kotor', nilai: formatRupiah(data.labaKotor), sorot: true),
            if (data.kosong) const KosongLaporan(),
          ],
      ],
    );
  }
}