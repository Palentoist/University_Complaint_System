import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

/// Holds the current logged-in user (or null). A StateNotifier lets us
/// update it after login/logout without a Firebase stream.
class AuthNotifier extends StateNotifier<AsyncValue<AppUser?>> {
  AuthNotifier(this._svc) : super(const AsyncValue.loading()) {
    _load();
  }

  final AuthService _svc;

  Future<void> _load() async {
    try {
      final user = await _svc.getCurrentUser();
      state = AsyncValue.data(user);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> login(String email, String password) async {
    final user = await _svc.login(email, password);
    state = AsyncValue.data(user);
  }

  Future<void> register(String email, String password) async {
    final user = await _svc.register(email, password);
    state = AsyncValue.data(user);
  }

  Future<void> logout() async {
    await _svc.logout();
    state = const AsyncValue.data(null);
  }
}

final authStateProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<AppUser?>>(
  (ref) => AuthNotifier(ref.watch(authServiceProvider)),
);