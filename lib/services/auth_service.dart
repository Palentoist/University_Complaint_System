import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppUser {
  final String uid;
  final String email;
  AppUser({required this.uid, required this.email});
}

class AuthService {
  static const _usersBox = 'users';           // Hive box: email -> password
  static const _currentUserKey = 'currentUid';
  static const _currentEmailKey = 'currentEmail';

  Future<Box> get _users async {
    if (Hive.isBoxOpen(_usersBox)) return Hive.box(_usersBox);
    return Hive.openBox(_usersBox);
  }

  Future<AppUser?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final uid = prefs.getString(_currentUserKey);
    final email = prefs.getString(_currentEmailKey);
    if (uid == null || email == null) return null;
    return AppUser(uid: uid, email: email);
  }

  Future<AppUser> register(String email, String password) async {
    final users = await _users;
    if (users.containsKey(email)) {
      throw Exception('Email already registered');
    }
    final uid = DateTime.now().millisecondsSinceEpoch.toString();
    await users.put(email, {'uid': uid, 'password': password});
    await _saveSession(uid, email);
    return AppUser(uid: uid, email: email);
  }

  Future<AppUser> login(String email, String password) async {
    final users = await _users;
    final data = users.get(email);
    if (data == null) throw Exception('No account with this email');
    if (data['password'] != password) throw Exception('Wrong password');
    await _saveSession(data['uid'], email);
    return AppUser(uid: data['uid'], email: email);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
    await prefs.remove(_currentEmailKey);
  }

  Future<void> _saveSession(String uid, String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUserKey, uid);
    await prefs.setString(_currentEmailKey, email);
  }
}