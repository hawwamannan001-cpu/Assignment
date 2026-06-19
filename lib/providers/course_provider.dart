import 'package:flutter/foundation.dart';
import '../models/course.dart';
import '../repository/course_repository.dart';

/// The explicit states the UI can be in. Replaces the old
/// "isLoading / errorMessage" boolean-soup approach with something the
/// UI can switch on directly.
enum CourseViewStatus { initial, loading, loaded, empty, error }

/// State management layer (Provider / ChangeNotifier).
///
/// This is the ONLY class the UI talks to. It owns UI-relevant state
/// (status, error message, the current course list, search query, offline
/// banner flag) and delegates all data decisions to [CourseRepository].
///
/// UI -> [CourseProvider] -> CourseRepository -> CourseService / Local DB
class CourseProvider extends ChangeNotifier {
  final CourseRepository _repository;

  CourseProvider({CourseRepository? repository})
      : _repository = repository ?? CourseRepository();

  CourseViewStatus _status = CourseViewStatus.initial;
  List<Course> _courses = [];
  String _errorMessage = '';
  bool _isFromCache = false;
  DateTime? _lastSyncTime;
  String _searchQuery = '';
  bool _isMutating = false; // true during add/edit/delete network calls

  CourseViewStatus get status => _status;
  String get errorMessage => _errorMessage;
  bool get isFromCache => _isFromCache;
  DateTime? get lastSyncTime => _lastSyncTime;
  bool get isMutating => _isMutating;
  String get searchQuery => _searchQuery;

  /// Filtered view used by the UI; keeps search logic out of the widgets.
  List<Course> get courses {
    if (_searchQuery.trim().isEmpty) return _courses;
    final q = _searchQuery.toLowerCase();
    return _courses
        .where((c) =>
            c.title.toLowerCase().contains(q) ||
            c.body.toLowerCase().contains(q))
        .toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Initial load + pull-to-refresh both call this.
  Future<void> loadCourses() async {
    _status = CourseViewStatus.loading;
    notifyListeners();

    try {
      final result = await _repository.getCourses();
      _courses = result.courses;
      _isFromCache = result.fromCache;
      _lastSyncTime = result.lastSyncTime;
      _status = _courses.isEmpty
          ? CourseViewStatus.empty
          : CourseViewStatus.loaded;
    } catch (e) {
      _status = CourseViewStatus.error;
      _errorMessage = e.toString();
    }
    notifyListeners();
  }

  /// Optimistic create: the new course appears in the list immediately.
  /// If the API call fails, the course is removed again (rollback) and an
  /// error is surfaced — the UI never has to "wait" for the network.
  Future<bool> addCourse({required String title, required String body}) async {
    final tempId = _courses.isEmpty
        ? 1
        : (_courses.map((c) => c.id).reduce((a, b) => a > b ? a : b) + 1);
    final optimisticCourse =
        Course(id: tempId, title: title, body: body, userId: 1);

    _courses = [optimisticCourse, ..._courses];
    _status = CourseViewStatus.loaded;
    _isMutating = true;
    notifyListeners();

    try {
      final created = await _repository.createCourse(title: title, body: body);
      // Replace the optimistic placeholder with the real server-returned
      // course (e.g. JSONPlaceholder always returns id 101) before caching.
      _courses = _courses
          .map((c) => c.id == tempId ? created.copyWith(id: tempId) : c)
          .toList();
      await _repository.persistLocalSnapshot(_courses);
      _isMutating = false;
      notifyListeners();
      return true;
    } catch (e) {
      // Rollback
      _courses = _courses.where((c) => c.id != tempId).toList();
      _errorMessage = 'Failed to add course: $e';
      _isMutating = false;
      _status = _courses.isEmpty
          ? CourseViewStatus.empty
          : CourseViewStatus.loaded;
      notifyListeners();
      return false;
    }
  }

  /// Optimistic update: UI reflects the edit instantly; rolled back to the
  /// previous values if the API call fails.
  Future<bool> editCourse(Course original,
      {required String title, required String body}) async {
    final previousList = List<Course>.from(_courses);
    final updatedLocally = original.copyWith(title: title, body: body);

    _courses = _courses
        .map((c) => c.id == original.id ? updatedLocally : c)
        .toList();
    _isMutating = true;
    notifyListeners();

    try {
      await _repository.updateCourse(id: original.id, title: title, body: body);
      await _repository.persistLocalSnapshot(_courses);
      _isMutating = false;
      notifyListeners();
      return true;
    } catch (e) {
      _courses = previousList; // Rollback
      _errorMessage = 'Failed to update course: $e';
      _isMutating = false;
      notifyListeners();
      return false;
    }
  }

  /// Optimistic delete: the course disappears immediately; restored to its
  /// original position if the API call fails.
  Future<bool> deleteCourse(Course course) async {
    final previousList = List<Course>.from(_courses);

    _courses = _courses.where((c) => c.id != course.id).toList();
    _isMutating = true;
    _status =
        _courses.isEmpty ? CourseViewStatus.empty : CourseViewStatus.loaded;
    notifyListeners();

    try {
      await _repository.deleteCourse(course.id);
      await _repository.persistLocalSnapshot(_courses);
      _isMutating = false;
      notifyListeners();
      return true;
    } catch (e) {
      // Rollback — restore the course to its original position
      _courses = previousList;
      _errorMessage = 'Failed to delete course: $e';
      _isMutating = false;
      _status = CourseViewStatus.loaded;
      notifyListeners();
      return false;
    }
  }
}
