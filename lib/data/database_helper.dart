import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/course.dart';
import '../models/task_item.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static Database? _database;

  static const String _databaseName = 'tugas_kuliah_offline.db';
  static const int _databaseVersion = 2;

  static const String tableCourses = 'courses';
  static const String tableTasks = 'tasks';

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    return openDatabase(
      path,
      version: _databaseVersion,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Mengaktifkan pengecekan foreign key setiap kali koneksi database dibuka
  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        "ALTER TABLE $tableCourses ADD COLUMN class_name TEXT NOT NULL DEFAULT ''",
      );
      await db.execute(
        'ALTER TABLE $tableCourses ADD COLUMN sks INTEGER NOT NULL DEFAULT 2',
      );
      await db.execute(
        "ALTER TABLE $tableTasks ADD COLUMN task_type TEXT NOT NULL DEFAULT 'tugas'",
      );
      await db.execute(
        'ALTER TABLE $tableTasks ADD COLUMN weight_percent INTEGER NOT NULL DEFAULT 10',
      );
      await db.execute(
        'ALTER TABLE $tableTasks ADD COLUMN graded_count INTEGER NOT NULL DEFAULT 0',
      );
      await db.execute(
        'ALTER TABLE $tableTasks ADD COLUMN total_students INTEGER NOT NULL DEFAULT 30',
      );
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableCourses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        code TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        lecturer TEXT NOT NULL,
        class_name TEXT NOT NULL DEFAULT '',
        sks INTEGER NOT NULL DEFAULT 2,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableTasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        course_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        description TEXT,
        due_date TEXT NOT NULL,
        status TEXT NOT NULL,
        task_type TEXT NOT NULL DEFAULT 'tugas',
        weight_percent INTEGER NOT NULL DEFAULT 10,
        graded_count INTEGER NOT NULL DEFAULT 0,
        total_students INTEGER NOT NULL DEFAULT 30,
        created_at TEXT NOT NULL,
        FOREIGN KEY (course_id) REFERENCES $tableCourses(id) ON DELETE RESTRICT
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_tasks_course_id ON $tableTasks(course_id)',
    );
  }

  // ===========================================================================
  // CRUD COURSES (DATA INDUK)
  // ===========================================================================

  Future<int> insertCourse(Course course) async {
    final db = await database;
    return db.insert(
      tableCourses,
      course.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<Course>> getAllCourses() async {
    final db = await database;
    final maps = await db.query(
      tableCourses,
      orderBy: 'code ASC',
    );
    return maps.map((map) => Course.fromMap(map)).toList();
  }

  Future<Course?> getCourseById(int id) async {
    final db = await database;
    final maps = await db.query(
      tableCourses,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Course.fromMap(maps.first);
  }

  Future<int> updateCourse(Course course) async {
    final db = await database;
    return db.update(
      tableCourses,
      course.toMap(),
      where: 'id = ?',
      whereArgs: [course.id],
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<int> deleteCourse(int id) async {
    final db = await database;
    return db.delete(
      tableCourses,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ===========================================================================
  // CRUD TASKS & RELASI (DATA UTAMA)
  // ===========================================================================

  Future<int> insertTask(TaskItem task) async {
    final db = await database;
    return db.insert(
      tableTasks,
      task.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<TaskItem>> getAllTasks() async {
    return getFilteredTasks();
  }

  Future<TaskItem?> getTaskById(int id) async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT
        t.id,
        t.course_id,
        t.title,
        t.description,
        t.due_date,
        t.status,
        t.task_type,
        t.weight_percent,
        t.graded_count,
        t.total_students,
        t.created_at,
        c.code AS course_code,
        c.name AS course_name,
        c.class_name AS course_class_name
      FROM $tableTasks t
      INNER JOIN $tableCourses c ON t.course_id = c.id
      WHERE t.id = ?
      LIMIT 1
    ''', [id]);

    if (rows.isEmpty) return null;
    return TaskItem.fromMap(rows.first);
  }

  Future<int> updateTask(TaskItem task) async {
    final db = await database;
    return db.update(
      tableTasks,
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<int> deleteTask(int id) async {
    final db = await database;
    return db.delete(
      tableTasks,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Menghitung jumlah tugas yang terhubung pada mata kuliah tertentu
  Future<int> countTasksByCourse(int courseId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM $tableTasks WHERE course_id = ?',
      [courseId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Mengambil daftar tugas dengan JOIN ke courses serta filter opsional
  Future<List<TaskItem>> getFilteredTasks({
    int? courseId,
    TaskStatus? status,
    String? searchQuery,
  }) async {
    final db = await database;

    final whereClauses = <String>[];
    final whereArgs = <dynamic>[];

    if (courseId != null) {
      whereClauses.add('t.course_id = ?');
      whereArgs.add(courseId);
    }

    if (status != null) {
      whereClauses.add('t.status = ?');
      whereArgs.add(status.name);
    }

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      whereClauses.add('LOWER(t.title) LIKE ?');
      whereArgs.add('%${searchQuery.trim().toLowerCase()}%');
    }

    final whereSql =
        whereClauses.isNotEmpty ? 'WHERE ${whereClauses.join(' AND ')}' : '';

    final sql = '''
      SELECT
        t.id,
        t.course_id,
        t.title,
        t.description,
        t.due_date,
        t.status,
        t.task_type,
        t.weight_percent,
        t.graded_count,
        t.total_students,
        t.created_at,
        c.code AS course_code,
        c.name AS course_name,
        c.class_name AS course_class_name
      FROM $tableTasks t
      INNER JOIN $tableCourses c ON t.course_id = c.id
      $whereSql
      ORDER BY
        CASE WHEN t.status = 'pending' THEN 0 ELSE 1 END ASC,
        t.due_date ASC
    ''';

    final rows = await db.rawQuery(sql, whereArgs);
    return rows.map((row) => TaskItem.fromMap(row)).toList();
  }
}
