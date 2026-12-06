import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/course.dart';
import '../../viewmodels/course_viewmodel.dart';
import '../../viewmodels/task_viewmodel.dart';
import '../../viewmodels/view_state.dart';
import '../widgets/course_form_dialog.dart';

class CoursesScreen extends StatelessWidget {
  const CoursesScreen({super.key});

  Future<void> _openCourseDialog(BuildContext context, {Course? course}) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => CourseFormDialog(initialCourse: course),
    );
    if (saved == true && context.mounted) {
      await context.read<TaskViewModel>().loadTasks();
    }
  }

  Future<void> _confirmDeleteCourse(BuildContext context, Course course) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Mata Kuliah?'),
        content: Text(
          'Mata kuliah "${course.code} - ${course.name}" akan dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB91C1C),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted || course.id == null) return;

    final error = await context.read<CourseViewModel>().deleteCourse(course.id!);
    if (!context.mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: const Color(0xFF991B1B),
        ),
      );
    } else {
      await context.read<TaskViewModel>().loadTasks();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mata kuliah berhasil dihapus.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final courseVm = context.watch<CourseViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mata Kuliah'),
      ),
      body: _buildBody(context, courseVm),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCourseDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Mata Kuliah'),
      ),
    );
  }

  Widget _buildBody(BuildContext context, CourseViewModel courseVm) {
    switch (courseVm.state) {
      case ViewState.initial:
      case ViewState.loading:
        return const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 12),
              Text('Memuat daftar mata kuliah...'),
            ],
          ),
        );
      case ViewState.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  courseVm.errorMessage ?? 'Gagal memuat mata kuliah.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: courseVm.loadCourses,
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        );
      case ViewState.empty:
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.menu_book_outlined,
                  size: 44,
                  color: Color(0xFF4B5260),
                ),
                SizedBox(height: 12),
                Text(
                  'Belum ada mata kuliah.\nTambahkan mata kuliah untuk mulai mengelompokkan tugas.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: Color(0xFF4B5260)),
                ),
              ],
            ),
          ),
        );
      case ViewState.loaded:
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          itemCount: courseVm.courses.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final course = courseVm.courses[index];
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E0D8)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          course.code,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0F5C4D),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          course.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A1D23),
                          ),
                        ),
                        if (course.lecturer.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Dosen: ${course.lecturer}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF4B5260),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Ubah mata kuliah',
                    onPressed: () => _openCourseDialog(context, course: course),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  IconButton(
                    tooltip: 'Hapus mata kuliah',
                    color: const Color(0xFFB91C1C),
                    onPressed: () => _confirmDeleteCourse(context, course),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
            );
          },
        );
    }
  }
}
