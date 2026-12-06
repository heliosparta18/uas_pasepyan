import '../data/database_helper.dart';
import '../models/course.dart';
import '../models/task_item.dart';

class CourseHasTasksException implements Exception {
  final int taskCount;
  CourseHasTasksException(this.taskCount);

  @override
  String toString() =>
      'Mata kuliah tidak dapat dihapus karena masih memiliki $taskCount tugas terkait.';
}

abstract class StudyRepository {
  Future<List<Course>> getCourses();
  Future<int> addCourse(Course course);
  Future<void> updateCourse(Course course);
  Future<void> deleteCourse(int courseId);

  Future<List<TaskItem>> getTasks({
    int? courseId,
    TaskStatus? status,
    String? searchQuery,
  });
  Future<int> addTask(TaskItem task);
  Future<void> updateTask(TaskItem task);
  Future<void> deleteTask(int taskId);
}

class SqliteStudyRepository implements StudyRepository {
  final DatabaseHelper _dbHelper;

  SqliteStudyRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  @override
  Future<List<Course>> getCourses() => _dbHelper.getAllCourses();

  @override
  Future<int> addCourse(Course course) => _dbHelper.insertCourse(course);

  @override
  Future<void> updateCourse(Course course) async {
    await _dbHelper.updateCourse(course);
  }

  @override
  Future<void> deleteCourse(int courseId) async {
    final relatedCount = await _dbHelper.countTasksByCourse(courseId);
    if (relatedCount > 0) {
      throw CourseHasTasksException(relatedCount);
    }
    await _dbHelper.deleteCourse(courseId);
  }

  @override
  Future<List<TaskItem>> getTasks({
    int? courseId,
    TaskStatus? status,
    String? searchQuery,
  }) {
    return _dbHelper.getTasks(
      courseId: courseId,
      status: status,
      searchQuery: searchQuery,
    );
  }

  @override
  Future<int> addTask(TaskItem task) => _dbHelper.insertTask(task);

  @override
  Future<void> updateTask(TaskItem task) async {
    await _dbHelper.updateTask(task);
  }

  @override
  Future<void> deleteTask(int taskId) async {
    await _dbHelper.deleteTask(taskId);
  }
}
