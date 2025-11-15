import 'package:flutter/material.dart';

class CabangCard extends StatelessWidget {
  final String nama;
  final String alamat;
  final VoidCallback onTap;

  const CabangCard({
    super.key,
    required this.nama,
    required this.alamat,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.red.shade100,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const Icon(Icons.store, color: Colors.red),
        title: Text(nama, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(alamat),
        trailing: ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          onPressed: onTap,
          child: const Text("Lihat", style: TextStyle(color: Colors.white)),
        ),
      ),
    );
  }
}
