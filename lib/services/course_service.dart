import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/course.dart';

class CourseService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com/posts';

  /// GET /posts — fetch all courses
  Future<List<Course>> fetchCourses() async {
    final response = await http.get(Uri.parse(_baseUrl));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      // Limit to first 20 for a manageable list
      return data.take(20).map((json) => Course.fromJson(json)).toList();
    } else {
      throw Exception('Failed to fetch courses (${response.statusCode})');
    }
  }

  /// POST /posts — create a new course
  Future<Course> createCourse({
    required String title,
    required String body,
  }) async {
    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({
        'title': title,
        'body': body,
        'userId': 1,
      }),
    );

    if (response.statusCode == 201) {
      return Course.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create course (${response.statusCode})');
    }
  }

  /// PUT /posts/:id — update an existing course
  Future<Course> updateCourse({
    required int id,
    required String title,
    required String body,
  }) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/$id'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({
        'id': id,
        'title': title,
        'body': body,
        'userId': 1,
      }),
    );

    if (response.statusCode == 200) {
      return Course.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update course (${response.statusCode})');
    }
  }

  /// DELETE /posts/:id — delete a course
  Future<void> deleteCourse(int id) async {
    final response = await http.delete(Uri.parse('$_baseUrl/$id'));

    if (response.statusCode != 200) {
      throw Exception('Failed to delete course (${response.statusCode})');
    }
  }
}