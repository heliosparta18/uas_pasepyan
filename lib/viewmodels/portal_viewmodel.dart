import 'package:flutter/foundation.dart';

import '../models/bap_meeting.dart';
import '../models/course.dart';
import '../models/course_material.dart';
import '../models/student.dart';
import '../models/student_grade.dart';
import '../models/task_item.dart';
import '../repositories/portal_repository.dart';

class ClassGradeAnalytics {
  final double average;
  final double highest;
  final double lowest;
  final double passRatePercent;

  const ClassGradeAnalytics({
    required this.average,
    required this.highest,
    required this.lowest,
    required this.passRatePercent,
  });
}

class PortalViewModel extends ChangeNotifier {
  final PortalRepository _repo;

  PortalViewModel(this._repo);

  int? _activeCourseId;
  bool _isLoading = false;
  List<Mahasiswa> _students = [];
  List<NilaiTugas> _grades = [];
  List<PertemuanBap> _meetings = [];
  List<Presensi> _attendances = [];
  List<Pengumuman> _announcements = [];
  List<MateriKuliah> _materials = [];

  int? get activeCourseId => _activeCourseId;
  bool get isLoading => _isLoading;
  List<Mahasiswa> get students => List.unmodifiable(_students);
  List<NilaiTugas> get grades => List.unmodifiable(_grades);
  List<PertemuanBap> get meetings => List.unmodifiable(_meetings);
  List<Presensi> get attendances => List.unmodifiable(_attendances);
  List<Pengumuman> get announcements => List.unmodifiable(_announcements);
  List<MateriKuliah> get materials => List.unmodifiable(_materials);

