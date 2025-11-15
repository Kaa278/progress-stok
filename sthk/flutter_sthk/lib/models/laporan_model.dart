class LaporanModel {
  final String id;
  final String cabangId;
  final String cabangNama;
  final double totalOmset;
  final DateTime tanggal;

  LaporanModel({
    required this.id,
    required this.cabangId,
    required this.cabangNama,
    required this.totalOmset,
    required this.tanggal,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'cabangId': cabangId,
        'cabangNama': cabangNama,
        'totalOmset': totalOmset,
        'tanggal': tanggal.toIso8601String(),
      };

  factory LaporanModel.fromJson(Map<String, dynamic> json) => LaporanModel(
        id: json['id'],
        cabangId: json['cabangId'],
        cabangNama: json['cabangNama'],
        totalOmset: (json['totalOmset'] as num).toDouble(),
        tanggal: DateTime.parse(json['tanggal']),
      );
}