import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'repositories/auth_repository.dart';
import 'repositories/portal_repository.dart';
import 'repositories/study_repository.dart';
import 'utils/theme_controller.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/course_viewmodel.dart';
import 'viewmodels/portal_viewmodel.dart';
import 'viewmodels/task_viewmodel.dart';
import 'views/screens/splash_screen.dart';

final ThemeController themeModeNotifier = ThemeController(ThemeMode.dark);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await themeModeNotifier.loadSavedTheme();

  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWebNoWebWorker;
  } else if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  final repository = SqliteStudyRepository();
  final portalRepository = PortalRepository();
  final authRepository = SqliteAuthRepository();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthViewModel(authRepository)..restoreSession(),
        ),
        ChangeNotifierProvider(
          create: (_) => CourseViewModel(repository)..loadCourses(),
        ),
        ChangeNotifierProvider(
          create: (_) => TaskViewModel(repository)..loadTasks(),
        ),
        ChangeNotifierProvider(
          create: (_) => PortalViewModel(portalRepository),
        ),
      ],
      child: const TugasKuliahApp(),
    ),
  );
}

class TugasKuliahApp extends StatelessWidget {
  const TugasKuliahApp({super.key});

  ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    const accentColor = Color(0xFF38BDF8);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: accentColor,
        brightness: brightness,
        primary: isDark ? accentColor : const Color(0xFF0284C7),
      ),
      scaffoldBackgroundColor: Colors.transparent,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor:
            isDark ? const Color(0xFF161B22) : const Color(0xFF1E293B),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        contentTextStyle: const TextStyle(color: Colors.white70, fontSize: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(alpha: isDark ? 0.10 : 0.16),
        labelStyle: const TextStyle(color: Colors.white),
        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.65)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.32)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.32)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: accentColor, width: 1.5),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lightTheme = _buildTheme(Brightness.light);
    final darkTheme = _buildTheme(Brightness.dark);

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeModeNotifier,
      builder: (context, mode, _) {
        final activeTheme = mode == ThemeMode.dark ? darkTheme : lightTheme;
        return MaterialApp(
          title: 'Poliwangi Education Company',
          debugShowCheckedModeBanner: false,
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: mode,
          builder: (context, child) {
            return AnimatedTheme(
              data: activeTheme,
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeInOutCubic,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: const SplashScreen(),
        );
      },
    );
  }
}