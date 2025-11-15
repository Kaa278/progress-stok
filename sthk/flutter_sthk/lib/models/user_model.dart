class UserModel {
  final String id;
  final String name;
  final String email;
  final String password;
  final String role; // 'admin' atau 'cabang'
  final String? cabangId; // Untuk role 'cabang'

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    this.cabangId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'password': password,
        'role': role,
        'cabangId': cabangId, // null safety dihandle
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'],
        name: json['name'],
        email: json['email'],
        password: json['password'],
        role: json['role'],
        cabangId: json['cabangId'],
      );
}