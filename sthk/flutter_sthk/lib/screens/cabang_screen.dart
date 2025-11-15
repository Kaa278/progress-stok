import 'package:flutter/material.dart';
import '../models/cabang_model.dart'; // Asumsi lokasi file
import '../services/local_storage.dart'; // Asumsi lokasi file
import '../models/user_model.dart'; // Asumsi lokasi file

// Impor dari file baru yang akan dibuat
import 'add_cabang_screen.dart';

// ============================================================
// =============== CABANG SCREEN (DAFTAR CABANG) ============
// ============================================================
class CabangScreen extends StatefulWidget {
  const CabangScreen({super.key});

  @override
  State<CabangScreen> createState() => _CabangScreenState();
}

class _CabangScreenState extends State<CabangScreen> {
  List<CabangModel> _cabangList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchCabang();
  }

  Future<void> _fetchCabang() async {
    setState(() => _isLoading = true);
    final list = await LocalStorage.getCabang();
    setState(() {
      _cabangList = list;
      _isLoading = false;
    });
  }

  void _navigateToAddCabang() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddCabangScreen()),
    );
    if (result == true) {
      _fetchCabang(); // refresh setelah tambah
    }
  }

  void _navigateToDetailCabang(CabangModel cabang) {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => DetailCabangScreen(cabang: cabang)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: Colors.red));
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Daftar Cabang",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20,
              color: Colors.black87,
            ),
          ),
          Container(
            width: 150,
            margin: const EdgeInsets.only(top: 6, bottom: 12),
            child: const Divider(thickness: 2, color: Colors.black),
          ),
          Expanded(
            child: _cabangList.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.storefront, size: 80, color: Colors.grey),
                        SizedBox(height: 10),
                        Text("Belum ada data Cabang.",
                            style: TextStyle(fontSize: 18, color: Colors.grey)),
                        SizedBox(height: 5),
                        Text("Silakan tambahkan cabang baru.",
                            style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemBuilder: (context, index) {
                      final cabang = _cabangList[index];
                      return _cabangCard(cabang);
                    },
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: 12), // jarak antar card
                    itemCount: _cabangList.length,
                  ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              onPressed: _navigateToAddCabang,
              icon: const Icon(Icons.add),
              label: const Text("Cabang"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cabangCard(CabangModel cabang) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: () => _navigateToDetailCabang(cabang),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 0, 12), // Padding kanan dihilangkan untuk tombol
          decoration: BoxDecoration(
            color: Colors.red,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              // 1. Icon Cabang (Kiri)
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child:
                    const Icon(Icons.store, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 12),

              // 2. Teks Nama + Alamat (Tengah)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cabang.nama,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      cabang.alamat,
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 12),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // 3. Tombol Lihat Detail (Kanan)
              TextButton(
                onPressed: () => _navigateToDetailCabang(cabang),
                child: const Text('Lihat', style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.underline,
                  decorationColor: Colors.white
                )),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// =============== DETAIL CABANG SCREEN (UI BARU) ===========
// ============================================================

class DetailCabangScreen extends StatefulWidget {
  final CabangModel cabang;

  const DetailCabangScreen({super.key, required this.cabang});

  @override
  State<DetailCabangScreen> createState() => _DetailCabangScreenState();
}

class _DetailCabangScreenState extends State<DetailCabangScreen> {
  // Data State
  UserModel? _cabangUser;
  bool _isLoadingUser = true;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  // --- LOGIC FETCH DATA ---
  Future<void> _fetchUserData() async {
    final List<UserModel> allUsers = await LocalStorage.getUsers();

    final user = allUsers.firstWhere(
      (u) => u.cabangId == widget.cabang.id,
      orElse: () => UserModel(
        id: '',
        name: 'Tidak Ditemukan',
        email: 'N/A',
        password: 'N/A',
        role: 'cabang',
        cabangId: widget.cabang.id,
      ),
    );

    setState(() {
      _cabangUser = user;
      _isLoadingUser = false;
    });
  }

  // --- HELPER UNTUK UI ---

  // Helper untuk membuat baris detail dengan gaya Card Tambah Cabang
  Widget _buildDetailRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 12.0, bottom: 4.0),
          child: Text(
            label,
            style: TextStyle(
              color: Colors.grey.shade700,
              fontSize: 14,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 12),
        const Divider(height: 1, color: Colors.black12),
      ],
    );
  }

  // Helper untuk membuat Card Formulir (mirip AddCabangScreen)
  Widget _buildFormCard(String title, List<Widget> children) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: Colors.grey.shade300)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.red)),
            const Divider(color: Colors.red),
            ...children,
          ],
        ),
      ),
    );
  }

  // --- WIDGET BUILD ---
  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    // Perkiraan tinggi header merah
    const headerHeight = 40.0 + 16.0 + 20.0;

    return Scaffold(
      // Background Merah Pekat (seperti AddCabangScreen)
      backgroundColor: const Color(0xFFF44336),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. HEADER MERAH KUSTOM
            Padding(
              padding: const EdgeInsets.only(top: 40, left: 16, bottom: 16),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    "Detail Cabang", // Judul Header
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),

            // 2. KONTEN PUTIH DETAIL (ConstrainedBox untuk mengisi sisa layar)
            ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: screenHeight - headerHeight - MediaQuery.of(context).padding.top,
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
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
                child: _isLoadingUser
                    ? const Center(child: CircularProgressIndicator(color: Colors.red))
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Judul Utama dalam Card Putih
                          const Text("Detail Cabang",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 24,
                                  color: Colors.black87)),
                          const SizedBox(height: 16),

                          // Card Data Cabang
                          _buildFormCard(
                            "Data Cabang",
                            [
                              _buildDetailRow("Nama Cabang", widget.cabang.nama),
                              _buildDetailRow("Alamat Cabang", widget.cabang.alamat),
                              // Asumsi: Setiap cabang yang dibuat memiliki 1 user
                              _buildDetailRow("Jumlah Pegawai", "2"),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Card Data Akun Cabang
                          _buildFormCard(
                            "Data Akun Cabang (User)",
                            [
                              _buildDetailRow("Nama User Pegawai", _cabangUser!.name),
                              _buildDetailRow("Username/Email", _cabangUser!.email),
                              // Menampilkan password sesuai permintaan
                              _buildDetailRow("Password", _cabangUser!.password),
                            ],
                          ),
                          const SizedBox(height: 32),
                          // Tempat untuk tombol aksi lain jika diperlukan (misalnya Edit/Delete)
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}