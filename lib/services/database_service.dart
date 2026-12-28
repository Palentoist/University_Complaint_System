import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:hive/hive.dart';

class DatabaseService {
  static Database? _db;

  static const _complaintsBox = 'complaints';
  static const _noticesBox = 'notices';

  // ---------- Sqflite (drafts) ----------
  static Future<void> init() async {
    final dbPath = join(await getDatabasesPath(), 'unimanage.db');
    _db = await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE drafts(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT, description TEXT, category TEXT
          )
        ''');
      },
    );
  }

  static Future<void> saveDraft(String title, String desc, String cat) async {
    if (_db == null) return;
    await _db!.insert('drafts', {
      'title': title,
      'description': desc,
      'category': cat,
    });
  }

  static Future<List<Map<String, dynamic>>> getDrafts() async {
    if (_db == null) return [];
    return _db!.query('drafts', orderBy: 'id DESC');
  }

  // ---------- Hive: complaints ----------
  static Future<Box> get _complaints async {
    if (Hive.isBoxOpen(_complaintsBox)) return Hive.box(_complaintsBox);
    return Hive.openBox(_complaintsBox);
  }

  static Future<void> addComplaint(Map<String, dynamic> data) async {
    final box = await _complaints;
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    await box.put(id, {...data, 'id': id});
  }

  static Future<void> updateComplaintStatus(String id, String status) async {
    final box = await _complaints;
    final raw = box.get(id);
    if (raw == null) return;
    final map = Map<String, dynamic>.from(raw as Map);
    map['status'] = status;
    await box.put(id, map);
  }

  static Future<void> deleteComplaint(String id) async {
    final box = await _complaints;
    await box.delete(id);
  }

  /// Returns a Stream that emits the full list every time the box changes.
  /// Pass a userId to filter, or null to get ALL complaints (admin view).
  static Stream<List<Map<String, dynamic>>> complaintsStream(String? userId) {
    final controller = StreamController<List<Map<String, dynamic>>>();
    final boxFuture = _complaints;

    void emit() async {
      final box = await boxFuture;
      final list = box.values
          .map((e) => Map<String, dynamic>.from(e as Map))
          .where((m) => userId == null || m['userId'] == userId)
          .toList();
      list.sort(
          (a, b) => (b['createdAt'] ?? '').compareTo(a['createdAt'] ?? ''));
      controller.add(list);
    }

    boxFuture.then((box) {
      emit();
      box.watch().listen((_) => emit());
    });

    return controller.stream;
  }

  static Stream<List<Map<String, dynamic>>> allComplaintsStream() =>
      complaintsStream(null);

  // ---------- Hive: notices ----------
  static Future<Box> get _notices async {
    if (Hive.isBoxOpen(_noticesBox)) return Hive.box(_noticesBox);
    return Hive.openBox(_noticesBox);
  }

  static Future<void> addNotice(Map<String, dynamic> data) async {
    final box = await _notices;
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    await box.put(id, {...data, 'id': id});
  }

  static Stream<List<Map<String, dynamic>>> noticesStream() {
    final controller = StreamController<List<Map<String, dynamic>>>();
    final boxFuture = _notices;

    void emit() async {
      final box = await boxFuture;
      final list = box.values
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      list.sort(
          (a, b) => (b['createdAt'] ?? '').compareTo(a['createdAt'] ?? ''));
      controller.add(list);
    }

    boxFuture.then((box) {
      emit();
      box.watch().listen((_) => emit());
    });

    return controller.stream;
  }
}