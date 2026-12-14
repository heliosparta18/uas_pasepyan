import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/course.dart';
import '../../models/task_item.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/course_viewmodel.dart';
import '../../viewmodels/task_viewmodel.dart';
import '../widgets/course_form_dialog.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/task_form_sheet.dart';
import 'courses_screen.dart';
import 'login_screen.dart';
import 'portal_hub_screen.dart';
import 'tasks_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _activeIndex = 0;

  void _switchTab(int index) {
    if (_activeIndex == index) return;
    setState(() => _activeIndex = index);
  }

  Future<void> _onFabTap(List<Course> courses) async {
    if (_activeIndex == 0) {
      if (courses.isEmpty) {
        await showLiquidGlassAlert(
          context,
          title: 'Belum Ada Mata Kuliah',
          message:
              'Tambahkan minimal satu mata kuliah terlebih dahulu sebelum membuat penugasan mahasiswa.',
          dismissLabel: 'Paham',
          actionLabel: 'Tambah Mata Kuliah',
          onAction: () => _switchTab(1),
        );
        return;
      }
      await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Colors.transparent,
        builder: (_) => TaskFormSheet(courses: courses),
      );
      return;
    }

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const CourseFormDialog(),
    );
    if (saved == true && mounted) {
      await context.read<TaskViewModel>().loadTasks();
    }
  }

  Future<void> _openTaskEditor(List<Course> courses, TaskItem task) async {
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TaskFormSheet(courses: courses, initialTask: task),
    );
  }

  Future<void> _openCourseEditor(Course course) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CourseFormDialog(initialCourse: course),
    );
    if (saved == true && mounted) {
      await context.read<TaskViewModel>().loadTasks();
    }
  }

  Future<void> _confirmLogout() async {
    final user = context.read<AuthViewModel>().currentUser;
    await showLiquidGlassAlert(
      context,
      title: 'Keluar dari Akun?',
      message:
          'Anda masuk sebagai ${user?.name ?? 'Pengguna'} (${user?.role ?? '-'}). Data tetap tersimpan offline.',
      dismissLabel: 'Batal',
      actionLabel: 'Keluar',
      onAction: () => context.read<AuthViewModel>().logout(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authVm = context.watch<AuthViewModel>();
    if (authVm.isInitializing) {
      return const LiquidGlassBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
        ),
      );
    }
    if (!authVm.isAuthenticated) {
      return const LoginScreen();
    }

    final courses = context.watch<CourseViewModel>().courses;

    return LiquidGlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Stack(
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 320),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0.04, 0),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: switch (_activeIndex) {
                      0 => TasksScreen(
                          key: const ValueKey('tasks_tab'),
                          onEditTask: (task) => _openTaskEditor(courses, task),
                          onGoToCourses: () => _switchTab(1),
                        ),
                      1 => CoursesScreen(
                          key: const ValueKey('courses_tab'),
                          onEditCourse: _openCourseEditor,
                        ),
                      _ => PortalHubScreen(
                          key: const ValueKey('portal_hub_tab'),
                          onGoToCourses: () => _switchTab(1),
                        ),
                    },
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 16,
                    child: SafeArea(
                      top: false,
                      child: Row(
                        children: [
                          Flexible(
                            child: LiquidGlassContainer(
                              borderRadius: 24,
                              padding: const EdgeInsets.all(4),
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _NavPillItem(
                                      icon: Icons.assignment_outlined,
                                      label: 'Tugas',
                                      selected: _activeIndex == 0,
                                      onTap: () => _switchTab(0),
                                    ),
                                    const SizedBox(width: 4),
                                    _NavPillItem(
                                      icon: Icons.menu_book_outlined,
                                      label: 'Mata Kuliah',
                                      selected: _activeIndex == 1,
                                      onTap: () => _switchTab(1),
                                    ),
                                    const SizedBox(width: 4),
                                    _NavPillItem(
                                      icon: Icons.grading_outlined,
                                      label: 'Nilai & BAP',
                                      selected: _activeIndex == 2,
                                      onTap: () => _switchTab(2),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          LiquidGlassContainer(
                            borderRadius: 20,
                            padding: const EdgeInsets.all(10),
                            onTap: _confirmLogout,
                            child: const Icon(
                              Icons.logout_rounded,
                              size: 18,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 6),
                          if (_activeIndex != 2)
                            PulseGlassFab(
                              label: _activeIndex == 0
                                  ? 'Tambah Tugas'
                                  : 'Tambah Matkul',
                              icon: Icons.add,
                              onTap: () => _onFabTap(courses),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavPillItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavPillItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: selected
              ? Colors.white.withValues(alpha: 0.26)
              : Colors.transparent,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: Colors.white),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}