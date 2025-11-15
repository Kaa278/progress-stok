import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/user_model.dart';
import '../models/cabang_model.dart';
import '../models/stok_model.dart';
import '../models/laporan_model.dart';

class LocalStorage {
  static const String _userKey = 'loggedInUser';
  static const String _usersListKey = 'users';
  static const String _cabangListKey = 'cabangs';
  static const String _stokListKey = 'stok';
  static const String _laporanListKey = 'laporans';

  // Daftar item stok yang tersedia untuk Dropdown
  static final List<String> availableStockItems = [
    'Cumi',
    'Gurita',
    'Bumbu Kuning',
    'Balado',
  ];

  static Future<List<String>> getAvailableStockItems() async {
    return Future.value(availableStockItems);
  }

  // ================= INIT DATA =================
  static Future<void> initData() async {
    final prefs = await SharedPreferences.getInstance();
    // Cek apakah sudah pernah inisialisasi default
    final alreadyInit = prefs.getBool('isInitDone') ?? false;
    if (!alreadyInit) {
      await _initializeDefaultData();
      await prefs.setBool('isInitDone', true);
    }
  }

  // ================= PRIVATE INITIALIZE =================
  static Future<void> _initializeDefaultData() async {
    final prefs = await SharedPreferences.getInstance();

    // Ambil user & cabang
    List<UserModel> users = await _getUsersRaw();
    List<CabangModel> cabangs = await getCabang();
    bool needsUserUpdate = false;

    // --- 1. Buat admin default jika belum ada ---
    if (!users.any((user) => user.role == 'admin')) {
      final adminUser = UserModel(
        id: 'admin_1',
        name: 'Admin Pusat',
        email: 'admin',
        password: 'admin',
        role: 'admin',
      );
      users.add(adminUser);
      needsUserUpdate = true;
    }

    // --- 2. Hapus data default lama jika ada ---
    const defaultCabangId = 'cabang_default_1';
    if (cabangs.any((c) => c.id == defaultCabangId)) {
      cabangs.removeWhere((c) => c.id == defaultCabangId);
      await saveCabang(cabangs);
    }

    if (users.any((user) => user.email == 'ka')) {
      users.removeWhere((user) => user.email == 'ka');
      needsUserUpdate = true;
    }

    if (needsUserUpdate) {
      await prefs.setStringList(
          _usersListKey, users.map((e) => jsonEncode(e.toJson())).toList());
    }
  }

  // ================= USER MANAGEMENT =================
  static Future<List<UserModel>> _getUsersRaw() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_usersListKey) ?? [];
    return list.map((e) => UserModel.fromJson(jsonDecode(e))).toList();
  }

  static Future<List<UserModel>> getUsers() async {
    // Hanya ambil user, jangan panggil _initializeDefaultData lagi
    return _getUsersRaw();
  }

  static Future<UserModel?> login(String email, String password) async {
    final users = await getUsers();
    try {
      final user = users.firstWhere(
        (u) => u.email == email && u.password == password,
      );
      // Simpan logged-in user jika bukan admin
      if (user.role != 'admin') {
        await setLoggedInUser(user);
      }
      return user;
    } catch (e) {
      return null;
    }
  }

  static Future<void> setLoggedInUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    if (user.role != 'admin') {
      await prefs.setString(_userKey, jsonEncode(user.toJson()));
    }
  }

  static Future<UserModel?> getLoggedInUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString(_userKey);
    if (userData != null) {
      return UserModel.fromJson(jsonDecode(userData));
    }
    return null;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }

  // ================= CABANG =================
  static Future<List<CabangModel>> getCabang() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_cabangListKey) ?? [];
    return list.map((e) => CabangModel.fromJson(jsonDecode(e))).toList();
  }

  static Future<void> saveCabang(List<CabangModel> cabangList) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        _cabangListKey, cabangList.map((e) => jsonEncode(e.toJson())).toList());
  }

  // ================= STOK =================
  static Future<List<StokModel>> getStok() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_stokListKey) ?? [];
    return list.map((e) => StokModel.fromJson(jsonDecode(e))).toList();
  }

  static Future<void> saveStok(List<StokModel> stokList) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        _stokListKey, stokList.map((e) => jsonEncode(e.toJson())).toList());
  }

  // ================= LAPORAN =================
  static Future<List<LaporanModel>> getLaporan() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_laporanListKey) ?? [];
    return list.map((e) => LaporanModel.fromJson(jsonDecode(e))).toList();
  }

  static Future<void> addLaporan(LaporanModel laporan) async {
    final list = await getLaporan();
    list.add(laporan);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        _laporanListKey, list.map((e) => jsonEncode(e.toJson())).toList());
  }

  // ================= TAMBAH USER =================
  static Future<void> addUser(UserModel user) async {
    final users = await _getUsersRaw();
    users.add(user);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        _usersListKey, users.map((e) => jsonEncode(e.toJson())).toList());
  }
}
