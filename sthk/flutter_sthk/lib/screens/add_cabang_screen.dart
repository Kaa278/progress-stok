import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart'; // Asumsi lokasi file
import '../models/cabang_model.dart'; // Asumsi lokasi file
import '../services/local_storage.dart'; // Asumsi lokasi file

// ============================================================
// =============== FORM TAMBAH CABANG (SUDAH DIMODIFIKASI) ====
// ============================================================
class AddCabangScreen extends StatefulWidget {
  const AddCabangScreen({super.key});

  @override
  State<AddCabangScreen> createState() => _AddCabangScreenState();
}

class _AddCabangScreenState extends State<AddCabangScreen> {
  final TextEditingController namaC = TextEditingController();
  final TextEditingController alamatC = TextEditingController();
  final TextEditingController emailUserC = TextEditingController();
  final TextEditingController passUserC = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  void _addCabang() async {
    if (_formKey.currentState!.validate()) {
      final newCabang = CabangModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        nama: namaC.text,
        alamat: alamatC.text,
      );

      final cabangList = await LocalStorage.getCabang();
      cabangList.add(newCabang);
      await LocalStorage.saveCabang(cabangList);

      final newUser = UserModel(
        id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
        name: 'User ${namaC.text}',
        email: emailUserC.text,
        password: passUserC.text,
        role: 'cabang',
        cabangId: newCabang.id,
      );

      final users = await LocalStorage.getUsers();
      users.add(newUser);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        'users',
        users.map((e) => jsonEncode(e.toJson())).toList(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Cabang dan User berhasil ditambahkan")),
        );
        // Kembali ke CabangScreen dan memicu refresh
        Navigator.pop(context, true); 
      }
    }
  }

  // Helper function untuk membuat Card formulir
  Widget _buildFormCard(BuildContext context,
      {required String title, required List<Widget> children}) {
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

  // Helper function untuk membuat label di atas TextFormField
  Widget _buildLabelText(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 4.0),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.grey.shade700,
          fontSize: 14,
        ),
      ),
    );
  }

  // Helper function untuk styling input
  InputDecoration _inputDecoration({required String hint}) {
    return const InputDecoration(
      isDense: true,
      contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 0),
      enabledBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: Colors.grey),
      ),
      focusedBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: Colors.red, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Tinggi total layar
    final screenHeight = MediaQuery.of(context).size.height;
    // Perkirakan tinggi header merah kustom Anda
    const headerHeight = 40.0 + 16.0 + 20.0; // Padding top + bottom + perkiraan tinggi Row/judul

    return Scaffold(
      // Background merah pekat
      backgroundColor: const Color(0xFFF44336),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Merah dengan Tombol Back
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
                    "Tambah Cabang Baru",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),

            // Konten Putih Formulir (Card)
            // Diberi tinggi minimal agar selalu mengisi sisa layar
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
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // JUDUL UTAMA "Tambah Cabang Baru" (Sesuai gaya card putih)
                      const Text("Tambah Cabang Baru",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 24,
                              color: Colors.black87)),
                      const SizedBox(height: 16),

                      // Card Data Cabang
                      _buildFormCard(
                        context,
                        title: "Data Cabang",
                        children: [
                          _buildLabelText("Nama Cabang"),
                          TextFormField(
                            controller: namaC,
                            decoration:
                                _inputDecoration(hint: 'Nama Cabang'),
                            validator: (value) =>
                                value!.isEmpty ? 'Nama Cabang harus diisi' : null,
                          ),
                          const SizedBox(height: 16),
                          _buildLabelText("Alamat Cabang"),
                          TextFormField(
                            controller: alamatC,
                            decoration:
                                _inputDecoration(hint: 'Alamat Cabang'),
                            validator: (value) => value!.isEmpty
                                ? 'Alamat Cabang harus diisi'
                                : null,
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Card Data Akun Cabang
                      _buildFormCard(
                        context,
                        title: "Data Akun Cabang",
                        children: [
                          _buildLabelText("Email/Username User Cabang"),
                          TextFormField(
                            controller: emailUserC,
                            decoration: _inputDecoration(
                                hint: 'Email/Username User Cabang'),
                            validator: (value) => value!.isEmpty
                                ? 'Email/Username harus diisi'
                                : null,
                          ),
                          const SizedBox(height: 16),
                          _buildLabelText("Password User Cabang"),
                          TextFormField(
                            controller: passUserC,
                            obscureText: true,
                            decoration:
                                _inputDecoration(hint: 'Password User Cabang'),
                            validator: (value) =>
                                value!.isEmpty ? 'Password harus diisi' : null,
                          ),
                        ],
                      ),

                      const SizedBox(height: 32),

                      // Tombol Simpan
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: _addCabang,
                        child: const Text("SIMPAN CABANG",
                            style: TextStyle(fontSize: 18)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}