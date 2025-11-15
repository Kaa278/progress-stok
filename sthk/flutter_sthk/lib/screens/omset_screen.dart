import 'package:flutter/material.dart';
import '../services/local_storage.dart'; // Asumsikan file ini ada
import '../models/laporan_model.dart'; // Asumsikan file ini ada
import 'package:intl/intl.dart';

// --- WIDGET PENDUKUNG: OmsetCard ---
// Widget ini tidak digunakan lagi di OmsetScreen cabang, tapi dipertahankan.
class OmsetCard extends StatelessWidget {
  final String cabangNama;
  final String tanggal;
  final double pendapatan;
  final double pengeluaran;
  final double profit;

  final currencyFormatter =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);

  OmsetCard({
    super.key,
    required this.cabangNama,
    required this.tanggal,
    required this.pendapatan,
    required this.pengeluaran,
    required this.profit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade100,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.red.shade400, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            cabangNama,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          Text(
            tanggal,
            style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
          ),
          const Divider(color: Colors.red, height: 10),
          _buildRow("Pendapatan", pendapatan, Colors.green.shade700),
          _buildRow("Pengeluaran (Est.)", pengeluaran, Colors.red.shade700),
          _buildRow("Profit Bersih", profit, Colors.blue.shade700, isBold: true),
        ],
      ),
    );
  }

  Widget _buildRow(String label, double value, Color color,
      {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal),
          ),
          Text(
            currencyFormatter.format(value),
            style: TextStyle(
                color: color,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal),
          ),
        ],
      ),
    );
  }
}
// --- AKHIR WIDGET PENDUKUNG ---
class KirimOmsetScreen extends StatefulWidget {
  final String cabangId;
  final String cabangNama;

  const KirimOmsetScreen(
      {super.key, required this.cabangId, required this.cabangNama});

  @override
  State<KirimOmsetScreen> createState() => _KirimOmsetScreenState();
}

