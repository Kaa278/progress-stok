// File: widgets/header_user.dart
import 'package:flutter/material.dart';

class HeaderUser extends StatelessWidget {
  final VoidCallback onLogout;
  final String userName;
  final String cabangName;
  final String avatarAsset; // Contoh: 'assets/images/user_icon.png'

  const HeaderUser({
    super.key,
    required this.onLogout,
    required this.userName,
    required this.cabangName,
    this.avatarAsset = 'assets/images/user_icon.png', // Default
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF44336), // Warna merah pekat
      padding: const EdgeInsets.only(top: 40, left: 16, right: 16, bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Info Profil
              Row(
                children: [
                  // Gambar Avatar (Gunakan asset atau Icon)
                  ClipOval(
                    child: Image.asset(
                      avatarAsset, // Ganti dengan path asset Anda
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.person, color: Colors.white, size: 40),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        cabangName,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              // Tombol Logout
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.white, size: 28),
                onPressed: onLogout,
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Tambahkan sedikit spasi di bawah header jika diperlukan
        ],
      ),
    );
  }
}