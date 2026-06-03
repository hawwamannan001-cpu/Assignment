import 'package:flutter/material.dart';
import '../models/course.dart';
import '../services/course_service.dart';
import 'course_form_screen.dart';
import 'course_detail_screen.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  final CourseService _service = CourseService();

  List<Course> _courses = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Fake course metadata to make it look realistic
  final List<Map<String, dynamic>> _meta = [
    {'code': 'CS-101', 'icon': Icons.computer, 'color': Color(0xFF6C63FF), 'instructor': 'Dr. Ahmed Khan', 'duration': '8 Weeks', 'students': '124'},
    {'code': 'CS-202', 'icon': Icons.phone_android, 'color': Color(0xFF00B894), 'instructor': 'Prof. Sara Ali', 'duration': '10 Weeks', 'students': '98'},
    {'code': 'SE-301', 'icon': Icons.settings_suggest, 'color': Color(0xFFE17055), 'instructor': 'Dr. Usman Malik', 'duration': '6 Weeks', 'students': '76'},
    {'code': 'IT-401', 'icon': Icons.storage, 'color': Color(0xFF0984E3), 'instructor': 'Prof. Nadia Iqbal', 'duration': '12 Weeks', 'students': '210'},
    {'code': 'CS-501', 'icon': Icons.security, 'color': Color(0xFFD63031), 'instructor': 'Dr. Bilal Raza', 'duration': '9 Weeks', 'students': '55'},
    {'code': 'SE-201', 'icon': Icons.code, 'color': Color(0xFFA29BFE), 'instructor': 'Prof. Hira Baig', 'duration': '7 Weeks', 'students': '88'},
    {'code': 'IT-301', 'icon': Icons.network_wifi, 'color': Color(0xFF00CEC9), 'instructor': 'Dr. Tariq Saeed', 'duration': '8 Weeks', 'students': '64'},
    {'code': 'CS-601', 'icon': Icons.psychology, 'color': Color(0xFFFDAB4D), 'instructor': 'Prof. Amna Shah', 'duration': '11 Weeks', 'students': '142'},
  ];

  Map<String, dynamic> _getMeta(int index) {
    return _meta[index % _meta.length];
  }

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    setState(() { _isLoading = true; _errorMessage = null; });
    try {
      final courses = await _service.fetchCourses();
      setState(() => _courses = courses);
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _addCourse() async {
    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(builder: (_) => const CourseFormScreen()),
    );
    if (result == null) return;
    setState(() => _isLoading = true);
    try {
      final newCourse = await _service.createCourse(
        title: result['title']!,
        body: result['body']!,
      );
      final localCourse = newCourse.copyWith(
        id: (_courses.isEmpty ? 1 : _courses.map((c) => c.id).reduce((a, b) => a > b ? a : b)) + 1,
      );
      setState(() => _courses.insert(0, localCourse));
      _showSnackbar('Course added successfully!', Colors.green);
    } catch (e) {
      _showSnackbar('Error: $e', Colors.red);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _editCourse(Course course) async {
    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(builder: (_) => CourseFormScreen(course: course)),
    );
    if (result == null) return;
    setState(() => _isLoading = true);
    try {
      final updated = await _service.updateCourse(
        id: course.id,
        title: result['title']!,
        body: result['body']!,
      );
      setState(() {
        final idx = _courses.indexWhere((c) => c.id == course.id);
        if (idx != -1) _courses[idx] = updated;
      });
      _showSnackbar('Course updated successfully!', Colors.blue);
    } catch (e) {
      _showSnackbar('Error: $e', Colors.red);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteCourse(Course course) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Course'),
        content: Text('Are you sure you want to delete "${course.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _isLoading = true);
    try {
      await _service.deleteCourse(course.id);
      setState(() => _courses.removeWhere((c) => c.id == course.id));
      _showSnackbar('Course deleted.', Colors.orange);
    } catch (e) {
      _showSnackbar('Error: $e', Colors.red);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnackbar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      appBar: AppBar(
        title: const Text('My Courses',
            style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
        centerTitle: true,
        backgroundColor: Colors.teal,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadCourses),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addCourse,
        backgroundColor: Colors.teal,
        icon: const Icon(Icons.add),
        label: const Text('Add Course'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          CircularProgressIndicator(color: Colors.teal),
          SizedBox(height: 16),
          Text('Loading courses…', style: TextStyle(color: Colors.grey)),
        ]),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 60),
            const SizedBox(height: 16),
            const Text('Something went wrong', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(_errorMessage!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadCourses,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.teal,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            ),
          ]),
        ),
      );
    }

    if (_courses.isEmpty) {
      return const Center(child: Text('No courses found. Tap + to add one!',
          style: TextStyle(color: Colors.grey)));
    }

    return RefreshIndicator(
      onRefresh: _loadCourses,
      color: Colors.teal,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        itemCount: _courses.length,
        itemBuilder: (context, index) {
          final meta = _getMeta(index);
          return _CourseCard(
            course: _courses[index],
            meta: meta,
            index: index,
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => CourseDetailScreen(course: _courses[index]))),
            onEdit: () => _editCourse(_courses[index]),
            onDelete: () => _deleteCourse(_courses[index]),
          );
        },
      ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  final Course course;
  final Map<String, dynamic> meta;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CourseCard({
    required this.course,
    required this.meta,
    required this.index,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = meta['color'] as Color;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Top color banner ──────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(meta['icon'] as IconData, color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          meta['code'] as String,
                          style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _capitalize(course.title),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: Colors.white),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    onSelected: (value) {
                      if (value == 'edit') onEdit();
                      if (value == 'delete') onDelete();
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(children: [
                          Icon(Icons.edit, color: Colors.blue, size: 20),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ]),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(children: [
                          Icon(Icons.delete, color: Colors.red, size: 20),
                          SizedBox(width: 8),
                          Text('Delete'),
                        ]),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ── Bottom info section ───────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Description
                  Text(
                    course.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.black54, fontSize: 13, height: 1.5),
                  ),
                  const SizedBox(height: 12),
                  // Meta row
                  Row(
                    children: [
                      _MetaChip(icon: Icons.person_outline, label: meta['instructor'] as String, color: color),
                      const SizedBox(width: 8),
                      _MetaChip(icon: Icons.schedule, label: meta['duration'] as String, color: color),
                      const SizedBox(width: 8),
                      _MetaChip(icon: Icons.people_outline, label: meta['students'] as String, color: color),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _MetaChip({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
            Flexible(
              child: Text(label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}