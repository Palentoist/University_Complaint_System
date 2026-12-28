import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/database_service.dart';

final noticesProvider =
    StreamProvider<List<Map<String, dynamic>>>((ref) {
  return DatabaseService.noticesStream();
});