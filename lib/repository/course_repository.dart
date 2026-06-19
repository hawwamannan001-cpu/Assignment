import '../core/connectivity_service.dart';
import '../local/course_local_data_source.dart';
import '../models/course.dart';
import '../services/course_service.dart';

/// Simple wrapper so callers know whether the data they got back came
/// from the network or from the offline cache (useful for showing a
/// "Showing offline data" banner in the UI).
class CourseFetchResult {
  final List<Course> courses;
  final bool fromCache;
  final DateTime? lastSyncTime;

  CourseFetchResult({
    required this.courses,
    required this.fromCache,
    this.lastSyncTime,
  });
}

/// The single source of truth for course data.
///
/// Responsibilities:
/// - Decide whether to call the API or read from local storage
/// - Keep the local cache in sync after every successful API call
/// - Provide a consistent API to the state management layer regardless
///   of whether the device is online or offline
///
/// UI -> State Management -> [CourseRepository] -> CourseService (API) -> CourseLocalDataSource (Hive)
class CourseRepository {
  final CourseService _apiService;
  final CourseLocalDataSource _localDataSource;
  final ConnectivityService _connectivityService;

  CourseRepository({
    CourseService? apiService,
    CourseLocalDataSource? localDataSource,
    ConnectivityService? connectivityService,
  })  : _apiService = apiService ?? CourseService(),
        _localDataSource = localDataSource ?? CourseLocalDataSource(),
        _connectivityService = connectivityService ?? ConnectivityService();

  /// Fetches courses. Tries the network first (so the user always sees the
  /// freshest data when possible); if the device is offline or the request
  /// fails, it falls back to whatever is cached locally.
  Future<CourseFetchResult> getCourses() async {
    final bool online = await _connectivityService.isOnline;

    if (online) {
      try {
        final courses = await _apiService.fetchCourses();
        await _localDataSource.cacheCourses(courses);
        return CourseFetchResult(courses: courses, fromCache: false);
      } catch (_) {
        // API failed even though connectivity looked fine (e.g. server
        // error) — gracefully degrade to cached data instead of crashing.
        return _readFromCache();
      }
    }

    return _readFromCache();
  }

  CourseFetchResult _readFromCache() {
    final cached = _localDataSource.getCachedCourses();
    return CourseFetchResult(
      courses: cached,
      fromCache: true,
      lastSyncTime: _localDataSource.getLastSyncTime(),
    );
  }

  /// Creates a course via the API. Throws on failure so the caller
  /// (provider) can roll back any optimistic UI change it already applied.
  Future<Course> createCourse({
    required String title,
    required String body,
  }) async {
    return _apiService.createCourse(title: title, body: body);
  }

  Future<Course> updateCourse({
    required int id,
    required String title,
    required String body,
  }) async {
    return _apiService.updateCourse(id: id, title: title, body: body);
  }

  Future<void> deleteCourse(int id) async {
    await _apiService.deleteCourse(id);
  }

  /// Persists the given list as-is — used right after an optimistic update
  /// so the cache reflects the latest local state even before the network
  /// call resolves.
  Future<void> persistLocalSnapshot(List<Course> courses) =>
      _localDataSource.saveAll(courses);

  Future<bool> get isOnline => _connectivityService.isOnline;
}
