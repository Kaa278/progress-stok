// cabang_dashboard.dart

import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../widgets/bottom_nav.dart';
import '../services/local_storage.dart';
import 'login_screen.dart';
import 'stok_screen.dart';
import 'omset_screen.dart';
import 'riwayat_screen.dart';
import '../widgets/header_cabang.dart';

class CabangDashboard extends StatefulWidget {
  final UserModel user;
  const CabangDashboard({super.key, required this.user});

  @override
  State<CabangDashboard> createState() => _CabangDashboardState();
}

class _CabangDashboardState extends State<CabangDashboard> {
  int _currentIndex = 0;
  late List<Widget> _screens;
  
  // Kunci global menggunakan StokScreenState non-privat
  final GlobalKey<StokScreenState> _stokScreenKey = GlobalKey<StokScreenState>();

  @override
  void initState() {
    super.initState();
    // Inisialisasi screens dengan Key untuk StokScreen
    _screens = [
      StokScreen(
        key: _stokScreenKey, // Gunakan key di sini
        isAdmin: false, 
        cabangId: widget.user.cabangId,
      ),
      const RiwayatScreen(), // Riwayat Permintaan Stok
      OmsetScreen(
        isAdmin: false,
        cabangId: widget.user.cabangId,
        cabangNama: widget.user.name),
    ];
  }

  void _logout() async {
    await LocalStorage.logout();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  // Fungsi untuk menangani navigasi ke AddStokScreen dari FloatingActionButton
  // dan menangani hasil (di sini tidak ada FloatingActionButton, jadi kita hapus fungsi ini
  // atau kita buat agar StokScreen yang menangani navigasinya dan mengembalikan hasil ke sini)

  // **Perubahan di sini:** Mengubah StokScreen agar menangani navigasi, 
  // dan sekarang StokScreen akan mengembalikan nilai *setelah* pop dari AddStokScreen.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF44336), 
      body: Stack(
        children: [
          // ======== Header Merah ========
          Column(
            children: [
              HeaderCabang(
                cabangName: widget.user.name,
                onLogout: _logout,
              ),
            ],
          ),
          
          // ======== Container putih dengan border-radius ========
      // ======== Container putih dengan border-radius ========
          Positioned(
            top: 100, 
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              // CHILD HANYA INDEXEDSTACK MURNI
              child: IndexedStack(
                index: _currentIndex,
                children: _screens,
              // PENDIDIKAN: IndexedStack sudah benar, tapi kita butuh cara untuk
              // mengetahui hasil pop dari child screen.
              /*
              child: IndexedStack(
                index: _currentIndex,
                children: _screens,
              ),
              */
            ),
          ),
          )
        ],
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() {
          _currentIndex = i;
          // Refresh data stok jika kembali ke tab Stok
          if (i == 0) {
            _stokScreenKey.currentState?.refreshData();
          }
        }),
        items: const [
          BottomNavItem(icon: Icons.inventory, label: 'Stok'),
          BottomNavItem(icon: Icons.history, label: 'Riwayat'),
          BottomNavItem(icon: Icons.bar_chart, label: 'Omset'),
        ],
      ),
    );
  }
}