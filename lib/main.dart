import 'package:assignment/Screens/register.dart';
import 'package:assignment/local/course_local_data_source.dart';
import 'package:assignment/providers/course_provider.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive for offline/local persistence before the app starts.
  await Hive.initFlutter();
  await CourseLocalDataSource.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Single shared CourseProvider for the whole app's course feature.
        ChangeNotifierProvider(create: (_) => CourseProvider()),
      ],
      child: MaterialApp(
        home: RegisterScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
