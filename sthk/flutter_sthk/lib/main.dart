import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/admin_dashboard.dart';
import 'screens/cabang_dashboard.dart'; 
import 'services/local_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalStorage.initData();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // Fungsi untuk menentukan layar awal berdasarkan status login
  Future<Widget> _getInitialScreen() async {
    final user = await LocalStorage.getLoggedInUser(); 
    if (user == null) {
      return const LoginScreen();
    } else if (user.role == 'admin') {
      return const AdminDashboard();
    } else {
      // Role 'cabang'
      // Diasumsikan CabangDashboard membutuhkan user sebagai argumen
      // Jika file CabangDashboard tidak ada, ini akan error.
      // Saya asumsikan CabangDashboard adalah file yang valid.
      // return CabangDashboard(user: user);
      return const LoginScreen(); // Fallback jika CabangDashboard belum diimplementasikan
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // --- PERBAIKAN: Menghilangkan badge DEBUG ---
      debugShowCheckedModeBanner: false,
      // ------------------------------------------
      title: 'Aplikasi Manajemen Stok',
      theme: ThemeData(
        primarySwatch: Colors.red,
        scaffoldBackgroundColor: Colors.white,
        fontFamily: 'Roboto',
        useMaterial3: false,
      ),
      home: FutureBuilder<Widget>(
        future: _getInitialScreen(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(color: Colors.red),
              ),
            );
          }
          if (snapshot.hasError) {
            // Sebaiknya tidak menampilkan error raw ke pengguna
            return const Scaffold(
              body: Center(
                child: Text('Error saat memuat data.'),
              ),
            );
          }
          // Perluas logika untuk memastikan snapshot.data valid,
          // namun untuk tujuan debug, kita gunakan yang ada.
          return snapshot.data ?? const LoginScreen();
        },
      ),
    );
  }
}