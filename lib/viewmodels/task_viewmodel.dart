import 'package:flutter/foundation.dart';

import '../models/task_item.dart';
import '../repositories/study_repository.dart';
import 'view_state.dart';

class TaskSummary {
  final int total;
  final int active;
  final int done;
  final int overdue;

  const TaskSummary({
    required this.total,
    required this.active,
    required this.done,
    required this.overdue,
  });
}

class TaskViewModel extends ChangeNotifier {
  final StudyRepository _repository;

  TaskViewModel(this._repository);

  ViewState _state = ViewState.initial;
  List<TaskItem> _tasks = [];
  List<TaskItem> _allTasks = [];
  String? _errorMessage;

  int? _selectedCourseId;
  TaskStatus? _selectedStatus;
  String _searchQuery = '';
  int _loadRequest = 0;
  bool _disposed = false;

  ViewState get state => _state;
  List<TaskItem> get tasks => List.unmodifiable(_tasks);
  String? get errorMessage => _errorMessage;

  int? get selectedCourseId => _selectedCourseId;
  TaskStatus? get selectedStatus => _selectedStatus;
  String get searchQuery => _searchQuery;

  bool get hasActiveFilters =>
      _selectedCourseId != null ||
      _selectedStatus != null ||
      _searchQuery.trim().isNotEmpty;

  TaskSummary get summary {
    final now = DateTime.now();
    var done = 0;
    var overdue = 0;

    for (final task in _allTasks) {
      if (task.status == TaskStatus.completed) {
        done++;
      } else if (task.isOverdue(now)) {
        overdue++;
      }
    }

    return TaskSummary(
      total: _allTasks.length,
      active: _allTasks.length - done,
      done: done,
      overdue: overdue,
    );
  }

  Future<void> loadTasks() async {
    if (_disposed) return;

    final request = ++_loadRequest;
    _state = ViewState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.getAllTasks(),
        _repository.getFilteredTasks(
          courseId: _selectedCourseId,
          status: _selectedStatus,
          searchQuery: _searchQuery,
        ),
      ]);

      if (_disposed || request != _loadRequest) return;

      _allTasks = results[0];
      _tasks = results[1];
      _state = _tasks.isEmpty ? ViewState.empty : ViewState.loaded;
    } catch (e) {
      if (_disposed || request != _loadRequest) return;

      _errorMessage = 'Gagal memuat daftar tugas: $e';
      _state = ViewState.error;
    }

    notifyListeners();
  }

  Future<void> setCourseFilter(int? courseId) async {
    _selectedCourseId = courseId;
    await loadTasks();
  }

  Future<void> setStatusFilter(TaskStatus? status) async {
    _selectedStatus = status;
    await loadTasks();
  }

  Future<void> setSearchQuery(String query) async {
    _searchQuery = query.trim();
    await loadTasks();
  }

  Future<void> clearFilters() async {
    _selectedCourseId = null;
    _selectedStatus = null;
    _searchQuery = '';

    await loadTasks();
  }

  Future<String?> saveTask({
    int? id,
    required int courseId,
    required String title,
    required String description,
    required DateTime dueDate,
    required TaskStatus status,
    TaskType taskType = TaskType.tugasMandiri,
    double weightPercent = 10.0,
    int gradedCount = 0,
    int totalStudents = 30,
  }) async {
    final trimmedTitle = title.trim();

    if (trimmedTitle.isEmpty) {
      return 'Judul tugas wajib diisi.';
    }

    try {
      if (id == null) {
        await _repository.createTask(
          TaskItem(
            courseId: courseId,
            title: trimmedTitle,
            description: description.trim(),
            dueDate: dueDate,
            status: status,
            taskType: taskType,
            weightPercent: weightPercent,
            gradedCount: gradedCount,
            totalStudents: totalStudents,
            createdAt: DateTime.now(),
          ),
        );
      } else {
        final existing = await _repository.getTaskById(id);

        if (existing == null) {
          return 'Tugas tidak ditemukan.';
        }

        final updated = await _repository.updateTask(
          existing.copyWith(
            courseId: courseId,
            title: trimmedTitle,
            description: description.trim(),
            dueDate: dueDate,
            status: status,
            taskType: taskType,
            weightPercent: weightPercent,
            gradedCount: gradedCount,
            totalStudents: totalStudents,
          ),
        );

        if (updated == 0) {
          return 'Tugas tidak ditemukan.';
        }
      }

      await loadTasks();
      return null;
    } catch (e) {
      return 'Gagal menyimpan tugas: $e';
    }
  }

  Future<String?> updateTaskStatus(TaskItem task, TaskStatus newStatus) async {
    try {
      final id = task.id;

      if (id == null) {
        return 'ID tugas tidak ditemukan.';
      }

      final existing = await _repository.getTaskById(id);

      if (existing == null) {
        return 'Tugas tidak ditemukan.';
      }

      final updated = await _repository.updateTask(
        existing.copyWith(status: newStatus),
      );

      if (updated == 0) {
        return 'Tugas tidak ditemukan.';
      }

      await loadTasks();
      return null;
    } catch (e) {
      return 'Gagal memperbarui status tugas: $e';
    }
  }

  Future<String?> deleteTask(int taskId) async {
    try {
      final deleted = await _repository.deleteTask(taskId);

      if (deleted == 0) {
        return 'Tugas tidak ditemukan.';
      }

      await loadTasks();
      return null;
    } catch (e) {
      return 'Gagal menghapus tugas: $e';
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
