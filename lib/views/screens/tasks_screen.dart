import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/database_helper.dart';
import '../../main.dart';
import '../../models/course.dart';
import '../../models/task_item.dart';
import '../../utils/date_formatter.dart';
import '../../viewmodels/course_viewmodel.dart';
import '../../viewmodels/task_viewmodel.dart';
import '../../viewmodels/view_state.dart';
import '../widgets/elevated_course_dropdown.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/summary_bar.dart';

class TasksScreen extends StatefulWidget {
  final ValueChanged<TaskItem> onEditTask;
  final VoidCallback onGoToCourses;

  const TasksScreen({
    super.key,
    required this.onEditTask,
    required this.onGoToCourses,
  });

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final _searchController = TextEditingController();
  bool _overdueOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<bool> _confirmDeleteTask(TaskItem task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Penugasan?'),
        content: Text('Tugas "${task.title}" akan dihapus secara permanen.'),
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

    if (confirmed != true || !mounted || task.id == null) return false;

    final error = await context.read<TaskViewModel>().deleteTask(task.id!);
    if (!mounted) return false;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'Penugasan berhasil dihapus.')),
    );
    return error == null;
  }

  Future<void> _toggleTaskStatus(TaskItem task) async {
    final nextStatus = task.status == TaskStatus.completed
        ? TaskStatus.pending
        : TaskStatus.completed;
    await context.read<TaskViewModel>().updateTaskStatus(task, nextStatus);
  }

  String _todayNameId(int weekday) {
    const names = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    return names[(weekday - 1).clamp(0, 6)];
  }

  @override
  Widget build(BuildContext context) {
    final taskVm = context.watch<TaskViewModel>();
    final courses = context.watch<CourseViewModel>().courses;
    final summary = taskVm.summary;
    final progress = summary.total == 0 ? 0.0 : summary.done / summary.total;

    final needsGradingCount =
        taskVm.tasks.where((t) => t.needsGrading).length;
    final todayName = _todayNameId(DateTime.now().weekday);
    final todayCourses =
        courses.where((c) => c.hari == todayName).toList();
    final upcomingTasks = taskVm.tasks
        .where(
          (t) =>
              t.status == TaskStatus.pending &&
              t.dueDate.isAfter(DateTime.now()),
        )
        .toList();
    final nearestDeadline =
        upcomingTasks.isNotEmpty ? upcomingTasks.first : null;

    final visibleTasks = _overdueOnly
        ? taskVm.tasks.where((t) => t.isOverdue()).toList()
        : taskVm.tasks;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 720;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _FloatingHeaderPill(
                    title: 'Portal Dosen',
                    subtitle:
                        '${summary.done}/${summary.total} Tugas Selesai Dinilai • ${courses.length} MK • $needsGradingCount Perlu Dinilai',
                    progress: progress,
                    onSeedTemplate: () async {
                      await DatabaseHelper.instance.seedDemoDataIfEmpty();
                      if (!context.mounted) return;
                      await context.read<CourseViewModel>().loadCourses();
                      if (!context.mounted) return;
                      await context.read<TaskViewModel>().loadTasks();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Data template TRPL dimuat.'),
                        ),
                      );
                    },
                  ),
                  if (todayCourses.isNotEmpty || nearestDeadline != null) ...[
                    const SizedBox(height: 8),
                    _HighlightStrip(
                      todayName: todayName,
                      todayCourses: todayCourses,
                      nearestDeadline: nearestDeadline,
                    ),
                  ],
                  const SizedBox(height: 10),
                  SummaryBar(
                    summary: summary,
                    selectedStatus: taskVm.selectedStatus,
                    overdueOnly: _overdueOnly,
                    onSelectStatus: (status) {
                      setState(() => _overdueOnly = false);
                      taskVm.setStatusFilter(status);
                    },
                    onSelectOverdue: () {
                      setState(() => _overdueOnly = !_overdueOnly);
                      if (_overdueOnly) {
                        taskVm.setStatusFilter(null);
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  _SearchAndCourseBar(
                    isWide: isWide,
                    searchController: _searchController,
                    searchQuery: taskVm.searchQuery,
                    courses: courses,
                    selectedCourseId: taskVm.selectedCourseId,
                    onSearchChanged: taskVm.setSearchQuery,
                    onClearSearch: () {
                      _searchController.clear();
                      taskVm.setSearchQuery('');
                    },
                    onCourseChanged: taskVm.setCourseFilter,
                  ),
                ],
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOutQuart,
                switchOutCurve: Curves.easeInQuart,
                transitionBuilder: (child, animation) {
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.06, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: FadeTransition(opacity: animation, child: child),
                  );
                },
                child: KeyedSubtree(
                  key: ValueKey(
                    '${taskVm.state.name}-${taskVm.selectedCourseId}-${taskVm.selectedStatus?.name ?? "all"}-$_overdueOnly-${visibleTasks.length}',
                  ),
                  child: _buildTaskBody(
                    taskVm: taskVm,
                    courses: courses,
                    visibleTasks: visibleTasks,
                    isWide: isWide,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTaskBody({
    required TaskViewModel taskVm,
    required List<Course> courses,
    required List<TaskItem> visibleTasks,
    required bool isWide,
  }) {
    switch (taskVm.state) {
      case ViewState.initial:
      case ViewState.loading:
        return const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Colors.white),
              SizedBox(height: 12),
              Text(
                'Memuat daftar penugasan...',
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
                  const Icon(
                    Icons.error_outline,
                    size: 40,
                    color: Color(0xFFFCA5A5),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    taskVm.errorMessage ?? 'Terjadi kesalahan saat memuat data.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: taskVm.loadTasks,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          ),
        );
      case ViewState.empty:
        return _buildEmptyState(taskVm, courses);
      case ViewState.loaded:
        if (visibleTasks.isEmpty) {
          return _buildEmptyState(taskVm, courses, isFilterEmpty: true);
        }

        if (isWide) {
          return RefreshIndicator(
            onRefresh: taskVm.loadTasks,
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 230,
              ),
              itemCount: visibleTasks.length,
              itemBuilder: (context, index) => _buildTaskItem(
                task: visibleTasks[index],
                index: index,
                taskVm: taskVm,
              ),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: taskVm.loadTasks,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
            itemCount: visibleTasks.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) => _buildTaskItem(
              task: visibleTasks[index],
              index: index,
              taskVm: taskVm,
            ),
          ),
        );
    }
  }

  Widget _buildTaskItem({
    required TaskItem task,
    required int index,
    required TaskViewModel taskVm,
  }) {
    return StaggeredSlideFade(
      index: index,
      child: Dismissible(
        key: ValueKey('task-${task.id ?? index}-${task.status.name}'),
        background: _SwipeActionBackground(
          alignment: Alignment.centerLeft,
          color: const Color(0x66166534),
          icon: task.status == TaskStatus.completed
              ? Icons.undo_rounded
              : Icons.check_circle_outline,
          label: task.status == TaskStatus.completed
              ? 'Tandai Berjalan'
              : 'Selesai Dinilai',
        ),
        secondaryBackground: const _SwipeActionBackground(
          alignment: Alignment.centerRight,
          color: Color(0x66B91C1C),
          icon: Icons.delete_outline,
          label: 'Hapus',
        ),
        confirmDismiss: (direction) async {
          if (direction == DismissDirection.startToEnd) {
            await _toggleTaskStatus(task);
            return false;
          }
          return _confirmDeleteTask(task);
        },
        child: _TaskCard(
          task: task,
          onEdit: () => widget.onEditTask(task),
          onDelete: () => _confirmDeleteTask(task),
          onStatusChanged: (status) => taskVm.updateTaskStatus(task, status),
        ),
      ),
    );
  }

  Widget _buildEmptyState(
    TaskViewModel taskVm,
    List<Course> courses, {
    bool isFilterEmpty = false,
  }) {
    if (taskVm.hasActiveFilters || _overdueOnly || isFilterEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: LiquidGlassContainer(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Tidak ada penugasan yang cocok dengan filter saat ini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: Colors.white),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _overdueOnly = false);
                    taskVm.clearFilters();
                  },
                  child: const Text('Reset Filter'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: LiquidGlassContainer(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.assignment_outlined,
                size: 44,
                color: Colors.white70,
              ),
              const SizedBox(height: 12),
              Text(
                courses.isEmpty
                    ? 'Belum ada mata kuliah dan penugasan.\nTambahkan mata kuliah pengampuan terlebih dahulu.'
                    : 'Belum ada penugasan mahasiswa.\nTekan Tambah Tugas untuk membuat penugasan baru.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, color: Colors.white),
              ),
              if (courses.isEmpty) ...[
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: widget.onGoToCourses,
                  child: const Text('Buka Mata Kuliah'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _HighlightStrip extends StatelessWidget {
  final String todayName;
  final List<Course> todayCourses;
  final TaskItem? nearestDeadline;

  const _HighlightStrip({
    required this.todayName,
    required this.todayCourses,
    required this.nearestDeadline,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          if (todayCourses.isNotEmpty)
            ...todayCourses.map(
              (c) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: LiquidGlassContainer(
                  borderRadius: 14,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.today_outlined,
                        size: 15,
                        color: Color(0xFF7DD3FC),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '$todayName: ${c.code} (${c.scheduleLabel})',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (nearestDeadline != null)
            LiquidGlassContainer(
              borderRadius: 14,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.event_available_outlined,
                    size: 15,
                    color: Color(0xFFFDE68A),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Terdekat: ${nearestDeadline!.title} (${formatDateTimeId(nearestDeadline!.dueDate)})',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _FloatingHeaderPill extends StatelessWidget {
  final String title;
  final String subtitle;
  final double progress;
  final VoidCallback onSeedTemplate;

  const _FloatingHeaderPill({
    required this.title,
    required this.subtitle,
    required this.progress,
    required this.onSeedTemplate,
  });

  @override
  Widget build(BuildContext context) {
    return LiquidGlassContainer(
      borderRadius: 22,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    shadows: [Shadow(color: Colors.black45, blurRadius: 6)],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.88),
                  ),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: Colors.white.withValues(alpha: 0.20),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFF86EFAC),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          LiquidGlassContainer(
            borderRadius: 14,
            padding: const EdgeInsets.all(10),
            onTap: onSeedTemplate,
            child: const Tooltip(
              message: 'Muat Data Template',
              child: Icon(
                Icons.dataset_outlined,
                size: 20,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 8),
          GlassThemeToggle(themeModeNotifier: themeModeNotifier),
        ],
      ),
    );
  }
}

class _SearchAndCourseBar extends StatelessWidget {
  final bool isWide;
  final TextEditingController searchController;
  final String searchQuery;
  final List<Course> courses;
  final int? selectedCourseId;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final ValueChanged<int?> onCourseChanged;

  const _SearchAndCourseBar({
    required this.isWide,
    required this.searchController,
    required this.searchQuery,
    required this.courses,
    required this.selectedCourseId,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onCourseChanged,
  });

  @override
  Widget build(BuildContext context) {
    final searchBox = LiquidGlassContainer(
      borderRadius: 14,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: TextField(
        controller: searchController,
        style: const TextStyle(color: Colors.white),
        onChanged: onSearchChanged,
        decoration: InputDecoration(
          hintText: 'Cari judul tugas atau mata kuliah...',
          hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.70)),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          prefixIcon: const Icon(Icons.search, color: Colors.white70),
          suffixIcon: searchQuery.isNotEmpty
              ? IconButton(
                  tooltip: 'Hapus pencarian',
                  color: Colors.white70,
                  onPressed: onClearSearch,
                  icon: const Icon(Icons.clear),
                )
              : null,
        ),
      ),
    );

    final courseDropdown = ElevatedCourseDropdown(
      courses: courses,
      selectedCourseId: selectedCourseId,
      onChanged: onCourseChanged,
    );

    if (isWide) {
      return Row(
        children: [
          Expanded(flex: 3, child: searchBox),
          const SizedBox(width: 10),
          Expanded(flex: 2, child: courseDropdown),
        ],
      );
    }

    return Column(
      children: [
        searchBox,
        const SizedBox(height: 8),
        courseDropdown,
      ],
    );
  }
}

class _SwipeActionBackground extends StatelessWidget {
  final Alignment alignment;
  final Color color;
  final IconData icon;
  final String label;

  const _SwipeActionBackground({
    required this.alignment,
    required this.color,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final TaskItem task;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<TaskStatus> onStatusChanged;

  const _TaskCard({
    required this.task,
    required this.onEdit,
    required this.onDelete,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    final overdue = task.isOverdue();
    final isDone = task.status == TaskStatus.completed;
    final description = task.description ?? '';
    final classSuffix = (task.courseClassName ?? '').isNotEmpty
        ? ' • ${task.courseClassName}'
        : '';

    return LiquidGlassContainer(
      onTap: onEdit,
      pressScale: 0.96,
      padding: const EdgeInsets.all(14),
      borderColor: overdue ? const Color(0xFFFCA5A5) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        decoration: isDone ? TextDecoration.lineThrough : null,
                        shadows: const [
                          Shadow(color: Colors.black45, blurRadius: 6),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${task.courseCode ?? ''} ${task.courseName ?? ''}$classSuffix'
                          .trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF7DD3FC),
                        shadows: [Shadow(color: Colors.black45, blurRadius: 6)],
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<TaskStatus>(
                tooltip: 'Ubah status penilaian',
                color: const Color(0xFF181C23),
                onSelected: onStatusChanged,
                itemBuilder: (_) => TaskStatus.values
                    .map(
                      (s) => PopupMenuItem<TaskStatus>(
                        value: s,
                        child: Text(
                          s.label,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    )
                    .toList(),
                child: _StatusLabel(status: task.status),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _MetaChip(label: task.taskType.label),
              _MetaChip(
                label: 'Bobot ${task.weightPercent.toStringAsFixed(0)}%',
              ),
              _MetaChip(
                label: 'Dinilai ${task.gradedCount}/${task.totalStudents} Mhs',
              ),
            ],
          ),
          if (description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                color: Colors.white.withValues(alpha: 0.88),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                Icons.schedule,
                size: 16,
                color: overdue ? const Color(0xFFFCA5A5) : Colors.white70,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Deadline: ${formatDateTimeId(task.dueDate)}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: overdue ? FontWeight.w700 : FontWeight.w500,
                    color: overdue ? const Color(0xFFFCA5A5) : Colors.white70,
                  ),
                ),
              ),
              if (overdue)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0x88B91C1C),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFCA5A5)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        size: 14,
                        color: Colors.white,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Tenggat Lewat',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          Divider(height: 16, color: Colors.white.withValues(alpha: 0.18)),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: onEdit,
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Ubah'),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: onDelete,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFFCA5A5),
                ),
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('Hapus'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final String label;

  const _MetaChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _StatusLabel extends StatelessWidget {
  final TaskStatus status;

  const _StatusLabel({required this.status});

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = switch (status) {
      TaskStatus.pending => (
          const Color(0x5592400E),
          const Color(0xFFFDE68A),
          const Color(0xFFFBBF24),
        ),
      TaskStatus.completed => (
          const Color(0x55166534),
          const Color(0xFFBBF7D0),
          const Color(0xFF4ADE80),
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            status.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
          const SizedBox(width: 4),
          Icon(Icons.arrow_drop_down, size: 16, color: fg),
        ],
      ),
    );
  }
}
