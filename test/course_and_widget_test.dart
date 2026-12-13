import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tugas_kuliah_app/models/course.dart';
import 'package:tugas_kuliah_app/models/task_item.dart';
import 'package:tugas_kuliah_app/repositories/study_repository.dart';
import 'package:tugas_kuliah_app/utils/theme_controller.dart';
import 'package:tugas_kuliah_app/viewmodels/course_viewmodel.dart';
import 'package:tugas_kuliah_app/viewmodels/task_viewmodel.dart';
import 'package:tugas_kuliah_app/viewmodels/view_state.dart';
import 'package:tugas_kuliah_app/views/screens/courses_screen.dart';
import 'package:tugas_kuliah_app/views/widgets/course_form_dialog.dart';
import 'package:tugas_kuliah_app/views/widgets/summary_bar.dart';

class _FakeCourseRepository implements StudyRepository {
  final List<Course> _courses = [];
  int _nextId = 1;
  int taskCountForCourse = 0;
  bool failReads = false;

  @override
  Future<List<Course>> getAllCourses() async {
    if (failReads) {
      throw StateError('Database mata kuliah tidak tersedia');
    }
    return List.of(_courses);
  }

  @override
  Future<Course?> getCourseById(int id) async {
    for (final c in _courses) {
      if (c.id == id) return c;
    }
    return null;
  }

  @override
  Future<int> createCourse(Course course) async {
    final duplicate = _courses.any((c) => c.code == course.code);
    if (duplicate) {
      throw Exception('UNIQUE constraint failed: courses.code');
    }
    final id = _nextId++;
    _courses.add(course.copyWith(id: id));
    return id;
  }

  @override
  Future<int> updateCourse(Course course) async {
    final index = _courses.indexWhere((c) => c.id == course.id);
    if (index < 0) return 0;
    _courses[index] = course;
    return 1;
  }

  @override
  Future<void> deleteCourse(int id) async {
    if (taskCountForCourse > 0) {
      throw CourseHasTasksException(courseId: id, taskCount: taskCountForCourse);
    }
    _courses.removeWhere((c) => c.id == id);
  }

  @override
  Future<int> countTasksByCourse(int courseId) async => taskCountForCourse;

  @override
  Future<List<TaskItem>> getAllTasks() async => [];

  @override
  Future<List<TaskItem>> getFilteredTasks({
    int? courseId,
    TaskStatus? status,
    String? searchQuery,
  }) async =>
      [];

  @override
  Future<TaskItem?> getTaskById(int id) async => null;

  @override
  Future<int> createTask(TaskItem task) async => 1;

  @override
  Future<int> updateTask(TaskItem task) async => 1;

  @override
  Future<int> deleteTask(int id) async => 1;
}

