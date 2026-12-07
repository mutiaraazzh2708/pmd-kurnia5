import 'package:flutter/material.dart';
import '../../main.dart';
import '../../widgets/form_helpers.dart';

/// Tampilan error standar untuk halaman laporan dengan tombol muat ulang.
class LaporanErrorView extends StatelessWidget {
  final String pesan;
  final VoidCallback onRetry;

  const LaporanErrorView({
    super.key,
    required this.pesan,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 42, color: Colors.red),
            const SizedBox(height: 12),
            Text(pesan, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kartu ringkasan kecil untuk menampilkan metrik laporan.
class LaporanKartuKecil extends StatelessWidget {
  final String judul;
  final String nilai;
  final Color warna;
  final String? subjudul;

  const LaporanKartuKecil({
    super.key,
    required this.judul,
    required this.nilai,
    required this.warna,
    this.subjudul,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            judul,
            style: TextStyle(
              color: warna,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            nilai,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          if (subjudul != null) ...[
            const SizedBox(height: 2),
            Text(
              subjudul!,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          ],
        ],
      ),
    );
  }
}

/// Pemilih periode untuk endpoint yang mendukung `periode` & `tanggal_mulai`/`tanggal_selesai`.
class LaporanPeriodeSelector extends StatelessWidget {
  final String selected;
  final DateTimeRange? customRange;
  final ValueChanged<String> onSelectPeriode;
  final ValueChanged<DateTimeRange> onSelectCustomRange;

  const LaporanPeriodeSelector({
    super.key,
    required this.selected,
    required this.customRange,
    required this.onSelectPeriode,
    required this.onSelectCustomRange,
  });

  static const List<(String, String)> _opsi = [
    ('hari_ini', 'Hari Ini'),
    ('minggu_ini', 'Minggu Ini'),
    ('bulan_ini', 'Bulan Ini'),
    ('semua', 'Semua'),
  ];

  Future<void> _pilihRentang(BuildContext context) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = customRange ??
        DateTimeRange(
          start: DateTime(today.year, today.month, 1),
          end: today,
        );
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: today,
      initialDateRange: initial,
      helpText: 'Pilih Rentang Tanggal',
      saveText: 'Terapkan',
    );
    if (picked != null) {
      onSelectCustomRange(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCustom = selected == 'kustom';
    final customLabel = isCustom && customRange != null
        ? '${fmtTanggal(tanggalIso(customRange!.start))} - ${fmtTanggal(tanggalIso(customRange!.end))}'
        : 'Pilih Tanggal';

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          for (final (key, label) in _opsi) ...[
            ChoiceChip(
              label: Text(label),
              selected: selected == key,
              onSelected: (_) {
                if (selected != key) onSelectPeriode(key);
              },
            ),
            const SizedBox(width: 8),
          ],
          ChoiceChip(
            avatar: const Icon(Icons.date_range, size: 16),
            label: Text(customLabel),
            selected: isCustom,
            onSelected: (_) => _pilihRentang(context),
          ),
        ],
      ),
    );
  }
}

/// Banner kecil menampilkan rentang tanggal aktif dari respons API.
class LaporanRentangInfo extends StatelessWidget {
  final String? mulai;
  final String? selesai;

  const LaporanRentangInfo({
    super.key,
    required this.mulai,
    required this.selesai,
  });

  @override
  Widget build(BuildContext context) {
    final text = (mulai != null && selesai != null && mulai!.isNotEmpty)
        ? 'Periode: ${fmtTanggal(mulai!)} – ${fmtTanggal(selesai!)}'
        : 'Periode: Semua waktu';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
      ),
    );
  }
}

/// Memformat nilai kolom `periode` pada Laporan Penjualan:
/// - harian: `2026-12-07` -> `07/12/2026`
/// - mingguan (`YEARWEEK(..., 1)`): `202650` -> `Minggu 50, 2026`
/// - bulanan: `2026-12` -> `Desember 2026`
String formatPeriodePenjualan(String raw, String tipe) {
  if (tipe == 'harian') {
    return fmtTanggal(raw);
  }
  if (tipe == 'mingguan') {
    if (raw.length == 6 && int.tryParse(raw) != null) {
      final tahun = raw.substring(0, 4);
      final minggu = int.tryParse(raw.substring(4)) ?? 0;
      return 'Minggu $minggu, $tahun';
    }
    return 'Minggu $raw';
  }
  if (tipe == 'bulanan' && raw.length == 7 && raw[4] == '-') {
    const namaBulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    final tahun = raw.substring(0, 4);
    final bulan = int.tryParse(raw.substring(5, 7));
    if (bulan != null && bulan >= 1 && bulan <= 12) {
      return '${namaBulan[bulan - 1]} $tahun';
    }
  }
  return raw;
}

/// Memformat timestamp `2026-12-07 14:30:00` atau ISO menjadi `07/12/2026 14:30`.
String formatTanggalWaktu(String raw) {
  if (raw.length >= 16) {
    final tgl = fmtTanggal(raw.substring(0, 10));
    final jam = raw.substring(11, 16);
    return '$tgl $jam';
  }
  return fmtTanggal(raw);
}
