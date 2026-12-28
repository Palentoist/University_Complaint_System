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
  static const _usersBox = 'users';
  static const _currentUidKey = 'currentUid';
  static const _currentEmailKey = 'currentEmail';
  static const _currentRoleKey = 'currentRole';

  static const adminEmail = 'admin@uni.com';
  static const adminPassword = 'admin123';

  Future<Box> get _users async {
    if (Hive.isBoxOpen(_usersBox)) return Hive.box(_usersBox);
    return Hive.openBox(_usersBox);
  }

  /// Seed the default admin the first time the app runs.
  Future<void> ensureAdminSeeded() async {
    final users = await _users;
    if (!users.containsKey(adminEmail)) {
      await users.put(adminEmail, {
        'uid': 'admin',
        'password': adminPassword,
        'role': 'admin',
      });
    }
  }

  Future<AppUser?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final uid = prefs.getString(_currentUidKey);
    final email = prefs.getString(_currentEmailKey);
    final role = prefs.getString(_currentRoleKey);
    if (uid == null || email == null || role == null) return null;
    return AppUser(uid: uid, email: email, role: role);
  }

  Future<AppUser> register(String email, String password) async {
    final users = await _users;
    if (users.containsKey(email)) {
      throw Exception('Email already registered');
    }
    // Auto-promote if the email looks like an admin address
    final role = email == adminEmail ? 'admin' : 'student';
    final uid = DateTime.now().millisecondsSinceEpoch.toString();
    await users.put(email, {'uid': uid, 'password': password, 'role': role});
    await _saveSession(uid, email, role);
    return AppUser(uid: uid, email: email, role: role);
  }

  Future<AppUser> login(String email, String password) async {
    final users = await _users;
    final data = users.get(email);
    if (data == null) throw Exception('No account with this email');
    if (data['password'] != password) throw Exception('Wrong password');
    final role = data['role'] ?? 'student';
    await _saveSession(data['uid'], email, role);
    return AppUser(uid: data['uid'], email: email, role: role);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUidKey);
    await prefs.remove(_currentEmailKey);
    await prefs.remove(_currentRoleKey);
  }

  Future<void> _saveSession(String uid, String email, String role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUidKey, uid);
    await prefs.setString(_currentEmailKey, email);
    await prefs.setString(_currentRoleKey, role);
  }
}