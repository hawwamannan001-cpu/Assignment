import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/course.dart';
import '../providers/course_provider.dart';
import 'course_form_screen.dart';
import 'course_detail_screen.dart';

/// UI layer only. All data/state decisions now live in [CourseProvider].
/// This screen just renders whatever state the provider exposes and
/// forwards user actions (refresh, add, edit, delete, search) to it.
class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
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

  Map<String, dynamic> _getMeta(int index) => _meta[index % _meta.length];

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Kick off the initial load via the provider (repository decides
    // API vs cache depending on connectivity).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CourseProvider>().loadCourses();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _addCourse() async {
    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(builder: (_) => const CourseFormScreen()),
    );
    if (result == null) return;
    final provider = context.read<CourseProvider>();
    final success = await provider.addCourse(
      title: result['title']!,
      body: result['body']!,
    );
    if (!mounted) return;
    success
        ? _showSnackbar('Course added successfully!', Colors.green)
        : _showSnackbar(provider.errorMessage, Colors.red);
  }

  Future<void> _editCourse(Course course) async {
    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(builder: (_) => CourseFormScreen(course: course)),
    );
    if (result == null) return;
    final provider = context.read<CourseProvider>();
    final success = await provider.editCourse(
      course,
      title: result['title']!,
      body: result['body']!,
    );
    if (!mounted) return;
    success
        ? _showSnackbar('Course updated successfully!', Colors.blue)
        : _showSnackbar(provider.errorMessage, Colors.red);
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
    final provider = context.read<CourseProvider>();
    // Optimistic delete happens instantly inside the provider; this just
    // reports the final outcome.
    final success = await provider.deleteCourse(course);
    if (!mounted) return;
    success
        ? _showSnackbar('Course deleted.', Colors.orange)
        : _showSnackbar(provider.errorMessage, Colors.red);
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
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<CourseProvider>().loadCourses(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addCourse,
        backgroundColor: Colors.teal,
        icon: const Icon(Icons.add),
        label: const Text('Add Course'),
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Consumer<CourseProvider>(
            builder: (_, provider, __) =>
                provider.isFromCache ? _OfflineBanner(provider: provider) : const SizedBox.shrink(),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: TextField(
        controller: _searchController,
        onChanged: (q) => context.read<CourseProvider>().setSearchQuery(q),
        decoration: InputDecoration(
          hintText: 'Search courses...',
          prefixIcon: const Icon(Icons.search, color: Colors.teal),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    return Consumer<CourseProvider>(
      builder: (context, provider, _) {
        switch (provider.status) {
          case CourseViewStatus.initial:
          case CourseViewStatus.loading:
            return const Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                CircularProgressIndicator(color: Colors.teal),
                SizedBox(height: 16),
                Text('Loading courses…', style: TextStyle(color: Colors.grey)),
              ]),
            );

          case CourseViewStatus.error:
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 60),
                  const SizedBox(height: 16),
                  const Text('Something went wrong', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(provider.errorMessage, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: provider.loadCourses,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.teal,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  ),
                ]),
              ),
            );

          case CourseViewStatus.empty:
            return RefreshIndicator(
              onRefresh: provider.loadCourses,
              color: Colors.teal,
              child: ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(
                    child: Column(children: [
                      Icon(Icons.inbox_outlined, size: 60, color: Colors.grey),
                      SizedBox(height: 12),
                      Text('No courses found. Tap + to add one!',
                          style: TextStyle(color: Colors.grey)),
                    ]),
                  ),
                ],
              ),
            );

          case CourseViewStatus.loaded:
            final courses = provider.courses;
            if (courses.isEmpty) {
              // Search produced no matches.
              return RefreshIndicator(
                onRefresh: provider.loadCourses,
                color: Colors.teal,
                child: ListView(
                  children: const [
                    SizedBox(height: 120),
                    Center(
                      child: Text('No courses match your search.',
                          style: TextStyle(color: Colors.grey)),
                    ),
                  ],
                ),
              );
            }
            return RefreshIndicator(
              onRefresh: provider.loadCourses,
              color: Colors.teal,
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                itemCount: courses.length,
                itemBuilder: (context, index) {
                  final meta = _getMeta(index);
                  return _CourseCard(
                    course: courses[index],
                    meta: meta,
                    index: index,
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => CourseDetailScreen(course: courses[index]))),
                    onEdit: () => _editCourse(courses[index]),
                    onDelete: () => _deleteCourse(courses[index]),
                  );
                },
              ),
            );
        }
      },
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  final CourseProvider provider;
  const _OfflineBanner({required this.provider});

  @override
  Widget build(BuildContext context) {
    final sync = provider.lastSyncTime;
    final syncText = sync == null
        ? 'Showing offline data'
        : 'Offline — last synced ${_friendly(sync)}';
    return Container(
      width: double.infinity,
      color: Colors.orange.shade100,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.cloud_off, size: 16, color: Colors.deepOrange),
          const SizedBox(width: 8),
          Expanded(
            child: Text(syncText,
                style: const TextStyle(fontSize: 12, color: Colors.deepOrange, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  String _friendly(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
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
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.black54, fontSize: 13, height: 1.5),
                  ),
                  const SizedBox(height: 12),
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
