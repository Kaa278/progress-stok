import 'package:flutter/material.dart';

class StokCard extends StatelessWidget {
  final String nama;
  final String jumlah;

  const StokCard({
    super.key,
    required this.nama,
    required this.jumlah,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.red.shade100,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const Icon(Icons.inventory_2, color: Colors.red),
        title: Text(
          nama,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text("Jumlah: $jumlah"),
      ),
    );
  }
}
