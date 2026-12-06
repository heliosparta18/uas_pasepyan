import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/course.dart';
import '../models/task_item.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static const _dbName = 'tugas_kuliah.db';
  static const _dbVersion = 1;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, _dbName);

    return openDatabase(
      fullPath,
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE courses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        code TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        lecturer TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        course_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        due_date TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'todo',
        created_at TEXT NOT NULL,
        FOREIGN KEY (course_id) REFERENCES courses (id) ON DELETE RESTRICT
      )
    ''');
  }

  // --- Query Mata Kuliah (courses) ---

  Future<List<Course>> getAllCourses() async {
    final db = await database;
    final rows = await db.query('courses', orderBy: 'name COLLATE NOCASE ASC');
    return rows.map(Course.fromMap).toList();
  }

  Future<int> insertCourse(Course course) async {
    final db = await database;
    return db.insert('courses', course.toMap());
  }

  Future<int> updateCourse(Course course) async {
    final db = await database;
    return db.update(
      'courses',
      course.toMap(),
      where: 'id = ?',
      whereArgs: [course.id],
    );
  }

  Future<int> countTasksByCourse(int courseId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM tasks WHERE course_id = ?',
      [courseId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> deleteCourse(int id) async {
    final db = await database;
    return db.delete('courses', where: 'id = ?', whereArgs: [id]);
  }

  // --- Query Tugas (tasks) ---

  Future<List<TaskItem>> getTasks({
    int? courseId,
    TaskStatus? status,
    String? searchQuery,
  }) async {
    final db = await database;
    final whereParts = <String>[];
    final whereArgs = <Object?>[];

    if (courseId != null) {
      whereParts.add('t.course_id = ?');
      whereArgs.add(courseId);
    }
    if (status != null) {
      whereParts.add('t.status = ?');
      whereArgs.add(status.dbValue);
    }
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final keyword = '%${searchQuery.trim()}%';
      whereParts.add(
        '(t.title LIKE ? OR t.description LIKE ? OR c.name LIKE ? OR c.code LIKE ?)',
      );
      whereArgs.addAll([keyword, keyword, keyword, keyword]);
    }

    final whereClause =
        whereParts.isEmpty ? '' : 'WHERE ${whereParts.join(' AND ')}';

    final rows = await db.rawQuery('''
      SELECT
        t.id,
        t.course_id,
        c.name AS course_name,
        c.code AS course_code,
        t.title,
        t.description,
        t.due_date,
        t.status,
        t.created_at
      FROM tasks t
      INNER JOIN courses c ON c.id = t.course_id
      $whereClause
      ORDER BY
        CASE WHEN t.status = 'done' THEN 1 ELSE 0 END ASC,
        t.due_date ASC
    ''', whereArgs);

    return rows.map(TaskItem.fromMap).toList();
  }

  Future<int> insertTask(TaskItem task) async {
    final db = await database;
    return db.insert('tasks', task.toMap());
  }

  Future<int> updateTask(TaskItem task) async {
    final db = await database;
    return db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<int> deleteTask(int id) async {
    final db = await database;
    return db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }
}