class _KirimOmsetScreenState extends State<KirimOmsetScreen> {
  final TextEditingController _omsetC = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  void _submitOmset() async {
    if (_formKey.currentState!.validate()) {
      final omset = double.tryParse(_omsetC.text.replaceAll('.', '')) ?? 0;

      final newLaporan = LaporanModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        cabangId: widget.cabangId,
        cabangNama: widget.cabangNama,
        totalOmset: omset,
        tanggal: DateTime.now(),
      );

      await LocalStorage.addLaporan(newLaporan);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Laporan omset berhasil dikirim.")),
        );
        Navigator.pop(context, true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final headerHeight = 40.0 + 16.0 + 20.0 + MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: const Color(0xFFF44336),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // HEADER MERAH
            Padding(
              padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 16,
                  left: 16,
                  bottom: 16),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context, false),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "Kirim Laporan Omset",
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),

            // KONTEN PUTIH DENGAN BORDER RADIUS
            ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: screenHeight - headerHeight,
              ),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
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
                      Text("Form Laporan Omset",
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 24,
                              color: Colors.black87)),
                      const SizedBox(height: 16),

                      // Input untuk Omset
                      Card(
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
                              Text("Input Data Omset",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Colors.red)),
                              const Divider(color: Colors.red),
                              Text("Cabang: ${widget.cabangNama}",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16)),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _omsetC,
                                keyboardType: TextInputType.number,
                                style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red),
                                decoration: InputDecoration(
                                  labelText: 'Total Omset (Rp)',
                                  hintText: 'Masukkan total omset harian',
                                  prefixIcon: const Icon(Icons.money,
                                      color: Colors.red),
                                  // Border penuh yang lebih jelas
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide:
                                        const BorderSide(color: Colors.red),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: const BorderSide(
                                        color: Colors.red, width: 2),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                      vertical: 16, horizontal: 12),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty)
                                    return 'Total Omset harus diisi';
                                  if (double.tryParse(value.replaceAll('.', '')) ==
                                      null) return 'Input harus berupa angka';
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 32),

                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20))),
                        onPressed: _submitOmset,
                        child: const Text("KIRIM LAPORAN",
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(height: 16),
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

// OmsetScreen Utama
class OmsetScreen extends StatefulWidget {
  final bool isAdmin;
  final String? cabangId;
  final String? cabangNama;

  const OmsetScreen(
      {super.key, required this.isAdmin, this.cabangId, this.cabangNama});

  @override
  State<OmsetScreen> createState() => _OmsetScreenState();
}

class _OmsetScreenState extends State<OmsetScreen> {
  List<LaporanModel> _omsetList = [];
  bool _isLoading = true;
  final currencyFormatter =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _fetchOmset();
  }

  Future<void> _fetchOmset() async {
    setState(() => _isLoading = true);
    final list = await LocalStorage.getLaporan();

    if (!widget.isAdmin && widget.cabangId != null) {
      _omsetList = list.where((l) => l.cabangId == widget.cabangId).toList();
    } else {
      _omsetList = list;
    }

    _omsetList.sort((a, b) => b.tanggal.compareTo(a.tanggal));
    setState(() => _isLoading = false);
  }

  void _navigateToKirimOmset() async {
    if (widget.cabangId == null || widget.cabangNama == null) return;
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => KirimOmsetScreen(
          cabangId: widget.cabangId!,
          cabangNama: widget.cabangNama!,
        ),
      ),
    );
    if (result == true) _fetchOmset();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      // DITEMPATKAN DI TENGAH CONTENT PUTIH
      return const Center(child: CircularProgressIndicator(color: Colors.red));
    }

    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.isAdmin ? "Laporan Omset Semua Cabang" : "Laporan Omset Cabang Anda",
          style: const TextStyle(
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
      ],
    );

    Widget omsetListWidget;
    if (_omsetList.isEmpty) {
      omsetListWidget = Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.bar_chart, size: 80, color: Colors.grey),
            const SizedBox(height: 10),
            Text(widget.isAdmin
                ? "Belum ada laporan omset dari semua cabang."
                : "Anda belum mengirim laporan omset.",
                style: const TextStyle(fontSize: 14, color: Colors.grey)),
            if (!widget.isAdmin)
              const Text("Tekan tombol di bawah untuk membuat laporan baru.",
                  style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    } else {
      omsetListWidget = RefreshIndicator(
        onRefresh: _fetchOmset,
        child: ListView.builder(
          // PADDING DIATAS DIBERIKAN SEDIKIT AGAR TIDAK MENEMPEL HEADER
          // PADDING DIBAWAH DIBERIKAN UNTUK JEDA DENGAN BOTTOM BUTTON
          padding: const EdgeInsets.only(top: 8, bottom: 80, left: 16, right: 16),
          itemCount: _omsetList.length,
          itemBuilder: (context, index) {
            final data = _omsetList[index];
            final formattedDate = DateFormat('d/M/yyyy').format(data.tanggal);

            // TAMPILAN LIST OMSET
            return Card(
              color: Colors.red.shade100,
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                title: Text(
                  widget.isAdmin ? data.cabangNama : "Total Omset",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text("Tanggal: $formattedDate"),
                trailing: Text(
                  currencyFormatter.format(data.totalOmset),
                  style: const TextStyle(
                      color: Colors.red, fontWeight: FontWeight.bold),
                ),
              ),
            );
          },
        ),
      );
    }

    // --- LAYOUT UTAMA OmsetScreen (Di dalam Container Putih) ---
    return Stack(
      children: [
        // 1. Header dan List Konten
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header yang harus diposisikan di awal Container Putih
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 0), // PADDING UNTUK JUDUL
              child: header,
            ),
            // List Omset (tanpa padding horizontal karena padding sudah ada di ListView)
            Expanded(child: omsetListWidget),
          ],
        ),

        // 2. Tombol Tambah Laporan (diletakkan di bagian bawah Stack)
        if (!widget.isAdmin)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              color: Colors.white, // Menutup ujung list dan memisahkan tombol
              padding: EdgeInsets.only(
                top: 12,
                left: 16,
                right: 16,
                bottom: MediaQuery.of(context).padding.bottom > 0
                    ? MediaQuery.of(context).padding.bottom + 16
                    : 16,
              ),
              child: Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text("Kirim Omset"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: _navigateToKirimOmset,
                ),
              ),
            ),
          ),
      ],
    );
  }
}