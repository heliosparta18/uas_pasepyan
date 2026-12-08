import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../main.dart';
import '../../models/bap_meeting.dart';
import '../../models/course.dart';
import '../../models/course_material.dart';
import '../../models/student.dart';
import '../../models/student_grade.dart';
import '../../models/task_item.dart';
import '../../utils/date_formatter.dart';
import '../../viewmodels/portal_viewmodel.dart';
import '../../viewmodels/task_viewmodel.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/task_form_sheet.dart';

class CourseDetailScreen extends StatefulWidget {
  final Course course;
  final int initialTabIndex;

  const CourseDetailScreen({
    super.key,
    required this.course,
    this.initialTabIndex = 0,
  });

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  late int _tabIndex;

  static const _tabs = [
    'Tugas',
    'Mahasiswa & Nilai',
    'Presensi & BAP',
    'Materi & Info',
  ];

  @override
  void initState() {
    super.initState();
    _tabIndex = widget.initialTabIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.course.id != null) {
        context.read<PortalViewModel>().loadCoursePortal(widget.course.id!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final course = widget.course;
    final portal = context.watch<PortalViewModel>();
    final allTasks = context.watch<TaskViewModel>().tasks;
    final courseTasks =
        allTasks.where((t) => t.courseId == course.id).toList();

    return LiquidGlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                    child: LiquidGlassContainer(
                      borderRadius: 22,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              IconButton(
                                tooltip: 'Kembali',
                                color: Colors.white,
                                onPressed: () => Navigator.of(context).pop(),
                                icon: const Icon(Icons.arrow_back_rounded),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${course.code}${course.className.isNotEmpty ? ' • ${course.className}' : ''} • ${course.sks} SKS',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF7DD3FC),
                                      ),
                                    ),
                                    Text(
                                      course.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              GlassThemeToggle(
                                themeModeNotifier: themeModeNotifier,
                              ),
                            ],
                          ),
                          if (course.scheduleLabel.isNotEmpty ||
                              course.semester.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Padding(
                              padding: const EdgeInsets.only(left: 12),
                              child: Text(
                                [
                                  course.semester,
                                  course.scheduleLabel,
                                ].where((e) => e.isNotEmpty).join(' • '),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: List.generate(_tabs.length, (i) {
                          final selected = i == _tabIndex;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: LiquidGlassContainer(
                              borderRadius: 14,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 9,
                              ),
                              tintColor: selected
                                  ? Colors.white.withValues(alpha: 0.28)
                                  : null,
                              borderColor: selected
                                  ? const Color(0xFF7DD3FC)
                                  : null,
                              onTap: () => setState(() => _tabIndex = i),
                              child: Text(
                                _tabs[i],
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: portal.isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          )
                        : AnimatedSwitcher(
                            duration: const Duration(milliseconds: 280),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            child: KeyedSubtree(
                              key: ValueKey('detail-tab-$_tabIndex'),
                              child: _buildTabBody(
                                context,
                                course,
                                courseTasks,
                                portal,
                              ),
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

  Widget _buildTabBody(
    BuildContext context,
    Course course,
    List<TaskItem> courseTasks,
    PortalViewModel portal,
  ) {
    switch (_tabIndex) {
      case 0:
        return _TasksWeightTab(course: course, courseTasks: courseTasks);
      case 1:
        return _GradebookTab(
          course: course,
          courseTasks: courseTasks,
          portal: portal,
        );
      case 2:
        return _BapAttendanceTab(course: course, portal: portal);
      default:
        return _MaterialsTab(course: course, portal: portal);
    }
  }
}

class _TasksWeightTab extends StatelessWidget {
  final Course course;
  final List<TaskItem> courseTasks;

  const _TasksWeightTab({
    required this.course,
    required this.courseTasks,
  });

  @override
  Widget build(BuildContext context) {
    final totalWeight =
        courseTasks.fold<double>(0, (sum, t) => sum + t.weightPercent);
    final weightMismatch = (totalWeight - 100).abs() > 0.1;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        LiquidGlassContainer(
          padding: const EdgeInsets.all(14),
          borderColor: weightMismatch
              ? const Color(0xFFFCD34D)
              : const Color(0xFF4ADE80),
          child: Row(
            children: [
              Icon(
                weightMismatch
                    ? Icons.warning_amber_rounded
                    : Icons.check_circle_outline,
                color: weightMismatch
                    ? const Color(0xFFFCD34D)
                    : const Color(0xFF86EFAC),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  weightMismatch
                      ? 'Total bobot evaluasi saat ini ${totalWeight.toStringAsFixed(0)}% (target 100%).'
                      : 'Total bobot evaluasi pas 100%.',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
              FilledButton.icon(
                onPressed: () {
                  showModalBottomSheet<bool>(
                    context: context,
                    isScrollControlled: true,
                    useSafeArea: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => TaskFormSheet(
                      courses: [course],
                      preselectedCourseId: course.id,
                    ),
                  );
                },
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Tambah'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (courseTasks.isEmpty)
          LiquidGlassContainer(
            padding: const EdgeInsets.all(24),
            child: const Text(
              'Belum ada tugas atau evaluasi pada mata kuliah ini.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70),
            ),
          )
        else
          ...courseTasks.map(
            (task) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: LiquidGlassContainer(
                onTap: () {
                  showModalBottomSheet<bool>(
                    context: context,
                    isScrollControlled: true,
                    useSafeArea: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => TaskFormSheet(
                      courses: [course],
                      initialTask: task,
                    ),
                  );
                },
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${task.taskType.label} • Bobot ${task.weightPercent.toStringAsFixed(0)}% • Deadline ${formatDateTimeId(task.dueDate)}',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      task.status.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: task.status == TaskStatus.completed
                            ? const Color(0xFF86EFAC)
                            : const Color(0xFFFDE68A),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _GradebookTab extends StatelessWidget {
  final Course course;
  final List<TaskItem> courseTasks;
  final PortalViewModel portal;

  const _GradebookTab({
    required this.course,
    required this.courseTasks,
    required this.portal,
  });

  Future<void> _showAddStudentDialog(BuildContext context) async {
    final nimCtrl = TextEditingController();
    final namaCtrl = TextEditingController();
    final bulkCtrl = TextEditingController();
    var bulkMode = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(bulkMode ? 'Tempel Daftar Mahasiswa' : 'Tambah Mahasiswa'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Mode Tempel Massal (NIM - Nama)'),
                  value: bulkMode,
                  onChanged: (v) => setState(() => bulkMode = v),
                ),
                if (bulkMode)
                  TextField(
                    controller: bulkCtrl,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      labelText: 'Satu mahasiswa per baris',
                      hintText: '362358302001 - Budi Santoso\n362358302002 - Siti Aminah',
                    ),
                  )
                else ...[
                  TextField(
                    controller: nimCtrl,
                    decoration: const InputDecoration(labelText: 'NIM *'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: namaCtrl,
                    decoration: const InputDecoration(labelText: 'Nama Lengkap *'),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                if (course.id == null) return;
                if (bulkMode) {
                  await portal.bulkAddStudents(
                    course.id!,
                    bulkCtrl.text,
                    defaultKelas: course.className,
                  );
                } else if (nimCtrl.text.trim().isNotEmpty &&
                    namaCtrl.text.trim().isNotEmpty) {
                  await portal.addStudent(
                    course.id!,
                    nim: nimCtrl.text,
                    nama: namaCtrl.text,
                    kelas: course.className,
                  );
                }
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showGradeEditor(
    BuildContext context,
    Mahasiswa student,
  ) async {
    if (courseTasks.isEmpty) {
      await showLiquidGlassAlert(
        context,
        title: 'Belum Ada Penugasan',
        message: 'Tambahkan minimal satu tugas pada mata kuliah ini untuk mengisi nilai.',
      );
      return;
    }

    var selectedTask = courseTasks.first;
    final existing = portal.findGrade(student.id!, selectedTask.id!);
    final scoreCtrl = TextEditingController(
      text: existing?.score?.toStringAsFixed(0) ?? '',
    );
    final feedbackCtrl = TextEditingController(text: existing?.feedback ?? '');
    var status = existing?.status ?? SubmissionStatus.sudahKumpul;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text('Nilai: ${student.nama}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int>(
                  initialValue: selectedTask.id,
                  dropdownColor: const Color(0xFF181C23),
                  decoration: const InputDecoration(labelText: 'Pilih Tugas'),
                  items: courseTasks
                      .map(
                        (t) => DropdownMenuItem<int>(
                          value: t.id,
                          child: Text(
                            '${t.title} (${t.weightPercent.toStringAsFixed(0)}%)',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val == null) return;
                    selectedTask =
                        courseTasks.firstWhere((t) => t.id == val);
                    final g = portal.findGrade(student.id!, selectedTask.id!);
                    scoreCtrl.text = g?.score?.toStringAsFixed(0) ?? '';
                    feedbackCtrl.text = g?.feedback ?? '';
                    setState(() {
                      status = g?.status ?? SubmissionStatus.sudahKumpul;
                    });
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: scoreCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Skor (0-100)'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<SubmissionStatus>(
                  initialValue: status,
                  dropdownColor: const Color(0xFF181C23),
                  decoration: const InputDecoration(labelText: 'Status Kumpul'),
                  items: SubmissionStatus.values
                      .map(
                        (s) => DropdownMenuItem<SubmissionStatus>(
                          value: s,
                          child: Text(s.label),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => status = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: feedbackCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Catatan Feedback'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                final score = double.tryParse(scoreCtrl.text.trim());
                await portal.saveStudentGrade(
                  course.id!,
                  NilaiTugas(
                    studentId: student.id!,
                    taskId: selectedTask.id!,
                    score: score?.clamp(0.0, 100.0),
                    feedback: feedbackCtrl.text.trim(),
                    status: status,
                  ),
                );
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Simpan Nilai'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final analytics = portal.computeClassAnalytics(courseTasks);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        LiquidGlassContainer(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 14,
                      runSpacing: 6,
                      children: [
                        Text(
                          'Rata-rata: ${analytics.average.toStringAsFixed(1)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          'Tertinggi: ${analytics.highest.toStringAsFixed(1)}',
                          style: const TextStyle(
                            color: Color(0xFF86EFAC),
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          'Terendah: ${analytics.lowest.toStringAsFixed(1)}',
                          style: const TextStyle(
                            color: Color(0xFFFCA5A5),
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          'Lulus: ${analytics.passRatePercent.toStringAsFixed(0)}%',
                          style: const TextStyle(
                            color: Color(0xFF7DD3FC),
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: () => _showAddStudentDialog(context),
                    icon: const Icon(Icons.person_add_alt_1, size: 18),
                    label: const Text('Tambah Mahasiswa'),
                  ),
                  OutlinedButton.icon(
                    onPressed: portal.students.isEmpty
                        ? null
                        : () async {
                            final csv =
                                portal.buildGradebookCsv(course, courseTasks);
                            await Clipboard.setData(ClipboardData(text: csv));
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Rekap nilai CSV disalin ke clipboard.',
                                ),
                              ),
                            );
                          },
                    icon: const Icon(Icons.copy_all_outlined, size: 18),
                    label: const Text('Salin Rekap CSV'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (portal.students.isEmpty)
          LiquidGlassContainer(
            padding: const EdgeInsets.all(24),
            child: const Text(
              'Belum ada mahasiswa di kelas ini.\nGunakan "Tambah Mahasiswa" atau tempel daftar NIM - Nama.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70),
            ),
          )
        else
          ...portal.students.map((student) {
            final na = portal.computeFinalScore(student.id!, courseTasks);
            final huruf = PortalViewModel.letterGrade(na);
            final hadirPct = portal.attendancePercent(student.id!);
            final lowAttendance = hadirPct < 75.0;

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: LiquidGlassContainer(
                onTap: () => _showGradeEditor(context, student),
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            student.nama,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'NIM ${student.nim} • Hadir ${hadirPct.toStringAsFixed(0)}%${lowAttendance ? ' (<75%)' : ''}',
                            style: TextStyle(
                              fontSize: 12,
                              color: lowAttendance
                                  ? const Color(0xFFFCA5A5)
                                  : Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'NA ${na.toStringAsFixed(1)} ($huruf)',
                          style: const TextStyle(
                            color: Color(0xFF86EFAC),
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                        const Text(
                          'Ketuk untuk nilai',
                          style: TextStyle(color: Colors.white54, fontSize: 11),
                        ),
                      ],
                    ),
                    IconButton(
                      tooltip: 'Hapus mahasiswa',
                      color: const Color(0xFFFCA5A5),
                      onPressed: () =>
                          portal.deleteStudent(course.id!, student.id!),
                      icon: const Icon(Icons.delete_outline, size: 20),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _BapAttendanceTab extends StatelessWidget {
  final Course course;
  final PortalViewModel portal;

  const _BapAttendanceTab({
    required this.course,
    required this.portal,
  });

  Future<void> _showMeetingForm(BuildContext context,
      {PertemuanBap? existing}) async {
    final topicCtrl = TextEditingController(text: existing?.topic ?? '');
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    var meetingNumber =
        existing?.meetingNumber ?? (portal.meetings.length + 1).clamp(1, 16);
    var method = existing?.method ?? MeetingMethod.luring;
    var date = existing?.date ?? DateTime.now();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(existing == null ? 'Tambah BAP Pertemuan' : 'Ubah BAP'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        initialValue: meetingNumber,
                        dropdownColor: const Color(0xFF181C23),
                        decoration:
                            const InputDecoration(labelText: 'Pertemuan Ke-'),
                        items: List.generate(
                          16,
                          (i) => DropdownMenuItem(
                            value: i + 1,
                            child: Text('Pertemuan ${i + 1}'),
                          ),
                        ),
                        onChanged: (v) {
                          if (v != null) setState(() => meetingNumber = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<MeetingMethod>(
                        initialValue: method,
                        dropdownColor: const Color(0xFF181C23),
                        decoration: const InputDecoration(labelText: 'Metode'),
                        items: MeetingMethod.values
                            .map(
                              (m) => DropdownMenuItem(
                                value: m,
                                child: Text(m.label),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => method = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: topicCtrl,
                  decoration: const InputDecoration(labelText: 'Topik Materi *'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: notesCtrl,
                  maxLines: 2,
                  decoration:
                      const InputDecoration(labelText: 'Catatan Perkuliahan'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                if (topicCtrl.text.trim().isEmpty || course.id == null) return;
                await portal.saveMeeting(
                  PertemuanBap(
                    id: existing?.id,
                    courseId: course.id!,
                    meetingNumber: meetingNumber,
                    date: date,
                    topic: topicCtrl.text.trim(),
                    method: method,
                    notes: notesCtrl.text.trim(),
                  ),
                );
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Simpan BAP'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAttendanceChecklist(
    BuildContext context,
    PertemuanBap meeting,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Consumer<PortalViewModel>(
        builder: (sheetCtx, vm, _) => Padding(
          padding: const EdgeInsets.all(12),
          child: LiquidGlassContainer(
            borderRadius: 24,
            blurSigma: 14,
            tintColor: const Color(0xCC141820),
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Presensi Pertemuan ${meeting.meetingNumber}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: vm.students.isEmpty
                          ? null
                          : () => vm.markAllPresent(course.id!, meeting.id!),
                      icon: const Icon(Icons.done_all, size: 18),
                      label: const Text('Semua Hadir'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (vm.students.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'Tambahkan mahasiswa di tab Mahasiswa & Nilai terlebih dahulu.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 360),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: vm.students.length,
                      itemBuilder: (_, idx) {
                        final s = vm.students[idx];
                        final st = vm.attendanceFor(meeting.id!, s.id!);
                        return ListTile(
                          dense: true,
                          title: Text(
                            s.nama,
                            style: const TextStyle(color: Colors.white),
                          ),
                          subtitle: Text(
                            s.nim,
                            style: const TextStyle(color: Colors.white60),
                          ),
                          trailing: DropdownButton<AttendanceStatus>(
                            value: st,
                            dropdownColor: const Color(0xFF181C23),
                            style: const TextStyle(color: Colors.white),
                            underline: const SizedBox.shrink(),
                            items: AttendanceStatus.values
                                .map(
                                  (a) => DropdownMenuItem(
                                    value: a,
                                    child: Text(a.label),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                vm.setAttendance(
                                  course.id!,
                                  meeting.id!,
                                  s.id!,
                                  val,
                                );
                              }
                            },
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        LiquidGlassContainer(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${portal.meetings.length}/16 Pertemuan Tercatat',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              FilledButton.icon(
                onPressed: () => _showMeetingForm(context),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Catat BAP'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (portal.meetings.isEmpty)
          LiquidGlassContainer(
            padding: const EdgeInsets.all(24),
            child: const Text(
              'Belum ada Berita Acara Perkuliahan (BAP).\nTekan "Catat BAP" untuk mencatat pertemuan 1-16.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70),
            ),
          )
        else
          ...portal.meetings.map(
            (m) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: LiquidGlassContainer(
                onTap: () => _showAttendanceChecklist(context, m),
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pertemuan ${m.meetingNumber} • ${m.method.label}',
                            style: const TextStyle(
                              color: Color(0xFF7DD3FC),
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            m.topic,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            formatDateId(m.date),
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => _showAttendanceChecklist(context, m),
                      child: const Text('Presensi'),
                    ),
                    IconButton(
                      color: const Color(0xFFFCA5A5),
                      onPressed: () => portal.deleteMeeting(course.id!, m.id!),
                      icon: const Icon(Icons.delete_outline, size: 20),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _MaterialsTab extends StatelessWidget {
  final Course course;
  final PortalViewModel portal;

  const _MaterialsTab({
    required this.course,
    required this.portal,
  });

  Future<void> _showAddAnnouncement(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final contentCtrl = TextEditingController();
    var pinned = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Buat Pengumuman Kelas'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Judul *'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: contentCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Isi Pengumuman *'),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Sematkan di atas'),
                value: pinned,
                onChanged: (v) => setState(() => pinned = v ?? false),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty ||
                    contentCtrl.text.trim().isEmpty) {
                  return;
                }
                await portal.addAnnouncement(
                  Pengumuman(
                    courseId: course.id!,
                    title: titleCtrl.text.trim(),
                    content: contentCtrl.text.trim(),
                    isPinned: pinned,
                    createdAt: DateTime.now(),
                  ),
                );
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Posting'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddMaterial(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final urlCtrl = TextEditingController();
    var meetingNum = 1;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Tambah Tautan Materi'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Judul Materi *'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: urlCtrl,
                decoration: const InputDecoration(
                  labelText: 'URL / Tautan *',
                  hintText: 'https://drive.google.com/...',
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<int>(
                initialValue: meetingNum,
                dropdownColor: const Color(0xFF181C23),
                decoration: const InputDecoration(labelText: 'Pertemuan Ke-'),
                items: List.generate(
                  16,
                  (i) => DropdownMenuItem(
                    value: i + 1,
                    child: Text('Pertemuan ${i + 1}'),
                  ),
                ),
                onChanged: (v) {
                  if (v != null) setState(() => meetingNum = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty ||
                    urlCtrl.text.trim().isEmpty) {
                  return;
                }
                await portal.addMaterial(
                  MateriKuliah(
                    courseId: course.id!,
                    title: titleCtrl.text.trim(),
                    url: urlCtrl.text.trim(),
                    meetingNumber: meetingNum,
                    createdAt: DateTime.now(),
                  ),
                );
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        LiquidGlassContainer(
          padding: const EdgeInsets.all(14),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: () => _showAddAnnouncement(context),
                icon: const Icon(Icons.campaign_outlined, size: 18),
                label: const Text('Pengumuman'),
              ),
              OutlinedButton.icon(
                onPressed: () => _showAddMaterial(context),
                icon: const Icon(Icons.link, size: 18),
                label: const Text('Tautan Materi'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (portal.announcements.isNotEmpty) ...[
          const Text(
            'Pengumuman Kelas',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          ...portal.announcements.map(
            (a) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: LiquidGlassContainer(
                padding: const EdgeInsets.all(14),
                borderColor: a.isPinned ? const Color(0xFFFCD34D) : null,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              if (a.isPinned) ...[
                                const Icon(
                                  Icons.push_pin,
                                  size: 14,
                                  color: Color(0xFFFCD34D),
                                ),
                                const SizedBox(width: 6),
                              ],
                              Expanded(
                                child: Text(
                                  a.title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            a.content,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      color: const Color(0xFFFCA5A5),
                      onPressed: () =>
                          portal.deleteAnnouncement(course.id!, a.id!),
                      icon: const Icon(Icons.delete_outline, size: 20),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        if (portal.materials.isNotEmpty) ...[
          const SizedBox(height: 6),
          const Text(
            'Tautan Materi Kuliah',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          ...portal.materials.map(
            (m) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: LiquidGlassContainer(
                onTap: () async {
                  await Clipboard.setData(ClipboardData(text: m.url));
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Tautan materi disalin ke clipboard.'),
                    ),
                  );
                },
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Icon(Icons.link, color: Color(0xFF7DD3FC)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pertemuan ${m.meetingNumber} • ${m.title}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            m.url,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      color: const Color(0xFFFCA5A5),
                      onPressed: () =>
                          portal.deleteMaterial(course.id!, m.id!),
                      icon: const Icon(Icons.delete_outline, size: 20),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        if (portal.announcements.isEmpty && portal.materials.isEmpty)
          LiquidGlassContainer(
            padding: const EdgeInsets.all(24),
            child: const Text(
              'Belum ada pengumuman atau tautan materi.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70),
            ),
          ),
      ],
    );
  }
}
