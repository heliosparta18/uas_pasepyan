import '../data/database_helper.dart';
import '../models/bap_meeting.dart';
import '../models/course_material.dart';
import '../models/student.dart';
import '../models/student_grade.dart';

class PortalRepository {
  final DatabaseHelper _dbHelper;

  PortalRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  Future<List<Mahasiswa>> getStudents(int courseId) =>
      _dbHelper.getStudentsByCourse(courseId);

  Future<int> addStudent(Mahasiswa student) =>
      _dbHelper.insertStudent(student);

  Future<int> updateStudent(Mahasiswa student) =>
      _dbHelper.updateStudent(student);

  Future<int> deleteStudent(int id) => _dbHelper.deleteStudent(id);

  Future<List<NilaiTugas>> getGrades(int courseId) =>
      _dbHelper.getGradesByCourse(courseId);

  Future<void> saveGrade(NilaiTugas grade) => _dbHelper.upsertGrade(grade);

  Future<List<PertemuanBap>> getMeetings(int courseId) =>
      _dbHelper.getMeetingsByCourse(courseId);

  Future<int> addMeeting(PertemuanBap meeting) =>
      _dbHelper.insertMeeting(meeting);

  Future<int> updateMeeting(PertemuanBap meeting) =>
      _dbHelper.updateMeeting(meeting);

  Future<int> deleteMeeting(int id) => _dbHelper.deleteMeeting(id);

  Future<List<Presensi>> getAttendances(int courseId) =>
      _dbHelper.getAttendancesByCourse(courseId);

  Future<void> saveAttendance(Presensi attendance) =>
      _dbHelper.upsertAttendance(attendance);

  Future<List<Pengumuman>> getAnnouncements(int courseId) =>
      _dbHelper.getAnnouncementsByCourse(courseId);

  Future<int> addAnnouncement(Pengumuman item) =>
      _dbHelper.insertAnnouncement(item);

  Future<int> deleteAnnouncement(int id) => _dbHelper.deleteAnnouncement(id);

  Future<List<MateriKuliah>> getMaterials(int courseId) =>
      _dbHelper.getMaterialsByCourse(courseId);

  Future<int> addMaterial(MateriKuliah item) =>
      _dbHelper.insertMaterial(item);

  Future<int> deleteMaterial(int id) => _dbHelper.deleteMaterial(id);
}
