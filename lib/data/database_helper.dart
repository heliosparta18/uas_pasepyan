import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/bap_meeting.dart';
import '../models/course.dart';
import '../models/course_material.dart';
import '../models/student.dart';
import '../models/student_grade.dart';
import '../models/task_item.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static Database? _database;

  static const String _databaseName = 'tugas_kuliah_offline.db';
  static const int _databaseVersion = 3;

  static const String tableCourses = 'courses';
  static const String tableTasks = 'tasks';
  static const String tableStudents = 'students';
  static const String tableGrades = 'student_grades';
  static const String tableMeetings = 'bap_meetings';
  static const String tableAttendances = 'attendances';
  static const String tableAnnouncements = 'announcements';
  static const String tableMaterials = 'materials';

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

  Future<void> _ensureColumn(
    Database db,
    String table,
    String column,
    String definition,
  ) async {
    final cols = await db.rawQuery('PRAGMA table_info($table)');
    final exists = cols.any((row) => row['name'] == column);
    if (!exists) {
      await db.execute('ALTER TABLE $table ADD COLUMN $column $definition');
    }
  }

  Future<void> _createPortalTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableStudents (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        course_id INTEGER NOT NULL,
        nim TEXT NOT NULL,
        nama TEXT NOT NULL,
        kelas TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL,
        FOREIGN KEY (course_id) REFERENCES $tableCourses(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableGrades (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id INTEGER NOT NULL,
        task_id INTEGER NOT NULL,
        score REAL,
        feedback TEXT NOT NULL DEFAULT '',
        status TEXT NOT NULL DEFAULT 'belumKumpul',
        UNIQUE(student_id, task_id),
        FOREIGN KEY (student_id) REFERENCES $tableStudents(id) ON DELETE CASCADE,
        FOREIGN KEY (task_id) REFERENCES $tableTasks(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableMeetings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        course_id INTEGER NOT NULL,
        meeting_number INTEGER NOT NULL,
        date TEXT NOT NULL,
        topic TEXT NOT NULL,
        method TEXT NOT NULL DEFAULT 'luring',
        notes TEXT NOT NULL DEFAULT '',
        FOREIGN KEY (course_id) REFERENCES $tableCourses(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableAttendances (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        meeting_id INTEGER NOT NULL,
        student_id INTEGER NOT NULL,
        status TEXT NOT NULL DEFAULT 'hadir',
        UNIQUE(meeting_id, student_id),
        FOREIGN KEY (meeting_id) REFERENCES $tableMeetings(id) ON DELETE CASCADE,
        FOREIGN KEY (student_id) REFERENCES $tableStudents(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableAnnouncements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        course_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        is_pinned INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        FOREIGN KEY (course_id) REFERENCES $tableCourses(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableMaterials (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        course_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        url TEXT NOT NULL,
        meeting_number INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        FOREIGN KEY (course_id) REFERENCES $tableCourses(id) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 3) {
      await _ensureColumn(db, tableCourses, 'class_name', "TEXT NOT NULL DEFAULT ''");
      await _ensureColumn(db, tableCourses, 'sks', 'INTEGER NOT NULL DEFAULT 2');
      await _ensureColumn(db, tableCourses, 'semester', "TEXT NOT NULL DEFAULT ''");
      await _ensureColumn(db, tableCourses, 'hari', "TEXT NOT NULL DEFAULT ''");
      await _ensureColumn(db, tableCourses, 'jam_mulai', "TEXT NOT NULL DEFAULT ''");
      await _ensureColumn(db, tableCourses, 'jam_selesai', "TEXT NOT NULL DEFAULT ''");
      await _ensureColumn(db, tableCourses, 'ruangan', "TEXT NOT NULL DEFAULT ''");
      await _ensureColumn(db, tableCourses, 'deskripsi_rps', "TEXT NOT NULL DEFAULT ''");

      await _ensureColumn(db, tableTasks, 'task_type', "TEXT NOT NULL DEFAULT 'tugasMandiri'");
      await _ensureColumn(db, tableTasks, 'weight_percent', 'REAL NOT NULL DEFAULT 10');
      await _ensureColumn(db, tableTasks, 'graded_count', 'INTEGER NOT NULL DEFAULT 0');
      await _ensureColumn(db, tableTasks, 'total_students', 'INTEGER NOT NULL DEFAULT 30');

      await _createPortalTables(db);
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableCourses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        code TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        lecturer TEXT NOT NULL,
        class_name TEXT NOT NULL DEFAULT '',
        sks INTEGER NOT NULL DEFAULT 2,
        semester TEXT NOT NULL DEFAULT '',
        hari TEXT NOT NULL DEFAULT '',
        jam_mulai TEXT NOT NULL DEFAULT '',
        jam_selesai TEXT NOT NULL DEFAULT '',
        ruangan TEXT NOT NULL DEFAULT '',
        deskripsi_rps TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableTasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        course_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        description TEXT,
        due_date TEXT NOT NULL,
        status TEXT NOT NULL,
        task_type TEXT NOT NULL DEFAULT 'tugasMandiri',
        weight_percent REAL NOT NULL DEFAULT 10,
        graded_count INTEGER NOT NULL DEFAULT 0,
        total_students INTEGER NOT NULL DEFAULT 30,
        created_at TEXT NOT NULL,
        FOREIGN KEY (course_id) REFERENCES $tableCourses(id) ON DELETE RESTRICT
      )
    ''');

    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_tasks_course_id ON $tableTasks(course_id)',
    );
    await _createPortalTables(db);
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

  // ===========================================================================
  // MAHASISWA, NILAI, BAP, PRESENSI, PENGUMUMAN & MATERI
  // ===========================================================================

  Future<List<Mahasiswa>> getStudentsByCourse(int courseId) async {
    final db = await database;
    final rows = await db.query(
      tableStudents,
      where: 'course_id = ?',
      whereArgs: [courseId],
      orderBy: 'nim ASC',
    );
    return rows.map(Mahasiswa.fromMap).toList();
  }

  Future<int> insertStudent(Mahasiswa student) async {
    final db = await database;
    return db.insert(tableStudents, student.toMap());
  }

  Future<int> updateStudent(Mahasiswa student) async {
    final db = await database;
    return db.update(
      tableStudents,
      student.toMap(),
      where: 'id = ?',
      whereArgs: [student.id],
    );
  }

  Future<int> deleteStudent(int id) async {
    final db = await database;
    return db.delete(tableStudents, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<NilaiTugas>> getGradesByCourse(int courseId) async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT g.*
      FROM $tableGrades g
      INNER JOIN $tableStudents s ON s.id = g.student_id
      WHERE s.course_id = ?
    ''', [courseId]);
    return rows.map(NilaiTugas.fromMap).toList();
  }

  Future<void> upsertGrade(NilaiTugas grade) async {
    final db = await database;
    await db.insert(
      tableGrades,
      grade.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<PertemuanBap>> getMeetingsByCourse(int courseId) async {
    final db = await database;
    final rows = await db.query(
      tableMeetings,
      where: 'course_id = ?',
      whereArgs: [courseId],
      orderBy: 'meeting_number ASC',
    );
    return rows.map(PertemuanBap.fromMap).toList();
  }

  Future<int> insertMeeting(PertemuanBap meeting) async {
    final db = await database;
    return db.insert(tableMeetings, meeting.toMap());
  }

  Future<int> updateMeeting(PertemuanBap meeting) async {
    final db = await database;
    return db.update(
      tableMeetings,
      meeting.toMap(),
      where: 'id = ?',
      whereArgs: [meeting.id],
    );
  }

  Future<int> deleteMeeting(int id) async {
    final db = await database;
    return db.delete(tableMeetings, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Presensi>> getAttendancesByCourse(int courseId) async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT a.*
      FROM $tableAttendances a
      INNER JOIN $tableMeetings m ON m.id = a.meeting_id
      WHERE m.course_id = ?
    ''', [courseId]);
    return rows.map(Presensi.fromMap).toList();
  }

  Future<void> upsertAttendance(Presensi attendance) async {
    final db = await database;
    await db.insert(
      tableAttendances,
      attendance.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Pengumuman>> getAnnouncementsByCourse(int courseId) async {
    final db = await database;
    final rows = await db.query(
      tableAnnouncements,
      where: 'course_id = ?',
      whereArgs: [courseId],
      orderBy: 'is_pinned DESC, created_at DESC',
    );
    return rows.map(Pengumuman.fromMap).toList();
  }

  Future<int> insertAnnouncement(Pengumuman item) async {
    final db = await database;
    return db.insert(tableAnnouncements, item.toMap());
  }

  Future<int> deleteAnnouncement(int id) async {
    final db = await database;
    return db.delete(tableAnnouncements, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<MateriKuliah>> getMaterialsByCourse(int courseId) async {
    final db = await database;
    final rows = await db.query(
      tableMaterials,
      where: 'course_id = ?',
      whereArgs: [courseId],
      orderBy: 'meeting_number ASC, created_at DESC',
    );
    return rows.map(MateriKuliah.fromMap).toList();
  }

  Future<int> insertMaterial(MateriKuliah item) async {
    final db = await database;
    return db.insert(tableMaterials, item.toMap());
  }

  Future<int> deleteMaterial(int id) async {
    final db = await database;
    return db.delete(tableMaterials, where: 'id = ?', whereArgs: [id]);
  }
}
