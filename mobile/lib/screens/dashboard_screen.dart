import 'package:flutter/material.dart';
import '../main.dart';
import '../services/api_service.dart';
import 'barang_masuk_page.dart';
import 'laporan/laporan_menu_page.dart';
import 'mutasi_page.dart';
import 'pilih_peran_screen.dart';
import 'produk_list_screen.dart';
import 'riwayat_screen.dart';
import 'stok_page.dart';
import 'supplier_page.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isLoading = true;
  String _userName = 'Pengguna';
  String _userRole = 'pemilik';

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  Future<void> _muatData() async {
    final name = await ApiService.getUserName();
    final role = await ApiService.getUserRole();
    if (!mounted) return;
    setState(() {
      if (name != null) _userName = name;
      if (role != null) _userRole = role;
      _isLoading = false;
    });
  }

  void _logout() async {
    await ApiService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const PilihPeranScreen()),
      (route) => false,
    );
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

  String get _sapaanNama {
    if (_userName.toLowerCase().contains('pemilik')) return 'Pemilik';
    if (_userName.toLowerCase().contains('kasir')) return 'Kasir';
    if (_userName.toLowerCase().contains('karyawan')) return 'Karyawan Toko';
    return _userName;
  }

  List<Map<String, dynamic>> get _menuItems {
    switch (_userRole) {
      case 'kasir':
        return [
          {'icon': Icons.receipt_long_outlined, 'label': 'Transaksi', 'sub': 'Catat penjualan', 'active': true, 'route': 'transaksi'},
          {'icon': Icons.access_time_outlined, 'label': 'Riwayat', 'sub': 'Lihat transaksi', 'active': true, 'route': 'riwayat'},
          {'icon': Icons.assignment_return_outlined, 'label': 'Retur', 'sub': 'Catat pengembalian', 'active': true, 'route': 'retur'},
        ];
      case 'karyawan_toko':
        return [
          {'icon': Icons.inventory_2_outlined, 'label': 'Produk', 'sub': 'Lihat daftar produk', 'active': true, 'route': 'produk'},
          {'icon': Icons.local_shipping_outlined, 'label': 'Supplier', 'sub': 'Kelola data supplier', 'active': true, 'route': 'supplier'},
          {'icon': Icons.input_outlined, 'label': 'Barang Masuk', 'sub': 'Catat barang dari supplier', 'active': true, 'route': 'barang_masuk'},
          {'icon': Icons.layers_outlined, 'label': 'Stok', 'sub': 'Lihat stok gudang & toko', 'active': true, 'route': 'stok'},
          {'icon': Icons.swap_horiz_outlined, 'label': 'Mutasi', 'sub': 'Pindah stok gudang/toko', 'active': true, 'route': 'mutasi'},
        ];
      default: // pemilik
        return [
          {'icon': Icons.inventory_2_outlined, 'label': 'Produk', 'sub': 'Tambah, lihat, ubah, hapus', 'active': true, 'route': 'produk'},
          {'icon': Icons.access_time_outlined, 'label': 'Riwayat Transaksi', 'sub': 'Pantau penjualan', 'active': true, 'route': 'riwayat'},
          {'icon': Icons.local_shipping_outlined, 'label': 'Supplier', 'sub': 'Kelola data supplier', 'active': true, 'route': 'supplier'},
          {'icon': Icons.layers_outlined, 'label': 'Stok', 'sub': 'Lihat stok gudang & toko', 'active': true, 'route': 'stok'},
          {'icon': Icons.bar_chart_outlined, 'label': 'Laporan', 'sub': 'Penjualan, laba, stok, keuangan', 'active': true, 'route': 'laporan'},
        ];
    }
  }

  void _push(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  void _onMenuTap(Map<String, dynamic> menu) {
    if (menu['active'] != true) return;
    final route = menu['route'];
    if (route == 'produk') {
      _push(const ProdukListScreen());
    } else if (route == 'riwayat') {
      _push(const RiwayatScreen(showBottomNav: false));
    } else if (route == 'supplier') {
      _push(const SupplierPage());
    } else if (route == 'barang_masuk') {
      _push(const BarangMasukPage());
    } else if (route == 'stok') {
      _push(const StokPage());
    } else if (route == 'mutasi') {
      _push(const MutasiPage());
    } else if (route == 'laporan') {
      _push(const LaporanMenuPage());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: kPrimary))
          : Column(
              children: [
                // Header curved navy
                _buildHeader(),

                // Konten
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Info Card
                        _buildInfoCard(),
                        const SizedBox(height: 20),

                        // Grid Menu
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: 1.05,
                          children: _menuItems
                              .map((menu) => _buildMenuCard(menu))
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildHeader() {
    return Container(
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
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'BERANDA',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 11,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Halo, $_sapaanNama',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.white70, size: 22),
                tooltip: 'Logout',
                onPressed: _logout,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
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
          Text(
            _roleLabel,
            style: const TextStyle(
              color: kPrimary,
              fontSize: 11,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w700,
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
    );
  }

  Widget _buildMenuCard(Map<String, dynamic> menu) {
    final isActive = menu['active'] as bool;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _onMenuTap(menu),
        child: Container(
          decoration: BoxDecoration(
            color: isActive ? kPrimary : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: isActive
                ? null
                : Border.all(color: Colors.grey.shade300, width: 1.5),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: kPrimary.withOpacity(0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isActive
                      ? Colors.white.withOpacity(0.18)
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  menu['icon'] as IconData,
                  color: isActive ? Colors.white : Colors.grey.shade500,
                  size: 22,
                ),
              ),
              const Spacer(),
              Text(
                menu['label'],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isActive ? Colors.white : Colors.black87,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                menu['sub'],
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isActive ? Colors.white70 : Colors.grey.shade500,
                  fontSize: 11,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
