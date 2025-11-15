import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/local_storage.dart';
import '../models/stok_model.dart';

class RiwayatScreen extends StatefulWidget {
  final String? cabangId;   // Bisa null
  final bool isAdmin;       // Jika admin, tampilkan semua permintaan

  const RiwayatScreen({
    super.key,
    this.cabangId,
    this.isAdmin = false,
  });

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  List<StokModel> _riwayat = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRiwayat();
  }

  Future<void> _loadRiwayat() async {
    setState(() => _isLoading = true);

    final allStok = await LocalStorage.getStok();

    // Filter hanya stok yang dikirim (isRequested = true)
    List<StokModel> list = allStok.where((s) => s.isRequested).toList();

    // Filter cabang jika bukan admin dan cabangId tersedia
    if (!widget.isAdmin && widget.cabangId != null) {
      list = list.where((s) => s.cabangId == widget.cabangId).toList();
    }

    // Urutkan berdasarkan tanggal terbaru
    list.sort((a, b) => b.requestDate.compareTo(a.requestDate));

    setState(() {
      _riwayat = list;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Riwayat Pengiriman",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Container(width: 180, height: 2, color: Colors.black),
            const SizedBox(height: 20),
            if (_isLoading)
              const Expanded(
                child: Center(
                  child: CircularProgressIndicator(color: Colors.red),
                ),
              )
            else
              Expanded(
                child: _riwayat.isEmpty
                    ? const Center(
                        child: Text(
                          "Belum ada riwayat pengiriman.",
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadRiwayat,
                        child: ListView.builder(
                          itemCount: _riwayat.length,
                          itemBuilder: (context, index) {
                            final item = _riwayat[index];
                            final dateStr = DateFormat('d/M/yyyy').format(item.requestDate);

                            return Card(
                              elevation: 2,
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                title: Text(
                                  item.nama,
                                  style: const TextStyle(
                                      fontSize: 17, fontWeight: FontWeight.bold),
                                ),
                                subtitle: Text(
                                  "Jumlah: ${item.jumlah.toStringAsFixed(0)} ${item.satuan}\nTanggal: $dateStr",
                                  style: const TextStyle(fontSize: 15),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}
