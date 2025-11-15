import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/local_storage.dart';
import '../models/stok_model.dart';
import 'add_stok_screen.dart';

class StokScreen extends StatefulWidget {
  final bool isAdmin;
  final String? cabangId;

  const StokScreen({
    super.key,
    required this.isAdmin,
    this.cabangId,
  });

  @override
  State<StokScreen> createState() => StokScreenState();
}

class StokScreenState extends State<StokScreen> {
  List<StokModel> _stokList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchStok();
  }

  void refreshData() => _fetchStok();

  Future<void> _fetchStok() async {
    setState(() => _isLoading = true);
    final list = await LocalStorage.getStok();

    if (widget.isAdmin) {
      _stokList = list.where((s) => s.isRequested).toList();
    } else {
      _stokList = list.where((s) => s.cabangId == widget.cabangId).toList();
    }

    setState(() => _isLoading = false);
  }

  Widget _stokCard(StokModel stok) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.15),
            blurRadius: 4,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            stok.nama,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          Text(
            "${stok.jumlah.toStringAsFixed(0)} pack",
            style: TextStyle(
                fontSize: 16, color: Colors.red.shade700, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _requestCard(StokModel stok) {
    final date = DateFormat('d/M/yyyy').format(stok.requestDate);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
            ),
            child: Text(
              "Cabang ID: ${stok.cabangId}",
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    "Diajukan: $date",
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 8),
                Text("Item:", style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        stok.nama,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Text(
                      "${stok.jumlah.toStringAsFixed(0)} pack",
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.bold, color: Colors.red),
                    ),
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  void _navigateToAddStok() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddStokScreen(
          cabangId: widget.cabangId ?? 'GudangPusat',
          isRequest: !widget.isAdmin,
        ),
      ),
    );

    if (result == true) {
      _fetchStok(); // refresh list setelah kirim stok
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: Colors.red));
    }

    final title = widget.isAdmin ? "Permintaan Stok" : "Daftar Stok Bahan";
    final emptyMessage = widget.isAdmin ? "Belum ada permintaan stok." : "Belum ada stok.";
    final buttonText = widget.isAdmin ? "Tambah Stok" : "Kirim Stok";

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
          Container(
            width: 140,
            margin: const EdgeInsets.only(top: 6, bottom: 12),
            child: const Divider(thickness: 2, color: Colors.black),
          ),
          Expanded(
            child: _stokList.isEmpty
                ? Center(child: Text(emptyMessage, style: const TextStyle(color: Colors.grey)))
                : RefreshIndicator(
                    onRefresh: _fetchStok,
                    child: ListView.separated(
                      itemCount: _stokList.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) {
                        final stok = _stokList[i];
                        return widget.isAdmin ? _requestCard(stok) : _stokCard(stok);
                      },
                    ),
                  ),
          ),
          Padding(
            padding: EdgeInsets.only(top: 12, bottom: bottomPadding > 0 ? bottomPadding : 16),
            child: Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: Text(buttonText),
                onPressed: _navigateToAddStok,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
