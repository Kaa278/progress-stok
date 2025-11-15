import 'package:flutter/material.dart';

class HeaderAdmin extends StatelessWidget {
  final VoidCallback onLogout;
  final String adminName;
  final String avatarAsset;

  const HeaderAdmin({
    super.key,
    required this.onLogout,
    required this.adminName,
    required this.avatarAsset,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // PERBAIKAN 1: Mengurangi tinggi total dari 160 menjadi 140
      height: 120, 
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        16, 
        // PERBAIKAN 2: Mengurangi padding atas dari 50 menjadi 40
        20, 
        16, 
        24
      ),
      decoration: const BoxDecoration(
        color: Color(0xFFF44336), // Merah khas Admin
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(26),
          bottomRight: Radius.circular(26),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: Colors.white,
                backgroundImage: AssetImage(avatarAsset),
              ),
              const SizedBox(width: 10),
              Text(
                adminName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          InkWell(
            onTap: onLogout,
            borderRadius: BorderRadius.circular(30),
            child: const Padding(
              padding: EdgeInsets.all(8),
              child: Icon(
                Icons.logout_outlined,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
        ],
      ),
    );
  }
}