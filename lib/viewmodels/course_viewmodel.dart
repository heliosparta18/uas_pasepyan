import 'package:flutter/foundation.dart';

import '../models/course.dart';
import '../repositories/study_repository.dart';
import 'view_state.dart';

class CourseViewModel extends ChangeNotifier {
  final StudyRepository _repository;

  CourseViewModel(this._repository);

  ViewState _state = ViewState.initial;
  List<Course> _courses = [];
  String? _errorMessage;

  ViewState get state => _state;
  List<Course> get courses => List.unmodifiable(_courses);
  String? get errorMessage => _errorMessage;

  Future<void> loadCourses() async {
    _state = ViewState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _courses = await _repository.getAllCourses();
      _state = _courses.isEmpty ? ViewState.empty : ViewState.loaded;
    } catch (e) {
      _errorMessage = 'Gagal memuat daftar mata kuliah: $e';
      _state = ViewState.error;
    }
    notifyListeners();
  }

  Future<String?> saveCourse({
    int? id,
    required String code,
    required String name,
    required String lecturer,
    String className = '',
    int sks = 2,
    String semester = '',
    String hari = '',
    String jamMulai = '',
    String jamSelesai = '',
    String ruangan = '',
    String deskripsiRps = '',
  }) async {
    final normalizedCode = code.trim().toUpperCase();
    final normalizedName = name.trim();
    final normalizedLecturer = lecturer.trim();
    final normalizedClass = className.trim();
    final normalizedSemester = semester.trim();
    final normalizedHari = hari.trim();
    final normalizedMulai = jamMulai.trim();
    final normalizedSelesai = jamSelesai.trim();
    final normalizedRuangan = ruangan.trim();
    final normalizedRps = deskripsiRps.trim();

    if (normalizedCode.isEmpty || normalizedName.isEmpty) {
      return 'Kode dan nama mata kuliah wajib diisi.';
    }

    try {
      if (id == null) {
        await _repository.createCourse(
          Course(
            code: normalizedCode,
            name: normalizedName,
            lecturer: normalizedLecturer,
            className: normalizedClass,
            sks: sks,
            semester: normalizedSemester,
            hari: normalizedHari,
            jamMulai: normalizedMulai,
            jamSelesai: normalizedSelesai,
            ruangan: normalizedRuangan,
            deskripsiRps: normalizedRps,
            createdAt: DateTime.now(),
          ),
        );
      } else {
        final existing = _courses.firstWhere((c) => c.id == id);
        await _repository.updateCourse(
          existing.copyWith(
            code: normalizedCode,
            name: normalizedName,
            lecturer: normalizedLecturer,
            className: normalizedClass,
            sks: sks,
            semester: normalizedSemester,
            hari: normalizedHari,
            jamMulai: normalizedMulai,
            jamSelesai: normalizedSelesai,
            ruangan: normalizedRuangan,
            deskripsiRps: normalizedRps,
          ),
        );
      }
      await loadCourses();
      return null;
    } catch (e) {
      final msg = e.toString().contains('UNIQUE')
          ? 'Kode mata kuliah "$normalizedCode" sudah digunakan.'
          : 'Gagal menyimpan mata kuliah: $e';
      return msg;
    }
  }

  Future<String?> deleteCourse(int courseId) async {
    try {
      await _repository.deleteCourse(courseId);
      await loadCourses();
      return null;
    } on CourseHasTasksException catch (e) {
      return e.toString();
    } catch (e) {
      return 'Gagal menghapus mata kuliah: $e';
    }
  }
}
