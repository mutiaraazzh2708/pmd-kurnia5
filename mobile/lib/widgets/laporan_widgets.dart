import 'package:flutter/material.dart';

// Warna mengikuti desain Figma Sprint 4.
// Kalau tim sudah punya app_theme.dart, ganti konstanta ini dengan warna dari sana.
const Color kNavy = Color(0xFF2F4560);
const Color kBg = Color(0xFFF1F4F8);
const Color kBorder = Color(0xFFD5DCE5);
const Color kMuted = Color(0xFF5A6878);
const Color kError = Color(0xFFB3261E);

/// Contoh: 4250000 -> "Rp 4.250.000", -120000 -> "-Rp 120.000".
/// Kalau utils/format.dart sudah punya fungsi rupiah, pakai itu dan hapus fungsi ini.
String formatRupiah(double nilai) {
  final negatif = nilai < 0;
  final s = nilai.abs().round().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return '${negatif ? '-' : ''}Rp $buf';
}

const _bulan = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

/// Tampilan di layar: "01 Nov 2026".
String formatTanggal(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')} ${_bulan[d.month - 1]} ${d.year}';

/// Format untuk API: "2026-11-01".
String formatTanggalApi(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Kerangka layar laporan: header biru tua + isi yang bisa di-scroll.
class LaporanScaffold extends StatelessWidget {
  final String judul;
  final List<Widget> children;

  const LaporanScaffold({super.key, required this.judul, required this.children});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.of(context).padding.top + 12,
              20,
              22,
            ),
            decoration: const BoxDecoration(
              color: kNavy,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  padding: EdgeInsets.zero,
                  alignment: Alignment.centerLeft,
                  constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                  tooltip: 'Kembali',
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.maybePop(context),
                ),
                const Text(
                  'PEMILIK',
                  style: TextStyle(
                    color: Color(0xFFDCE4EE),
                    fontSize: 10,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  judul,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: children,
            ),
          ),
        ],
      ),
    );
  }
}

/// Dua kolom tanggal (Dari, Sampai) dan tombol Tampilkan.
class RentangTanggal extends StatelessWidget {
  final DateTime dari;
  final DateTime sampai;
  final String? errorText;
  final bool loading;
  final VoidCallback onPilihDari;
  final VoidCallback onPilihSampai;
  final VoidCallback onTampilkan;

  const RentangTanggal({
    super.key,
    required this.dari,
    required this.sampai,
    required this.onPilihDari,
    required this.onPilihSampai,
    required this.onTampilkan,
    this.errorText,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final adaError = errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _KolomTanggal(label: 'DARI', nilai: dari, onTap: onPilihDari)),
            const SizedBox(width: 10),
            Expanded(
              child: _KolomTanggal(
                label: 'SAMPAI',
                nilai: sampai,
                onTap: onPilihSampai,
                error: adaError,
              ),
            ),
          ],
        ),
        if (adaError)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(errorText!, style: const TextStyle(color: kError, fontSize: 11)),
          ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: (adaError || loading) ? null : onTampilkan,
            style: ElevatedButton.styleFrom(
              backgroundColor: kNavy,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Tampilkan', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ),
      ],
    );
  }
}

class _KolomTanggal extends StatelessWidget {
  final String label;
  final DateTime nilai;
  final VoidCallback onTap;
  final bool error;

  const _KolomTanggal({
    required this.label,
    required this.nilai,
    required this.onTap,
    this.error = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: kMuted,
            fontSize: 11,
            letterSpacing: 0.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(
              color: error ? const Color(0xFFFDECEA) : Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: error ? kError : const Color(0xFF8A97A8)),
            ),
            child: Text(formatTanggal(nilai), style: const TextStyle(fontSize: 13, color: kNavy)),
          ),
        ),
      ],
    );
  }
}

/// Kartu angka ringkasan. [sorot] = true untuk kartu biru tua (laba kotor, selisih).
class RingkasanCard extends StatelessWidget {
  final String label;
  final String nilai;
  final bool sorot;

  const RingkasanCard({
    super.key,
    required this.label,
    required this.nilai,
    this.sorot = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: sorot ? kNavy : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: sorot ? kNavy : kBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              color: sorot ? const Color(0xFFDCE4EE) : kMuted,
              fontSize: 11,
              letterSpacing: 0.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            nilai,
            style: TextStyle(
              color: sorot ? Colors.white : kNavy,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Satu baris rincian: judul + keterangan di kiri, nilai di kanan.
class BarisLaporan extends StatelessWidget {
  final String judul;
  final String keterangan;
  final String nilai;
  final bool pertama;

  const BarisLaporan({
    super.key,
    required this.judul,
    required this.keterangan,
    required this.nilai,
    this.pertama = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: pertama ? null : const Border(top: BorderSide(color: Color(0xFFE3E8EE))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(judul, style: const TextStyle(color: kNavy, fontSize: 13, fontWeight: FontWeight.w600)),
                Text(keterangan, style: const TextStyle(color: kMuted, fontSize: 11)),
              ],
            ),
          ),
          Text(nilai, style: const TextStyle(color: kNavy, fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

/// Pembungkus kartu putih untuk sekumpulan [BarisLaporan].
class KartuPutih extends StatelessWidget {
  final List<Widget> children;

  const KartuPutih({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kBorder),
      ),
      child: Column(children: children),
    );
  }
}

/// Tampilan kosong: tidak ada transaksi pada rentang tanggal.
class KosongLaporan extends StatelessWidget {
  const KosongLaporan({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 26),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kBorder),
      ),
      child: const Column(
        children: [
          Text('Belum ada transaksi', style: TextStyle(color: kNavy, fontWeight: FontWeight.w600)),
          SizedBox(height: 4),
          Text(
            'Tidak ada transaksi pada rentang tanggal ini. Coba pilih rentang lain.',
            textAlign: TextAlign.center,
            style: TextStyle(color: kMuted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

/// Banner error + tombol Coba lagi (tidak ada koneksi, server error).
class ErrorLaporan extends StatelessWidget {
  final String pesan;
  final VoidCallback onCobaLagi;

  const ErrorLaporan({super.key, required this.pesan, required this.onCobaLagi});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFDECEA),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: kError),
          ),
          child: Text(pesan, style: const TextStyle(color: Color(0xFF9A1B14), fontSize: 13)),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton(
            onPressed: onCobaLagi,
            style: OutlinedButton.styleFrom(
              foregroundColor: kNavy,
              side: const BorderSide(color: kNavy),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Coba lagi', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ),
      ],
    );
  }
}

/// Ubah nilai JSON (angka atau string desimal dari Laravel) menjadi double.
/// Kalau utils/parse.dart sudah punya fungsi serupa, pakai itu.
double parseDouble(dynamic v) {
  if (v is num) return v.toDouble();
  return double.tryParse('$v') ?? 0;
}