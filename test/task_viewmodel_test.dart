import 'package:flutter_test/flutter_test.dart';
import 'package:tugas_kuliah_app/models/course.dart';
import 'package:tugas_kuliah_app/models/task_item.dart';
import 'package:tugas_kuliah_app/repositories/study_repository.dart';
import 'package:tugas_kuliah_app/viewmodels/task_viewmodel.dart';
import 'package:tugas_kuliah_app/viewmodels/view_state.dart';

class _FakeStudyRepository implements StudyRepository {
  final List<Course> _courses = [
    Course(
      id: 1,
      code: 'IF301',
      name: 'Pemrograman Perangkat Bergerak',
      lecturer: 'Dosen Pengampu',
      createdAt: DateTime(2026, 1, 1),
    ),
  ];
  final List<TaskItem> _tasks = [];
  int _nextTaskId = 1;

  @override
  Future<int> addCourse(Course course) async => 1;

  @override
  Future<void> deleteCourse(int courseId) async {}

  @override
  Future<List<Course>> getCourses() async => List.unmodifiable(_courses);

  @override
  Future<void> updateCourse(Course course) async {}

  @override
  Future<int> addTask(TaskItem task) async {
    final course = _courses.firstWhere((c) => c.id == task.courseId);
    final created = task.copyWith(
      id: _nextTaskId++,
      courseCode: course.code,
      courseName: course.name,
    );
    _tasks.add(created);
    return created.id!;
  }

  @override
  Future<void> deleteTask(int taskId) async {
    _tasks.removeWhere((t) => t.id == taskId);
  }

  @override
  Future<List<TaskItem>> getTasks({
    int? courseId,
    TaskStatus? status,
    String? searchQuery,
  }) async {
    return _tasks.where((t) {
      if (courseId != null && t.courseId != courseId) return false;
      if (status != null && t.status != status) return false;
      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        final q = searchQuery.trim().toLowerCase();
        if (!t.title.toLowerCase().contains(q)) return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<void> updateTask(TaskItem task) async {
    final idx = _tasks.indexWhere((t) => t.id == task.id);
    if (idx != -1) {
      _tasks[idx] = task;
    }
  }
}

void main() {
  group('Aturan bisnis TaskItem.isOverdue', () {
    final referenceNow = DateTime(2026, 6, 10, 12, 0);

    test('Tugas belum selesai dengan tenggat lewat dianggap terlambat', () {
      final overdueTask = TaskItem(
        id: 1,
        courseId: 1,
        title: 'Laporan Praktikum',
        dueDate: DateTime(2026, 6, 9, 23, 59),
        status: TaskStatus.todo,
        createdAt: DateTime(2026, 6, 1),
      );

      expect(overdueTask.isOverdue(referenceNow), isTrue);
    });

    test('Tugas selesai tidak dianggap terlambat walau tenggat sudah lewat', () {
      final doneTask = TaskItem(
        id: 2,
        courseId: 1,
        title: 'Tugas Ringkasan',
        dueDate: DateTime(2026, 6, 9, 23, 59),
        status: TaskStatus.done,
        createdAt: DateTime(2026, 6, 1),
      );

      expect(doneTask.isOverdue(referenceNow), isFalse);
    });

    test('Tugas dengan tenggat di masa depan tidak dianggap terlambat', () {
      final upcomingTask = TaskItem(
        id: 3,
        courseId: 1,
        title: 'Presentasi Akhir',
        dueDate: DateTime(2026, 6, 12, 10, 0),
        status: TaskStatus.inProgress,
        createdAt: DateTime(2026, 6, 1),
      );

      expect(upcomingTask.isOverdue(referenceNow), isFalse);
    });
  });

  group('Perubahan state TaskViewModel dengan penyimpanan', () {
    test('Menambah dan mengubah status tugas memperbarui daftar dan ringkasan',
        () async {
      final repo = _FakeStudyRepository();
      final vm = TaskViewModel(repo);

      await vm.loadTasks();
      expect(vm.state, ViewState.empty);
      expect(vm.summary.total, 0);

      final saveError = await vm.saveTask(
        courseId: 1,
        title: 'Implementasi SQLite',
        description: 'Buat tabel courses dan tasks',
        dueDate: DateTime(2026, 12, 20, 23, 59),
        status: TaskStatus.todo,
      );

      expect(saveError, isNull);
      expect(vm.state, ViewState.loaded);
      expect(vm.tasks.length, 1);
      expect(vm.summary.total, 1);
      expect(vm.summary.active, 1);
      expect(vm.summary.done, 0);

      await vm.updateTaskStatus(vm.tasks.first, TaskStatus.done);
      expect(vm.tasks.first.status, TaskStatus.done);
      expect(vm.summary.done, 1);
      expect(vm.summary.active, 0);
    });
  });
}
