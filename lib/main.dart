import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'repositories/study_repository.dart';
import 'viewmodels/course_viewmodel.dart';
import 'viewmodels/task_viewmodel.dart';
import 'views/screens/courses_screen.dart';
import 'views/screens/tasks_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = SqliteStudyRepository();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => CourseViewModel(repository)..loadCourses(),
        ),
        ChangeNotifierProvider(
          create: (_) => TaskViewModel(repository)..loadTasks(),
        ),
      ],
      child: const TugasKuliahApp(),
    ),
  );
}

class TugasKuliahApp extends StatelessWidget {
  const TugasKuliahApp({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF0F5C4D);
    const backgroundColor = Color(0xFFF6F5F0);

    return MaterialApp(
      title: 'Pengelola Tugas Kuliah',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          primary: primaryColor,
          surface: backgroundColor,
        ),
        scaffoldBackgroundColor: backgroundColor,
        appBarTheme: const AppBarTheme(
          backgroundColor: backgroundColor,
          foregroundColor: Color(0xFF1A1D23),
          elevation: 0,
          scrolledUnderElevation: 0,
          titleTextStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A1D23),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFD5D2C8)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFD5D2C8)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: primaryColor, width: 1.5),
          ),
        ),
      ),
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          TasksScreen(
            onNavigateToCourses: () => setState(() => _currentIndex = 1),
          ),
          const CoursesScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment),
            label: 'Tugas',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Mata Kuliah',
          ),
        ],
      ),
    );
  }
}
