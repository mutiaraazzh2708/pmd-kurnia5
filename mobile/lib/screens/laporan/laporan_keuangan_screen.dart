import 'package:flutter/material.dart';

import '../../models/laporan.dart';
import '../../services/api_client.dart';
import '../../services/laporan_service.dart';
import '../../widgets/laporan_widgets.dart';

/// US-19: halaman laporan keuangan (khusus Pemilik).
class LaporanKeuanganScreen extends StatefulWidget {
  const LaporanKeuanganScreen({super.key});

  @override
  State<LaporanKeuanganScreen> createState() => _LaporanKeuanganScreenState();
}

class _LaporanKeuanganScreenState extends State<LaporanKeuanganScreen> {
  final _service = LaporanService();

  late DateTime _dari;
  late DateTime _sampai;
  LaporanKeuangan? _data;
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
      final data = await _service.keuangan(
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
            : 'Gagal memuat laporan keuangan. Periksa koneksi lalu coba lagi.';
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    return LaporanScaffold(
      judul: 'Laporan Keuangan',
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
            KartuPutih(
              children: [
                BarisLaporan(
                  pertama: true,
                  judul: 'Penjualan',
                  keterangan: 'Transaksi masuk',
                  nilai: formatRupiah(data.penjualan),
                ),
                BarisLaporan(
                  judul: 'Retur',
                  keterangan: 'Nilai barang kembali',
                  nilai: '– ${formatRupiah(data.retur)}',
                ),
                BarisLaporan(
                  judul: 'Pembelian barang',
                  keterangan: 'Barang masuk supplier',
                  nilai: '– ${formatRupiah(data.pembelianBarang)}',
                ),
              ],
            ),
            RingkasanCard(label: 'Selisih', nilai: formatRupiah(data.selisih), sorot: true),
            if (data.kosong) const KosongLaporan(),
          ],
      ],
    );
  }
}