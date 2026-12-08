import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../main.dart';
import '../../models/course.dart';
import '../../viewmodels/course_viewmodel.dart';
import '../../viewmodels/task_viewmodel.dart';
import '../widgets/liquid_glass.dart';
import 'course_detail_screen.dart';

class PortalHubScreen extends StatelessWidget {
  final VoidCallback onGoToCourses;

  const PortalHubScreen({
    super.key,
    required this.onGoToCourses,
  });

  void _openDetail(BuildContext context, Course course, int tabIndex) {
    Navigator.of(context).push(
      SlideGlassPageRoute(
        builder: (_) => CourseDetailScreen(
          course: course,
          initialTabIndex: tabIndex,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final courses = context.watch<CourseViewModel>().courses;
    final tasks = context.watch<TaskViewModel>().tasks;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: LiquidGlassContainer(
            borderRadius: 22,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Portal Nilai & BAP Dosen',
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
                        'Pilih mata kuliah untuk kelola nilai mahasiswa, presensi, dan BAP',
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
          child: courses.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: LiquidGlassContainer(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.school_outlined,
                            size: 44,
                            color: Colors.white70,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Belum ada mata kuliah.\nTambahkan mata kuliah terlebih dahulu untuk mengakses Nilai & BAP.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 15, color: Colors.white),
                          ),
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: onGoToCourses,
                            child: const Text('Buka Mata Kuliah'),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  itemCount: courses.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final c = courses[index];
                    final courseTasks =
                        tasks.where((t) => t.courseId == c.id).toList();
                    final totalWeight = courseTasks.fold<double>(
                      0,
                      (sum, t) => sum + t.weightPercent,
                    );
                    return StaggeredSlideFade(
                      index: index,
                      child: LiquidGlassContainer(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${c.code}${c.className.isNotEmpty ? ' • ${c.className}' : ''} • ${c.sks} SKS',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF7DD3FC),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              c.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${courseTasks.length} penugasan • Total bobot ${totalWeight.toStringAsFixed(0)}%',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                FilledButton.tonalIcon(
                                  onPressed: () => _openDetail(context, c, 1),
                                  icon: const Icon(
                                    Icons.grading_outlined,
                                    size: 16,
                                  ),
                                  label: const Text('Nilai & Mahasiswa'),
                                ),
                                FilledButton.tonalIcon(
                                  onPressed: () => _openDetail(context, c, 2),
                                  icon: const Icon(
                                    Icons.fact_check_outlined,
                                    size: 16,
                                  ),
                                  label: const Text('Presensi & BAP'),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () => _openDetail(context, c, 3),
                                  icon: const Icon(
                                    Icons.campaign_outlined,
                                    size: 16,
                                  ),
                                  label: const Text('Materi'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
