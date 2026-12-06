import 'package:flutter_test/flutter_test.dart';
import 'package:tugas_kuliah_app/models/course.dart';
import 'package:tugas_kuliah_app/models/task_item.dart';
import 'package:tugas_kuliah_app/repositories/study_repository.dart';
import 'package:tugas_kuliah_app/viewmodels/task_viewmodel.dart';
import 'package:tugas_kuliah_app/viewmodels/view_state.dart';

class FakeStudyRepository implements StudyRepository {
  final List<TaskItem> _tasks = [];
  int _nextId = 1;
  bool failReads = false;

  @override
  Future<List<TaskItem>> getAllTasks() async {
    if (failReads) {
      throw StateError('Database tidak tersedia');
    }
    return List.of(_tasks);
  }

  @override
  Future<List<TaskItem>> getFilteredTasks({
    int? courseId,
    TaskStatus? status,
    String? searchQuery,
  }) async {
    final tasks = await getAllTasks();
    final query = (searchQuery ?? '').trim().toLowerCase();

    return tasks.where((task) {
      return (courseId == null || task.courseId == courseId) &&
          (status == null || task.status == status) &&
          (query.isEmpty || task.title.toLowerCase().contains(query));
    }).toList();
  }

  @override
  Future<TaskItem?> getTaskById(int id) async {
    for (final task in _tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  @override
  Future<int> createTask(TaskItem task) async {
    final id = _nextId++;
    _tasks.add(task.copyWith(id: id));
    return id;
  }

  @override
  Future<int> updateTask(TaskItem task) async {
    final index = _tasks.indexWhere((item) => item.id == task.id);

    if (index < 0) return 0;

    _tasks[index] = task;
    return 1;
  }

  @override
  Future<int> deleteTask(int id) async {
    final before = _tasks.length;
    _tasks.removeWhere((task) => task.id == id);
    return before - _tasks.length;
  }

  @override
  Future<List<Course>> getAllCourses() async => [];

  @override
  Future<Course?> getCourseById(int id) async => null;

  @override
  Future<int> createCourse(Course course) async => throw UnimplementedError();

  @override
  Future<int> updateCourse(Course course) async => throw UnimplementedError();

  @override
  Future<void> deleteCourse(int id) async => throw UnimplementedError();

  @override
  Future<int> countTasksByCourse(int courseId) async =>
      _tasks.where((task) => task.courseId == courseId).length;
}

void main() {
  late FakeStudyRepository repository;
  late TaskViewModel vm;

  setUp(() {
    repository = FakeStudyRepository();
    vm = TaskViewModel(repository);
  });

  tearDown(() => vm.dispose());

  Future<String?> addTask(
    String title, {
    int courseId = 1,
    TaskStatus status = TaskStatus.pending,
    bool overdue = false,
  }) {
    return vm.saveTask(
      courseId: courseId,
      title: title,
      description: '',
      dueDate: DateTime.now().add(Duration(days: overdue ? -1 : 1)),
      status: status,
    );
  }

  test('Perubahan state saat memuat dan menambah tugas', () async {
    expect(vm.state, ViewState.initial);

    final loading = vm.loadTasks();
    expect(vm.state, ViewState.loading);

    await loading;
    expect(vm.state, ViewState.empty);

    expect(await addTask('Laporan Flutter'), isNull);
    expect(vm.state, ViewState.loaded);
    expect(vm.tasks.single.title, 'Laporan Flutter');
    expect(vm.summary.total, 1);
    expect(vm.summary.active, 1);
  });

  test('Validasi judul tugas kosong', () async {
    expect(await addTask('   '), 'Judul tugas wajib diisi.');

    expect(await repository.getAllTasks(), isEmpty);
  });

  test('Perubahan status dan ringkasan tugas', () async {
    await addTask('Tugas terlambat', overdue: true);

    expect(vm.summary.overdue, 1);

    expect(
      await vm.updateTaskStatus(vm.tasks.single, TaskStatus.completed),
      isNull,
    );

    expect(vm.tasks.single.status, TaskStatus.completed);
    expect(vm.summary.done, 1);
    expect(vm.summary.active, 0);
    expect(vm.summary.overdue, 0);
  });

  test('Filter, pencarian, dan reset filter', () async {
    await addTask('Laporan Flutter');
    await addTask('Laporan Basis Data', courseId: 2);
    await addTask('Kuis', status: TaskStatus.completed);

    await vm.setCourseFilter(1);
    await vm.setStatusFilter(TaskStatus.pending);
    await vm.setSearchQuery('flutter');

    expect(vm.tasks.single.title, 'Laporan Flutter');
    expect(vm.hasActiveFilters, isTrue);
    expect(vm.summary.total, 3);

    await vm.setSearchQuery('tidak ada');

    expect(vm.state, ViewState.empty);
    expect(vm.summary.total, 3);

    await vm.clearFilters();

    expect(vm.tasks.length, 3);
    expect(vm.hasActiveFilters, isFalse);
  });

  test('Mengedit dan menghapus tugas', () async {
    await addTask('Judul awal');

    final task = vm.tasks.single;

    expect(
      await vm.saveTask(
        id: task.id,
        courseId: 2,
        title: 'Judul baru',
        description: 'Catatan',
        dueDate: task.dueDate,
        status: TaskStatus.pending,
      ),
      isNull,
    );

    expect(vm.tasks.single.title, 'Judul baru');
    expect(vm.tasks.single.courseId, 2);

    expect(await vm.deleteTask(task.id!), isNull);
    expect(vm.state, ViewState.empty);
    expect(vm.summary.total, 0);
  });

  test('Menangani error dan memuat ulang data', () async {
    repository.failReads = true;

    await vm.loadTasks();

    expect(vm.state, ViewState.error);
    expect(vm.errorMessage, isNotNull);

    repository.failReads = false;

    await vm.loadTasks();

    expect(vm.state, ViewState.empty);
    expect(vm.errorMessage, isNull);
  });
}
