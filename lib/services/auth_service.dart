import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppUser {
  final String uid;
  final String email;
  final String role; // 'admin' or 'student'
  AppUser({required this.uid, required this.email, required this.role});

  bool get isAdmin => role == 'admin';
}

class AuthService {
  static const _emailKey = 'currentEmail';
  static const adminEmail = 'admin@uni.com';
  static const adminPassword = 'admin123'; // demo only

  Future<Box> get _users async =>
      Hive.isBoxOpen('users') ? Hive.box('users') : await Hive.openBox('users');

  String _hash(String email, String p) =>
      sha256.convert(utf8.encode('$email:$p')).toString();

  Future<void> ensureAdminSeeded() async {
    final users = await _users;
    if (!users.containsKey(adminEmail)) {
      await users.put(adminEmail,
          {'uid': 'admin', 'hash': _hash(adminEmail, adminPassword), 'role': 'admin'});
    }
  }

  // The role comes from the account record, not the editable session
  Future<AppUser?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_emailKey);
    if (email == null) return null;
    final data = (await _users).get(email);
    if (data == null) return null;
    return AppUser(uid: data['uid'], email: email, role: data['role'] ?? 'student');
  }

  Future<AppUser> register(String email, String password) async {
    email = email.trim().toLowerCase();
    final users = await _users;
    if (users.containsKey(email)) throw Exception('Email already registered');
    final uid = DateTime.now().millisecondsSinceEpoch.toString();
    await users.put(email, {'uid': uid, 'hash': _hash(email, password), 'role': 'student'});
    await (await SharedPreferences.getInstance()).setString(_emailKey, email);
    return AppUser(uid: uid, email: email, role: 'student');
  }

  Future<AppUser> login(String typed, String password) async {
    final users = await _users;
    var email = typed.trim().toLowerCase();
    // Accounts made before this update may have capital letters
    if (!users.containsKey(email)) email = typed.trim();
    final data = users.get(email);
    if (data == null) throw Exception('No account with this email');
    final hash = _hash(email, password);
    // Older accounts stored plain text: check once, then upgrade
    if (data['hash'] != hash && data['password'] != password) {
      throw Exception('Wrong password');
    }
    final role = data['role'] ?? 'student';
    await users.put(email, {'uid': data['uid'], 'role': role, 'hash': hash});
    await (await SharedPreferences.getInstance()).setString(_emailKey, email);
    return AppUser(uid: data['uid'], email: email, role: role);
  }

  Future<void> logout() async =>
      (await SharedPreferences.getInstance()).remove(_emailKey);
}
