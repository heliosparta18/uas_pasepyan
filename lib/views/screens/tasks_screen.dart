import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/course.dart';
import '../../models/task_item.dart';
import '../../utils/date_formatter.dart';
import '../../viewmodels/course_viewmodel.dart';
import '../../viewmodels/task_viewmodel.dart';
import '../../viewmodels/view_state.dart';
import '../widgets/summary_bar.dart';
import '../widgets/task_form_sheet.dart';

class TasksScreen extends StatefulWidget {
  final VoidCallback onNavigateToCourses;

  const TasksScreen({
    super.key,
    required this.onNavigateToCourses,
  });

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openTaskForm({
    required List<Course> courses,
    TaskItem? task,
  }) async {
    if (courses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Tambahkan minimal satu mata kuliah sebelum membuat tugas.',
          ),
          action: SnackBarAction(
            label: 'Buka Mata Kuliah',
            onPressed: widget.onNavigateToCourses,
          ),
        ),
      );
      return;
    }

    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: const Color(0xFFF6F5F0),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => TaskFormSheet(
        courses: courses,
        initialTask: task,
      ),
    );
  }

  Future<void> _confirmDeleteTask(TaskItem task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Tugas?'),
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

    if (confirmed != true || !mounted || task.id == null) return;

    final error = await context.read<TaskViewModel>().deleteTask(task.id!);
    if (!mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tugas berhasil dihapus.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final taskVm = context.watch<TaskViewModel>();
    final courseVm = context.watch<CourseViewModel>();
    final courses = courseVm.courses;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Tugas Kuliah'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Column(
              children: [
                SummaryBar(summary: taskVm.summary),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchController,
                  onChanged: taskVm.setSearchQuery,
                  decoration: InputDecoration(
                    hintText: 'Cari judul tugas atau mata kuliah...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: taskVm.searchQuery.isNotEmpty
                        ? IconButton(
                            tooltip: 'Hapus pencarian',
                            onPressed: () {
                              _searchController.clear();
                              taskVm.setSearchQuery('');
                            },
                            icon: const Icon(Icons.clear),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 10),
                _FilterBar(
                  courses: courses,
                  selectedCourseId: taskVm.selectedCourseId,
                  selectedStatus: taskVm.selectedStatus,
                  onCourseChanged: taskVm.setCourseFilter,
                  onStatusChanged: taskVm.setStatusFilter,
                ),
              ],
            ),
          ),
          Expanded(
            child: _buildTaskBody(taskVm, courses),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openTaskForm(courses: courses),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Tugas'),
      ),
    );
  }

  Widget _buildTaskBody(TaskViewModel taskVm, List<Course> courses) {
    switch (taskVm.state) {
      case ViewState.initial:
      case ViewState.loading:
        return const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 12),
              Text('Memuat daftar tugas...'),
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
                const Icon(
                  Icons.error_outline,
                  size: 40,
                  color: Color(0xFFB91C1C),
                ),
                const SizedBox(height: 12),
                Text(
                  taskVm.errorMessage ?? 'Terjadi kesalahan saat memuat data.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: taskVm.loadTasks,
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        );
      case ViewState.empty:
        if (taskVm.hasActiveFilters) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Tidak ada tugas yang cocok dengan filter saat ini.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, color: Color(0xFF4B5260)),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () {
                      _searchController.clear();
                      taskVm.clearFilters();
                    },
                    child: const Text('Reset Filter'),
                  ),
                ],
              ),
            ),
          );
        }
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.assignment_outlined,
                  size: 44,
                  color: Color(0xFF4B5260),
                ),
                const SizedBox(height: 12),
                Text(
                  courses.isEmpty
                      ? 'Belum ada mata kuliah dan tugas.\nTambahkan mata kuliah terlebih dahulu.'
                      : 'Belum ada tugas kuliah.\nTekan tombol Tambah Tugas untuk mencatat tenggat baru.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 15, color: Color(0xFF4B5260)),
                ),
                if (courses.isEmpty) ...[
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: widget.onNavigateToCourses,
                    child: const Text('Tambah Mata Kuliah'),
                  ),
                ],
              ],
            ),
          ),
        );
      case ViewState.loaded:
        return RefreshIndicator(
          onRefresh: taskVm.loadTasks,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
            itemCount: taskVm.tasks.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final task = taskVm.tasks[index];
              return _TaskCard(
                task: task,
                onEdit: () => _openTaskForm(courses: courses, task: task),
                onDelete: () => _confirmDeleteTask(task),
                onStatusChanged: (status) =>
                    taskVm.updateTaskStatus(task, status),
              );
            },
          ),
        );
    }
  }
}

