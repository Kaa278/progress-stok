import 'package:flutter/material.dart';
import '../services/local_storage.dart'; 
import '../models/stok_model.dart';

class AddStokScreen extends StatefulWidget {
    final String cabangId;
    final bool isRequest; // true: Cabang, false: Admin (Gudang Pusat)

    const AddStokScreen({super.key, required this.cabangId, this.isRequest = true});

    @override
    State<AddStokScreen> createState() => _AddStokScreenState();
}

class _AddStokScreenState extends State<AddStokScreen> {
    final _formKey = GlobalKey<FormState>();
    String? _selectedItem;
    final TextEditingController _jumlahC = TextEditingController();
    
    // Daftar stok yang akan ditampilkan di dropdown
    List<String> _stockItems = [];
    String _satuan = '';

    @override
    void dispose() {
        _jumlahC.dispose();
        super.dispose();
    }

    @override
    void initState() {
        super.initState();
        // Memanggil fungsi untuk mengisi daftar stok dari LocalStorage
        _loadStockItems();
    }

    // Fungsi untuk mengambil data stok dari LocalStorage
    Future<void> _loadStockItems() async {
        final availableStockItems = await LocalStorage.getAvailableStockItems(); 
        setState(() {
            _stockItems = availableStockItems;
        });
    }

    void _setSatuan(String? item) {
        // Satuan disetel ke 'pack' untuk semua item
        _satuan = 'pack'; 
        setState(() {});
    }

    void _submitStok() async {
        if (_formKey.currentState!.validate() && _selectedItem != null) {
            final newStok = StokModel(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                nama: _selectedItem!,
                satuan: _satuan, // Menggunakan satuan 'pack'
                jumlah: double.parse(_jumlahC.text),
                cabangId: widget.cabangId,
                isRequested: widget.isRequest,
                requestDate: widget.isRequest ? DateTime.now() : null, // Hanya set tanggal jika ini permintaan
            );

            final currentStok = await LocalStorage.getStok();
            currentStok.add(newStok);
            await LocalStorage.saveStok(currentStok); 

            String message = widget.isRequest
                ? "Permintaan stok ${newStok.nama} berhasil diajukan."
                : "Stok ${newStok.nama} berhasil ditambahkan ke Gudang Pusat.";

            if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(message)),
                );
                // Navigasi kembali dan kirim 'true' agar StokScreen bisa me-refresh
                Navigator.pop(context, true); 
            }
        }
    }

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
                                fontWeight: FontWeight.bold, fontSize: 16, color: Colors.red)),
                        const Divider(color: Colors.red),
                        ...children,
                    ],
                ),
            ),
        );
    }

    @override
    Widget build(BuildContext context) {
        final screenHeight = MediaQuery.of(context).size.height;
        final headerHeight = 40.0 + 16.0 + 20.0 + MediaQuery.of(context).padding.top; 
        
        final titleText = widget.isRequest ? "Ajukan Permintaan Stok" : "Tambah Stok Gudang";
        final buttonText = widget.isRequest ? "KIRIM STOK" : "SIMPAN STOK";
        final formTitle = widget.isRequest ? "Formulir Permintaan" : "Formulir Stok";

        return Scaffold(
            backgroundColor: const Color(0xFFF44336),
            body: SingleChildScrollView(
                child: Column(
                    children: [
                        // HEADER MERAH KUSTOM
                        Padding(
                            padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 16, left: 16, bottom: 16),
                            child: Row(
                                children: [
                                    IconButton(
                                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                                        onPressed: () => Navigator.pop(context, false), // Pop dengan false
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                        titleText,
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold),
                                    ),
                                ],
                            ),
                        ),
                        
                        // KONTEN PUTIH FORMULIR
                        ConstrainedBox(
                            constraints: BoxConstraints(
                                minHeight: screenHeight - headerHeight,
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
                                            Text(formTitle,
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 24,
                                                    color: Colors.black87)),
                                            const SizedBox(height: 16),

                                            _buildFormCard(
                                                "Input Data Stok",
                                                [
                                                    // Dropdown akan diisi berdasarkan _stockItems
                                                    DropdownButtonFormField<String>(
                                                        decoration: const InputDecoration(labelText: 'Nama Barang'),
                                                        value: _selectedItem,
                                                        items: _stockItems.isNotEmpty
                                                            ? _stockItems.map((item) {
                                                                return DropdownMenuItem(value: item, child: Text(item));
                                                            }).toList()
                                                            : [DropdownMenuItem(value: null, child: Text('Tidak ada stok'))],
                                                        onChanged: (value) {
                                                            setState(() {
                                                                _selectedItem = value;
                                                                _setSatuan(value);
                                                            });
                                                        },
                                                        validator: (value) => value == null ? 'Pilih nama barang' : null,
                                                    ),
                                                    const SizedBox(height: 10),
                                                    TextFormField(
                                                        controller: _jumlahC,
                                                        keyboardType: TextInputType.number,
                                                        decoration: InputDecoration(
                                                            labelText: 'Jumlah',
                                                            suffixText: _satuan.isNotEmpty ? _satuan : 'satuan',
                                                        ),
                                                        validator: (value) {
                                                            if (value == null || value.isEmpty) return 'Jumlah harus diisi';
                                                            if (double.tryParse(value) == null)
                                                                return 'Input harus berupa angka';
                                                            return null;
                                                        },
                                                    ),
                                                    const SizedBox(height: 12),
                                                    
                                                    if (widget.isRequest)
                                                        Padding(
                                                            padding: const EdgeInsets.only(top: 8.0),
                                                            child: Text(
                                                                'Permintaan akan dikirim ke Gudang Pusat.',
                                                                style: TextStyle(
                                                                    color: Colors.grey.shade600,
                                                                    fontSize: 12,
                                                                    fontStyle: FontStyle.italic,
                                                                ),
                                                            ),
                                                        ),
                                                    
                                                    const SizedBox(height: 10),
                                                ],
                                            ),
                                            
                                            const SizedBox(height: 32),
                                            
                                            ElevatedButton(
                                                style: ElevatedButton.styleFrom(
                                                    backgroundColor: Colors.red, 
                                                    foregroundColor: Colors.white,
                                                    padding: const EdgeInsets.symmetric(vertical: 14)),
                                                onPressed: _submitStok,
                                                child: Text(buttonText),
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
