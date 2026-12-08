import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../main.dart';
import '../../models/course.dart';
import '../../viewmodels/course_viewmodel.dart';
import '../../viewmodels/task_viewmodel.dart';
import '../../viewmodels/view_state.dart';
import '../widgets/liquid_glass.dart';
import 'course_detail_screen.dart';

class CoursesScreen extends StatelessWidget {
  final ValueChanged<Course> onEditCourse;

  const CoursesScreen({
    super.key,
    required this.onEditCourse,
  });

  void _openDetail(BuildContext context, Course course) {
    Navigator.of(context).push(
      SlideGlassPageRoute(builder: (_) => CourseDetailScreen(course: course)),
    );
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

    final error =
        await context.read<CourseViewModel>().deleteCourse(course.id!);
    if (!context.mounted) return;

    if (error != null) {
      await showLiquidGlassAlert(
        context,
        title: 'Tidak Dapat Menghapus',
        message: error,
        dismissLabel: 'Paham',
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

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 720;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: LiquidGlassContainer(
                borderRadius: 22,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Mata Kuliah Pengampuan',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              shadows: [
                                Shadow(color: Colors.black45, blurRadius: 6),
                              ],
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${courseVm.courses.length} mata kuliah aktif • Ketuk kartu untuk buka Detail & Nilai',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                    GlassThemeToggle(themeModeNotifier: themeModeNotifier),
                  ],
                ),
              ),
            ),
            Expanded(
              child: _buildBody(context, courseVm, isWide),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    CourseViewModel courseVm,
    bool isWide,
  ) {
    switch (courseVm.state) {
      case ViewState.initial:
      case ViewState.loading:
        return const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Colors.white),
              SizedBox(height: 12),
              Text(
                'Memuat daftar mata kuliah...',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
        );
      case ViewState.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: LiquidGlassContainer(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    courseVm.errorMessage ?? 'Gagal memuat mata kuliah.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: courseVm.loadCourses,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          ),
        );
      case ViewState.empty:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: LiquidGlassContainer(
              padding: const EdgeInsets.all(24),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.menu_book_outlined,
                    size: 44,
                    color: Colors.white70,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Belum ada mata kuliah.\nTekan Tambah Matkul untuk mendaftarkan kelas yang diampu.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        );
      case ViewState.loaded:
        if (isWide) {
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              mainAxisExtent: 142,
            ),
            itemCount: courseVm.courses.length,
            itemBuilder: (context, index) => _buildCourseCard(
              context,
              courseVm.courses[index],
              index,
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          itemCount: courseVm.courses.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) => _buildCourseCard(
            context,
            courseVm.courses[index],
            index,
          ),
        );
    }
  }

  Widget _buildCourseCard(BuildContext context, Course course, int index) {
    final classBadge = course.className.isNotEmpty
        ? '${course.className} • ${course.sks} SKS'
        : '${course.sks} SKS';

    return StaggeredSlideFade(
      index: index,
      child: LiquidGlassContainer(
        onTap: () => _openDetail(context, course),
        pressScale: 0.96,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Text(
                        course.code,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF7DD3FC),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          classBadge,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    course.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      shadows: [Shadow(color: Colors.black45, blurRadius: 6)],
                    ),
                  ),
                  if (course.scheduleLabel.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      course.scheduleLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ] else if (course.lecturer.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Pengampu: ${course.lecturer}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              tooltip: 'Ubah mata kuliah',
              color: Colors.white,
              onPressed: () => onEditCourse(course),
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Hapus mata kuliah',
              color: const Color(0xFFFCA5A5),
              onPressed: () => _confirmDeleteCourse(context, course),
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
      ),
    );
  }
}