class _FilterBar extends StatelessWidget {
  final List<Course> courses;
  final int? selectedCourseId;
  final TaskStatus? selectedStatus;
  final ValueChanged<int?> onCourseChanged;
  final ValueChanged<TaskStatus?> onStatusChanged;

  const _FilterBar({
    required this.courses,
    required this.selectedCourseId,
    required this.selectedStatus,
    required this.onCourseChanged,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<int?>(
          initialValue: selectedCourseId,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Filter Mata Kuliah',
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
          items: [
            const DropdownMenuItem<int?>(
              value: null,
              child: Text('Semua Mata Kuliah'),
            ),
            ...courses.map(
              (c) => DropdownMenuItem<int?>(
                value: c.id,
                child: Text(
                  '${c.code} - ${c.name}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
          onChanged: onCourseChanged,
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('Semua'),
                selected: selectedStatus == null,
                onSelected: (_) => onStatusChanged(null),
              ),
              const SizedBox(width: 8),
              ...TaskStatus.values.map(
                (status) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(status.label),
                    selected: selectedStatus == status,
                    onSelected: (_) => onStatusChanged(
                      selectedStatus == status ? null : status,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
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
    final isDone = task.status == TaskStatus.done;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: overdue ? const Color(0xFFB91C1C) : const Color(0xFFE2E0D8),
          width: overdue ? 1.5 : 1,
        ),
      ),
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
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1A1D23),
                        decoration:
                            isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${task.courseCode ?? ''} ${task.courseName ?? ''}'.trim(),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0F5C4D),
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<TaskStatus>(
                tooltip: 'Ubah status',
                onSelected: onStatusChanged,
                itemBuilder: (_) => TaskStatus.values
                    .map(
                      (s) => PopupMenuItem<TaskStatus>(
                        value: s,
                        child: Text(s.label),
                      ),
                    )
                    .toList(),
                child: _StatusLabel(status: task.status),
              ),
            ],
          ),
          if (task.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              task.description,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF4B5260),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                Icons.schedule,
                size: 16,
                color: overdue
                    ? const Color(0xFFB91C1C)
                    : const Color(0xFF4B5260),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Tenggat: ${formatDateTimeId(task.dueDate)}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: overdue ? FontWeight.w700 : FontWeight.w500,
                    color: overdue
                        ? const Color(0xFFB91C1C)
                        : const Color(0xFF4B5260),
                  ),
                ),
              ),
              if (overdue)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFB91C1C)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        size: 14,
                        color: Color(0xFF991B1B),
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Terlambat',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF991B1B),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const Divider(height: 18, color: Color(0xFFEAE8E1)),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Ubah'),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: onDelete,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFB91C1C),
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

class _StatusLabel extends StatelessWidget {
  final TaskStatus status;

  const _StatusLabel({required this.status});

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = switch (status) {
      TaskStatus.todo => (
          const Color(0xFFF3F4F6),
          const Color(0xFF374151),
          const Color(0xFFD1D5DB),
        ),
      TaskStatus.inProgress => (
          const Color(0xFFFEF3C7),
          const Color(0xFF92400E),
          const Color(0xFFD97706),
        ),
      TaskStatus.done => (
          const Color(0xFFDCFCE7),
          const Color(0xFF166534),
          const Color(0xFF16A34A),
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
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