  Future<void> loadCoursePortal(int courseId) async {
    _activeCourseId = courseId;
    _isLoading = true;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repo.getStudents(courseId),
        _repo.getGrades(courseId),
        _repo.getMeetings(courseId),
        _repo.getAttendances(courseId),
        _repo.getAnnouncements(courseId),
        _repo.getMaterials(courseId),
      ]);
      if (_activeCourseId != courseId) return;
      _students = results[0] as List<Mahasiswa>;
      _grades = results[1] as List<NilaiTugas>;
      _meetings = results[2] as List<PertemuanBap>;
      _attendances = results[3] as List<Presensi>;
      _announcements = results[4] as List<Pengumuman>;
      _materials = results[5] as List<MateriKuliah>;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- Mahasiswa ---

  Future<void> addStudent(
    int courseId, {
    required String nim,
    required String nama,
    String kelas = '',
  }) async {
    await _repo.addStudent(
      Mahasiswa(
        courseId: courseId,
        nim: nim.trim(),
        nama: nama.trim(),
        kelas: kelas.trim(),
        createdAt: DateTime.now(),
      ),
    );
    await loadCoursePortal(courseId);
  }

  Future<int> bulkAddStudents(
    int courseId,
    String rawText, {
    String defaultKelas = '',
  }) async {
    var added = 0;
    final lines = rawText.split(RegExp(r'\r?\n'));
    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;
      final parts = trimmed.split(RegExp(r'\s*[-,\t|]\s*'));
      if (parts.length < 2) continue;
      final nim = parts[0].trim();
      final nama = parts.sublist(1).join(' ').trim();
      if (nim.isEmpty || nama.isEmpty) continue;
      await _repo.addStudent(
        Mahasiswa(
          courseId: courseId,
          nim: nim,
          nama: nama,
          kelas: defaultKelas,
          createdAt: DateTime.now(),
        ),
      );
      added++;
    }
    if (added > 0) {
      await loadCoursePortal(courseId);
    }
    return added;
  }

  Future<void> updateStudent(Mahasiswa student) async {
    await _repo.updateStudent(student);
    await loadCoursePortal(student.courseId);
  }

  Future<void> deleteStudent(int courseId, int studentId) async {
    await _repo.deleteStudent(studentId);
    await loadCoursePortal(courseId);
  }

  // --- Nilai & Kalkulator Otomatis ---

  NilaiTugas? findGrade(int studentId, int taskId) {
    for (final g in _grades) {
      if (g.studentId == studentId && g.taskId == taskId) return g;
    }
    return null;
  }

  Future<void> saveStudentGrade(int courseId, NilaiTugas grade) async {
    await _repo.saveGrade(grade);
    await loadCoursePortal(courseId);
  }

  double computeFinalScore(int studentId, List<TaskItem> courseTasks) {
    var total = 0.0;
    for (final task in courseTasks) {
      if (task.id == null) continue;
      final grade = findGrade(studentId, task.id!);
      if (grade?.score != null) {
        total += (grade!.score! * task.weightPercent) / 100.0;
      }
    }
    return total;
  }

  static String letterGrade(double score) {
    if (score >= 80) return 'A';
    if (score >= 75) return 'AB';
    if (score >= 70) return 'B';
    if (score >= 65) return 'BC';
    if (score >= 55) return 'C';
    if (score >= 40) return 'D';
    return 'E';
  }

  ClassGradeAnalytics computeClassAnalytics(List<TaskItem> courseTasks) {
    if (_students.isEmpty) {
      return const ClassGradeAnalytics(
        average: 0,
        highest: 0,
        lowest: 0,
        passRatePercent: 0,
      );
    }
    final scores = _students
        .map((s) => computeFinalScore(s.id!, courseTasks))
        .toList();
    final sum = scores.reduce((a, b) => a + b);
    var highest = scores.first;
    var lowest = scores.first;
    var passed = 0;
    for (final sc in scores) {
      if (sc > highest) highest = sc;
      if (sc < lowest) lowest = sc;
      if (sc >= 55) passed++;
    }
    return ClassGradeAnalytics(
      average: sum / scores.length,
      highest: highest,
      lowest: lowest,
      passRatePercent: (passed / scores.length) * 100.0,
    );
  }

  String buildGradebookCsv(Course course, List<TaskItem> courseTasks) {
    final headers = [
      'NIM',
      'Nama',
      'Kelas',
      ...courseTasks.map((t) => '${t.title} (${t.weightPercent.toStringAsFixed(0)}%)'),
      'Nilai Akhir',
      'Huruf Mutu',
      'Kehadiran (%)',
    ];
    final buffer = StringBuffer()..writeln(headers.join(','));
    for (final student in _students) {
      final na = computeFinalScore(student.id!, courseTasks);
      final huruf = letterGrade(na);
      final hadirPct = attendancePercent(student.id!);
      final taskScores = courseTasks.map((t) {
        final g = t.id != null ? findGrade(student.id!, t.id!) : null;
        return g?.score?.toStringAsFixed(1) ?? '-';
      });
      final row = [
        student.nim,
        '"${student.nama.replaceAll('"', '""')}"',
        student.kelas.isEmpty ? course.className : student.kelas,
        ...taskScores,
        na.toStringAsFixed(2),
        huruf,
        hadirPct.toStringAsFixed(0),
      ];
      buffer.writeln(row.join(','));
    }
    return buffer.toString();
  }

  // --- BAP & Presensi ---

  Future<void> saveMeeting(PertemuanBap meeting) async {
    if (meeting.id == null) {
      await _repo.addMeeting(meeting);
    } else {
      await _repo.updateMeeting(meeting);
    }
    await loadCoursePortal(meeting.courseId);
  }

  Future<void> deleteMeeting(int courseId, int meetingId) async {
    await _repo.deleteMeeting(meetingId);
    await loadCoursePortal(courseId);
  }

  AttendanceStatus attendanceFor(int meetingId, int studentId) {
    for (final a in _attendances) {
      if (a.meetingId == meetingId && a.studentId == studentId) {
        return a.status;
      }
    }
    return AttendanceStatus.alpa;
  }

  Future<void> setAttendance(
    int courseId,
    int meetingId,
    int studentId,
    AttendanceStatus status,
  ) async {
    await _repo.saveAttendance(
      Presensi(meetingId: meetingId, studentId: studentId, status: status),
    );
    await loadCoursePortal(courseId);
  }

  Future<void> markAllPresent(int courseId, int meetingId) async {
    for (final student in _students) {
      if (student.id == null) continue;
      await _repo.saveAttendance(
        Presensi(
          meetingId: meetingId,
          studentId: student.id!,
          status: AttendanceStatus.hadir,
        ),
      );
    }
    await loadCoursePortal(courseId);
  }

  double attendancePercent(int studentId) {
    if (_meetings.isEmpty) return 100.0;
    var hadirCount = 0;
    for (final m in _meetings) {
      if (m.id == null) continue;
      final status = attendanceFor(m.id!, studentId);
      if (status == AttendanceStatus.hadir) hadirCount++;
    }
    return (hadirCount / _meetings.length) * 100.0;
  }

  // --- Pengumuman & Materi ---

  Future<void> addAnnouncement(Pengumuman item) async {
    await _repo.addAnnouncement(item);
    await loadCoursePortal(item.courseId);
  }

  Future<void> deleteAnnouncement(int courseId, int id) async {
    await _repo.deleteAnnouncement(id);
    await loadCoursePortal(courseId);
  }

  Future<void> addMaterial(MateriKuliah item) async {
    await _repo.addMaterial(item);
    await loadCoursePortal(item.courseId);
  }

  Future<void> deleteMaterial(int courseId, int id) async {
    await _repo.deleteMaterial(id);
    await loadCoursePortal(courseId);
  }
}
