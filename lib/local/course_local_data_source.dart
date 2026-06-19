import 'package:hive_flutter/hive_flutter.dart';
import '../models/course.dart';

/// Handles ALL interaction with the local Hive database.
///
/// This class knows nothing about the network or about UI state — it only
/// knows how to read/write courses to disk. The [CourseRepository] is the
/// only class that talks to this data source, keeping with the
/// UI -> State Management -> Repository -> API Service -> Local Database
/// flow required by the assignment.
class CourseLocalDataSource {
  static const String boxName = 'courses_box';
  static const String _coursesKey = 'cached_courses';
  static const String _lastSyncKey = 'last_sync_at';

  /// Must be called once before the app starts using this data source
  /// (done in main.dart via Hive.initFlutter()).
  static Future<void> init() async {
    if (!Hive.isBoxOpen(boxName)) {
      await Hive.openBox(boxName);
    }
  }

  Box get _box => Hive.box(boxName);

  /// Persists the full list of courses, overwriting whatever was cached
  /// before. Called by the repository right after a successful API fetch.
  Future<void> cacheCourses(List<Course> courses) async {
    final List<Map<String, dynamic>> raw =
        courses.map((c) => c.toJson()).toList();
    await _box.put(_coursesKey, raw);
    await _box.put(_lastSyncKey, DateTime.now().toIso8601String());
  }

  /// Reads whatever is currently cached on disk. Returns an empty list
  /// if nothing has been cached yet (e.g. first launch, offline).
  List<Course> getCachedCourses() {
    final dynamic raw = _box.get(_coursesKey);
    if (raw == null) return [];
    final List<dynamic> list = raw as List<dynamic>;
    return list
        .map((e) => Course.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  DateTime? getLastSyncTime() {
    final String? iso = _box.get(_lastSyncKey) as String?;
    if (iso == null) return null;
    return DateTime.tryParse(iso);
  }

  /// Used for optimistic create/update/delete so the cache always reflects
  /// the latest known state, even before/without a successful sync.
  Future<void> saveAll(List<Course> courses) => cacheCourses(courses);

  Future<void> clear() async {
    await _box.delete(_coursesKey);
    await _box.delete(_lastSyncKey);
  }
}
