import 'package:flutter_test/flutter_test.dart';
// Sesuaikan 'tugas_kuliah_offline' dengan nama package di pubspec.yaml proyek tim
import 'package:tugas_kuliah_app/models/task_item.dart';

void main() {
  group('Aturan Bisnis TaskItem.isOverdue()', () {
    final referenceTime = DateTime(2026, 12, 10, 14, 0);
    final createdAt = DateTime(2026, 12, 1, 8, 0);

    test(
      'mengembalikan true jika tenggat sudah lewat dan status masih pending',
      () {
        final task = TaskItem(
          id: 1,
          courseId: 1,
          title: 'Laporan Praktikum SQLite',
          dueDate: DateTime(2026, 12, 10, 12, 0), // 2 jam sebelum referenceTime
          status: TaskStatus.pending,
          createdAt: createdAt,
        );

        expect(task.isOverdue(referenceTime), isTrue);
      },
    );

    test('mengembalikan false jika tenggat sudah lewat tetapi status sudah completed', () {
      final task = TaskItem(
        id: 2,
        courseId: 1,
        title: 'ERD Database Tugas Kuliah',
        dueDate: DateTime(2026, 12, 9, 23, 59), // Sudah lewat 1 hari
        status: TaskStatus.completed,
        createdAt: createdAt,
      );

      expect(task.isOverdue(referenceTime), isFalse);
    });

    test(
      'mengembalikan false jika tenggat masih di masa depan dan status pending',
      () {
        final task = TaskItem(
          id: 3,
          courseId: 1,
          title: 'Presentasi Demo Aplikasi Offline',
          dueDate: DateTime(
            2026,
            12,
            12,
            10,
            0,
          ), // 2 hari setelah referenceTime
          status: TaskStatus.pending,
          createdAt: createdAt,
        );

        expect(task.isOverdue(referenceTime), isFalse);
      },
    );
  });
}
