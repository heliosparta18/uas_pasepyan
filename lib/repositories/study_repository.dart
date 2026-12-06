import '../data/database_helper.dart';
import '../models/course.dart';
import '../models/task_item.dart';

/// Custom exception ketika mata kuliah yang masih memiliki tugas akan dihapus.
class CourseHasTasksException implements Exception {
  final int courseId;
  final int taskCount;
  final String message;

  CourseHasTasksException({
    required this.courseId,
    required this.taskCount,
    String? message,
  }) : message = message ??
            'Mata kuliah tidak dapat dihapus karena masih memiliki $taskCount tugas terkait.';

  @override
  String toString() => message;
}

/// Kontrak abstrak lapisan data agar ViewModel mudah diuji (mock/fake) pada unit test.
abstract class StudyRepository {
  // Courses
  Future<List<Course>> getAllCourses();
  Future<Course?> getCourseById(int id);
  Future<int> createCourse(Course course);
  Future<int> updateCourse(Course course);
  Future<void> deleteCourse(int id);
  Future<int> countTasksByCourse(int courseId);

  // Tasks
  Future<List<TaskItem>> getAllTasks();
  Future<List<TaskItem>> getFilteredTasks({
    int? courseId,
    TaskStatus? status,
    String? searchQuery,
  });
  Future<TaskItem?> getTaskById(int id);
  Future<int> createTask(TaskItem task);
  Future<int> updateTask(TaskItem task);
  Future<int> deleteTask(int id);
}

/// Implementasi konkret StudyRepository menggunakan SQLite melalui DatabaseHelper.
class SqliteStudyRepository implements StudyRepository {
  final DatabaseHelper _dbHelper;

  SqliteStudyRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  // ===========================================================================
  // COURSES
  // ===========================================================================

  @override
  Future<List<Course>> getAllCourses() {
    return _dbHelper.getAllCourses();
  }

  @override
  Future<Course?> getCourseById(int id) {
    return _dbHelper.getCourseById(id);
  }

  @override
  Future<int> createCourse(Course course) {
    return _dbHelper.insertCourse(course);
  }

  @override
  Future<int> updateCourse(Course course) {
    if (course.id == null) {
      throw ArgumentError('ID mata kuliah wajib ada saat memperbarui data.');
    }
    return _dbHelper.updateCourse(course);
  }

  @override
  Future<void> deleteCourse(int id) async {
    final taskCount = await _dbHelper.countTasksByCourse(id);
    if (taskCount > 0) {
      throw CourseHasTasksException(
        courseId: id,
        taskCount: taskCount,
      );
    }
    await _dbHelper.deleteCourse(id);
  }

  @override
  Future<int> countTasksByCourse(int courseId) {
    return _dbHelper.countTasksByCourse(courseId);
  }

  // ===========================================================================
  // TASKS
  // ===========================================================================

  @override
  Future<List<TaskItem>> getAllTasks() {
    return _dbHelper.getAllTasks();
  }

  @override
  Future<List<TaskItem>> getFilteredTasks({
    int? courseId,
    TaskStatus? status,
    String? searchQuery,
  }) {
    return _dbHelper.getFilteredTasks(
      courseId: courseId,
      status: status,
      searchQuery: searchQuery,
    );
  }

  @override
  Future<TaskItem?> getTaskById(int id) {
    return _dbHelper.getTaskById(id);
  }

  @override
  Future<int> createTask(TaskItem task) {
    return _dbHelper.insertTask(task);
  }

  @override
  Future<int> updateTask(TaskItem task) {
    if (task.id == null) {
      throw ArgumentError('ID tugas wajib ada saat memperbarui data.');
    }
    return _dbHelper.updateTask(task);
  }

  @override
  Future<int> deleteTask(int id) {
    return _dbHelper.deleteTask(id);
  }
}
