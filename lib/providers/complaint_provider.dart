import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/database_service.dart';
import 'auth_provider.dart';

final myComplaintsProvider =
    StreamProvider<List<Map<String, dynamic>>>((ref) {
  final auth = ref.watch(authStateProvider);
  final user = auth.maybeWhen(data: (u) => u, orElse: () => null);
  return DatabaseService.complaintsStream(user?.uid);
});

final allComplaintsProvider =
    StreamProvider<List<Map<String, dynamic>>>((ref) {
  return DatabaseService.allComplaintsStream();
});