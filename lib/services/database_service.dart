import 'package:hive/hive.dart';

class DatabaseService {
  static Future<Box> _box(String n) async =>
      Hive.isBoxOpen(n) ? Hive.box(n) : await Hive.openBox(n);

  // One draft per user, works on every platform
  static Future<void> saveDraft(String uid, String title, String desc, String cat) async =>
      (await _box('drafts')).put(uid, {'title': title, 'description': desc, 'category': cat});
  static Future<Map?> getDraft(String uid) async => (await _box('drafts')).get(uid) as Map?;
  static Future<void> deleteDraft(String uid) async => (await _box('drafts')).delete(uid);

  static Future<void> _add(String name, Map<String, dynamic> data) async {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    await (await _box(name)).put(id, {...data, 'id': id});
  }

  static Future<void> addComplaint(Map<String, dynamic> d) => _add('complaints', d);
  static Future<void> addNotice(Map<String, dynamic> d) => _add('notices', d);

  static Future<void> updateComplaintStatus(String id, String status) async {
    final box = await _box('complaints');
    final raw = box.get(id);
    if (raw == null) return;
    await box.put(id, {...Map<String, dynamic>.from(raw as Map), 'status': status});
  }

  static Future<void> deleteComplaint(String id) async =>
      (await _box('complaints')).delete(id);

  static Stream<List<Map<String, dynamic>>> _watch(String name, [String? userId]) async* {
    final box = await _box(name);
    List<Map<String, dynamic>> read() => box.values
        .map((e) => Map<String, dynamic>.from(e as Map))
        .where((m) => userId == null || m['userId'] == userId)
        .toList()
      ..sort((a, b) => (b['createdAt'] ?? '').compareTo(a['createdAt'] ?? ''));
    yield read();
    yield* box.watch().map((_) => read());
  }

  static Stream<List<Map<String, dynamic>>> complaintsStream(String? userId) =>
      _watch('complaints', userId);
  static Stream<List<Map<String, dynamic>>> allComplaintsStream() => _watch('complaints');
  static Stream<List<Map<String, dynamic>>> noticesStream() => _watch('notices');
}
