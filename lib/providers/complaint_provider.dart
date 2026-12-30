import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/database_service.dart';
import 'auth_provider.dart';

final myComplaintsProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return Stream.value(<Map<String, dynamic>>[]);
  return DatabaseService.complaintsStream(user.uid);
});

final allComplaintsProvider = StreamProvider<List<Map<String, dynamic>>>(
    (ref) => DatabaseService.allComplaintsStream());
