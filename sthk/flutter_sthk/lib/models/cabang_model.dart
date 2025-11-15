class CabangModel {
  final String id;
  final String nama;
  final String alamat;

  CabangModel({
    required this.id,
    required this.nama,
    required this.alamat,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'alamat': alamat,
      };

  factory CabangModel.fromJson(Map<String, dynamic> json) => CabangModel(
        id: json['id'],
        nama: json['nama'],
        alamat: json['alamat'],
      );
}