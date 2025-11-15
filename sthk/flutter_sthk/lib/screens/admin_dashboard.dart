import 'package:flutter/material.dart';
import '../screens/stok_screen.dart'; // Asumsi lokasi file
import '../screens/omset_screen.dart'; // Asumsi lokasi file
import '../screens/login_screen.dart'; // Asumsi lokasi file
import '../widgets/bottom_nav.dart'; // Asumsi lokasi file
import '../widgets/header_admin.dart'; // Asumsi lokasi file
import '../services/local_storage.dart'; // Asumsi lokasi file

// Impor dari file baru yang akan dibuat
import 'cabang_screen.dart';

// ============================================================
// =============== ADMIN DASHBOARD SCREEN ===================
// ============================================================
class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    CabangScreen(),
    StokScreen(isAdmin: true),
    OmsetScreen(isAdmin: true),
  ];

  void _logout() async {
    await LocalStorage.logout();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Warna merah pekat yang sama dengan HeaderAdmin
      backgroundColor: const Color(0xFFF44336), 
      body: Stack(
        children: [
          // ======== Background merah (header) ========
          Column(
            children: [
              HeaderAdmin(
                onLogout: _logout,
                adminName: 'ADMIN',
                avatarAsset: 'assets/images/logo.png',
              ),
            ],
          ),

          // ======== Kontainer putih dengan overlap ========
          Positioned(
            top: 100, // atur tinggi ini agar pas menimpa bagian merah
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
              child: IndexedStack(
                index: _currentIndex,
                children: _screens,
              ),
            ),
          ),
        ],
      ),

      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavItem(icon: Icons.store, label: 'Cabang'),
          BottomNavItem(icon: Icons.inventory, label: 'Stok'),
          BottomNavItem(icon: Icons.bar_chart, label: 'Omset'),
        ],
      ),
    );
  }
}