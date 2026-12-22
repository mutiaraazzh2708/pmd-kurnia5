import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/kasir_bottom_nav.dart';
import '../pilih_peran_screen.dart';
import '../retur_screen.dart';
import '../riwayat_screen.dart';
import 'kasir_screen.dart';

class KasirHomeScreen extends StatelessWidget {
  const KasirHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const kPrimary = Color(0xFF1B3252);
    const kBg = Color(0xFFF4F6F9);

    return Scaffold(
      backgroundColor: kBg,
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
                padding: const EdgeInsets.fromLTRB(24, 16, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'BERANDA',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.logout, color: Colors.white70, size: 22),
                          tooltip: 'Logout',
                          onPressed: () async {
                            await ApiService.logout();
                            if (!context.mounted) return;
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(builder: (_) => const PilihPeranScreen()),
                              (route) => false,
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Halo, Kasir',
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

          // Konten menu
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Info Card Toko
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEBF3FC),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFD4E6FA)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'KASIR',
                          style: TextStyle(
                            color: kPrimary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Toko Grosir PMD Kurnia 5',
                          style: TextStyle(
                            color: kPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Sistem Penjualan dan Stok',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Kartu Transaksi Utama (Full-width Navy)
                  _buildNavyCard(
                    context: context,
                    icon: Icons.receipt_long_outlined,
                    title: 'Transaksi',
                    subtitle: 'Catat penjualan & cetak struk',
                    height: 132,
                    isLarge: true,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const KasirScreen()),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Riwayat & Retur sejajar 2 kolom (sama-sama Navy)
                  Row(
                    children: [
                      Expanded(
                        child: _buildNavyCard(
                          context: context,
                          icon: Icons.access_time_outlined,
                          title: 'Riwayat',
                          subtitle: 'Lihat transaksi',
                          height: 142,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const RiwayatScreen()),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _buildNavyCard(
                          context: context,
                          icon: Icons.assignment_return_outlined,
                          title: 'Retur',
                          subtitle: 'Catat pengembalian',
                          height: 142,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const ReturScreen()),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Floating Bottom Nav
          const KasirBottomNav(currentIndex: 0),
        ],
      ),
    );
  }

  Widget _buildNavyCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required double height,
    required VoidCallback onTap,
    bool isLarge = false,
  }) {
    const kPrimary = Color(0xFF1B3252);
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          height: height,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: kPrimary,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: kPrimary.withOpacity(0.25),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: Colors.white, size: 22),
                  ),
                  if (isLarge)
                    Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.white.withOpacity(0.7),
                      size: 16,
                    ),
                ],
              ),
              const Spacer(),
              Text(
                title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isLarge ? 18 : 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.75),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
