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
      _courses = await _repository.getCourses();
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
  }) async {
    final normalizedCode = code.trim().toUpperCase();
    final normalizedName = name.trim();
    final normalizedLecturer = lecturer.trim();

    if (normalizedCode.isEmpty || normalizedName.isEmpty) {
      return 'Kode dan nama mata kuliah wajib diisi.';
    }

    try {
      if (id == null) {
        await _repository.addCourse(
          Course(
            code: normalizedCode,
            name: normalizedName,
            lecturer: normalizedLecturer,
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