void main() {
  group('CourseViewModel & ThemeController', () {
    late _FakeCourseRepository repository;
    late CourseViewModel courseVm;

    setUp(() {
      repository = _FakeCourseRepository();
      courseVm = CourseViewModel(repository);
    });

    tearDown(() => courseVm.dispose());

    test('loadCourses dan saveCourse mengelola state empty ke loaded', () async {
      await courseVm.loadCourses();
      expect(courseVm.state, ViewState.empty);

      final error = await courseVm.saveCourse(
        code: 'trpl301',
        name: 'Pemrograman Bergerak',
        lecturer: 'Dosen Pengampu',
      );

      expect(error, isNull);
      expect(courseVm.state, ViewState.loaded);
      expect(courseVm.courses.single.code, 'TRPL301');
    });

    test('saveCourse menolak kode kosong dan kode duplikat', () async {
      final emptyErr = await courseVm.saveCourse(
        code: '  ',
        name: 'Basis Data',
        lecturer: '',
      );
      expect(emptyErr, 'Kode dan nama mata kuliah wajib diisi.');

      await courseVm.saveCourse(
        code: 'TRPL301',
        name: 'Pemrograman Bergerak',
        lecturer: '',
      );

      final dupErr = await courseVm.saveCourse(
        code: 'trpl301',
        name: 'Matkul Lain',
        lecturer: '',
      );
      expect(dupErr, 'Kode mata kuliah "TRPL301" sudah digunakan.');
    });

    test('deleteCourse mengembalikan pesan CourseHasTasksException', () async {
      await courseVm.saveCourse(
        code: 'TRPL301',
        name: 'Pemrograman Bergerak',
        lecturer: '',
      );
      repository.taskCountForCourse = 2;

      final error = await courseVm.deleteCourse(courseVm.courses.single.id!);
      expect(error, contains('masih memiliki 2 tugas terkait'));
    });

    test('saveCourse memperbarui data mata kuliah yang sudah ada', () async {
      await courseVm.saveCourse(
        code: 'TRPL301',
        name: 'Pemrograman Bergerak',
        lecturer: 'Dosen A',
      );

      final existing = courseVm.courses.single;
      final error = await courseVm.saveCourse(
        id: existing.id,
        code: 'trpl301',
        name: 'Pemrograman Perangkat Bergerak',
        lecturer: 'Dosen B',
        sks: 3,
      );

      expect(error, isNull);
      expect(courseVm.courses.single.name, 'Pemrograman Perangkat Bergerak');
      expect(courseVm.courses.single.lecturer, 'Dosen B');
      expect(courseVm.courses.single.sks, 3);
    });

    test('loadCourses menangani error database dan dapat dimuat ulang', () async {
      repository.failReads = true;

      await courseVm.loadCourses();
      expect(courseVm.state, ViewState.error);
      expect(courseVm.errorMessage, isNotNull);

      repository.failReads = false;
      await courseVm.loadCourses();
      expect(courseVm.state, ViewState.empty);
      expect(courseVm.errorMessage, isNull);
    });

    test('ThemeController menyimpan dan memuat tema dari SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({});
      final controller = ThemeController(ThemeMode.dark);

      controller.value = ThemeMode.light;
      await Future<void>.delayed(const Duration(milliseconds: 20));

      final reloaded = ThemeController(ThemeMode.dark);
      await reloaded.loadSavedTheme();

      expect(reloaded.value, ThemeMode.light);
    });
  });

  group('Widget Test Komponen UI', () {
    testWidgets('SummaryBar menampilkan hitungan dan merespons tap filter', (tester) async {
      TaskStatus? tappedStatus = TaskStatus.completed;
      bool overdueTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            backgroundColor: Colors.black,
            body: SummaryBar(
              summary: const TaskSummary(total: 8, active: 4, done: 3, overdue: 1),
              selectedStatus: null,
              overdueOnly: false,
              onSelectStatus: (status) => tappedStatus = status,
              onSelectOverdue: () => overdueTapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Semua'), findsOneWidget);
      expect(find.text('8'), findsOneWidget);
      expect(find.text('Berjalan'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.text('Tenggat Lewat'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('Selesai Dinilai'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);

      await tester.tap(find.text('Berjalan'));
      await tester.pump();
      expect(tappedStatus, TaskStatus.pending);

      await tester.tap(find.text('Tenggat Lewat'));
      await tester.pump();
      expect(overdueTapped, isTrue);
    });

    testWidgets('CoursesScreen menampilkan empty state saat mata kuliah kosong', (tester) async {
      final courseVm = CourseViewModel(_FakeCourseRepository());
      await courseVm.loadCourses();

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: courseVm,
          child: MaterialApp(
            home: Scaffold(
              backgroundColor: Colors.black,
              body: CoursesScreen(onEditCourse: (_) {}),
            ),
          ),
        ),
      );

      expect(
        find.text(
          'Belum ada mata kuliah.\nTekan Tambah Matkul untuk mendaftarkan kelas yang diampu.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('CourseFormDialog menampilkan pesan validasi saat field wajib kosong', (tester) async {
      final courseVm = CourseViewModel(_FakeCourseRepository());

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: courseVm,
          child: const MaterialApp(
            home: Scaffold(
              backgroundColor: Colors.black,
              body: CourseFormDialog(),
            ),
          ),
        ),
      );

      await tester.ensureVisible(find.text('Simpan'));
      await tester.tap(find.text('Simpan'));
      await tester.pump();

      expect(find.text('Wajib diisi'), findsAtLeastNWidgets(1));
    });
  });
}