class StokModel {
  final String id;
  final String nama; // Nama item stok, misalnya 'Tepung Terigu'
  final String satuan; // Misalnya 'kg', 'L', 'bungkus'
  final double jumlah; // Jumlah stok
  final String cabangId; // Stok di cabang mana
  // Properti baru untuk melacak status permintaan:
  final bool isRequested; 
  final DateTime requestDate;

  StokModel({
    required this.id,
    required this.nama,
    required this.satuan,
    required this.jumlah,
    required this.cabangId,
    // Nilai default untuk properti baru
    this.isRequested = false, 
    DateTime? requestDate,
  }) : this.requestDate = requestDate ?? DateTime.now(); // Menggunakan waktu saat ini jika requestDate null

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'satuan': satuan,
        'jumlah': jumlah,
        'cabangId': cabangId,
        'isRequested': isRequested,
        'requestDate': requestDate.toIso8601String(), // Simpan sebagai string ISO 8601
      };

  factory StokModel.fromJson(Map<String, dynamic> json) => StokModel(
        id: json['id'],
        nama: json['nama'],
        satuan: json['satuan'],
        jumlah: json['jumlah'],
        cabangId: json['cabangId'],
        isRequested: json['isRequested'] ?? false, // Beri nilai default jika tidak ada
        requestDate: json['requestDate'] != null 
            ? DateTime.parse(json['requestDate']) 
            : DateTime.now(),
      );
      
  // Method untuk kemudahan membuat objek baru dengan perubahan parsial
  StokModel copyWith({
    String? id,
    String? nama,
    String? satuan,
    double? jumlah,
    String? cabangId,
    bool? isRequested,
    DateTime? requestDate,
  }) {
    return StokModel(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      satuan: satuan ?? this.satuan,
      jumlah: jumlah ?? this.jumlah,
      cabangId: cabangId ?? this.cabangId,
      isRequested: isRequested ?? this.isRequested,
      requestDate: requestDate ?? this.requestDate,
    );
  }
}