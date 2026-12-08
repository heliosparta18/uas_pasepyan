import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/course.dart';
import '../../models/task_item.dart';
import '../../utils/date_formatter.dart';
import '../../viewmodels/task_viewmodel.dart';
import 'liquid_glass.dart';

class TaskFormSheet extends StatefulWidget {
  final List<Course> courses;
  final TaskItem? initialTask;
  final int? preselectedCourseId;

  const TaskFormSheet({
    super.key,
    required this.courses,
    this.initialTask,
    this.preselectedCourseId,
  });

  @override
  State<TaskFormSheet> createState() => _TaskFormSheetState();
}

class _TaskFormSheetState extends State<TaskFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late final TextEditingController _weightController;
  late final TextEditingController _gradedController;
  late final TextEditingController _totalStudentsController;

  late int _selectedCourseId;
  late DateTime _selectedDueDate;
  late TaskStatus _selectedStatus;
  late TaskType _selectedType;

  bool _isSaving = false;
  String? _submitError;

  bool get _isEditing => widget.initialTask != null;

  @override
  void initState() {
    super.initState();
    final task = widget.initialTask;
    _titleController = TextEditingController(text: task?.title ?? '');
    _descController = TextEditingController(text: task?.description ?? '');
    _weightController = TextEditingController(
      text: (task?.weightPercent ?? 15.0).toStringAsFixed(0),
    );
    _gradedController =
        TextEditingController(text: '${task?.gradedCount ?? 0}');
    _totalStudentsController =
        TextEditingController(text: '${task?.totalStudents ?? 30}');

    _selectedCourseId = task?.courseId ??
        widget.preselectedCourseId ??
        widget.courses.first.id!;
    _selectedDueDate = task?.dueDate ??
        DateTime.now().add(const Duration(days: 3)).copyWith(
              hour: 23,
              minute: 59,
              second: 0,
              millisecond: 0,
            );
    _selectedStatus = task?.status ?? TaskStatus.pending;
    _selectedType = task?.taskType ?? TaskType.tugasMandiri;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _weightController.dispose();
    _gradedController.dispose();
    _totalStudentsController.dispose();
    super.dispose();
  }

  double _projectedTotalWeight(List<TaskItem> allTasks) {
    final currentWeight = double.tryParse(_weightController.text.trim()) ?? 0.0;
    var sum = 0.0;
    for (final t in allTasks) {
      if (t.courseId == _selectedCourseId && t.id != widget.initialTask?.id) {
        sum += t.weightPercent;
      }
    }
    return sum + currentWeight;
  }

  Future<void> _pickDueDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDueDate),
    );
    if (!mounted) return;

    setState(() {
      _selectedDueDate = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime?.hour ?? _selectedDueDate.hour,
        pickedTime?.minute ?? _selectedDueDate.minute,
      );
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
      _submitError = null;
    });

    final weight =
        (double.tryParse(_weightController.text.trim()) ?? 10.0).clamp(0.0, 100.0);
    final totalStudents =
        (int.tryParse(_totalStudentsController.text.trim()) ?? 30).clamp(1, 500);
    final gradedCount =
        (int.tryParse(_gradedController.text.trim()) ?? 0).clamp(0, totalStudents);

    final error = await context.read<TaskViewModel>().saveTask(
          id: widget.initialTask?.id,
          courseId: _selectedCourseId,
          title: _titleController.text,
          description: _descController.text,
          dueDate: _selectedDueDate,
          status: _selectedStatus,
          taskType: _selectedType,
          weightPercent: weight,
          gradedCount: gradedCount,
          totalStudents: totalStudents,
        );

    if (!mounted) return;

    if (error != null) {
      setState(() {
        _isSaving = false;
        _submitError = error;
      });
      return;
    }

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final allTasks = context.watch<TaskViewModel>().tasks;
    final projectedWeight = _projectedTotalWeight(allTasks);
    final weightMismatch = (projectedWeight - 100.0).abs() > 0.1;

    return Padding(
      padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + bottomInset),
      child: LiquidGlassContainer(
        borderRadius: 24,
        blurSigma: 14,
        tintColor: const Color(0xCC141820),
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _isEditing
                            ? 'Ubah Penugasan'
                            : 'Tambah Penugasan Baru',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Tutup',
                      color: Colors.white,
                      onPressed: _isSaving
                          ? null
                          : () => Navigator.of(context).pop(false),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                if (!_isEditing) ...[
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _TaskPresetChip(
                          label: 'Tugas Praktikum (15%)',
                          onTap: () => setState(() {
                            _titleController.text =
                                'Praktikum Implementasi Modul';
                            _selectedType = TaskType.praktikum;
                            _weightController.text = '15';
                            _selectedDueDate =
                                DateTime.now().add(const Duration(days: 7));
                            _descController.text =
                                'Rubrik: Kelengkapan fitur (50%), Kerapian kode (30%), Laporan singkat (20%).';
                          }),
                        ),
                        _TaskPresetChip(
                          label: 'Proyek PBL (30%)',
                          onTap: () => setState(() {
                            _titleController.text = 'Proyek Kelompok PBL';
                            _selectedType = TaskType.tugasKelompok;
                            _weightController.text = '30';
                            _selectedDueDate =
                                DateTime.now().add(const Duration(days: 7));
                            _descController.text =
                                'Rubrik: Arsitektur & fitur (40%), Demo produk (30%), Dokumentasi & tes (30%).';
                          }),
                        ),
                        _TaskPresetChip(
                          label: 'Kuis Mingguan (10%)',
                          onTap: () => setState(() {
                            _titleController.text = 'Kuis Evaluasi Mingguan';
                            _selectedType = TaskType.kuis;
                            _weightController.text = '10';
                            _selectedDueDate =
                                DateTime.now().add(const Duration(days: 7));
                            _descController.text =
                                'Rubrik: Ketepatan konsep (60%), Analisis studi kasus (40%).';
                          }),
                        ),
                        _TaskPresetChip(
                          label: 'UTS / UAS (25%)',
                          onTap: () => setState(() {
                            _titleController.text = 'Ujian Praktik Semester';
                            _selectedType = TaskType.uts;
                            _weightController.text = '25';
                            _selectedDueDate =
                                DateTime.now().add(const Duration(days: 7));
                            _descController.text =
                                'Rubrik: Solusi fungsional (50%), Kualitas kode & SQL (30%), Pengujian (20%).';
                          }),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                if (_submitError != null) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0x66B91C1C),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFFCA5A5)),
                    ),
                    child: Text(
                      _submitError!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                DropdownButtonFormField<int>(
                  initialValue: _selectedCourseId,
                  dropdownColor: const Color(0xFF181C23),
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Mata Kuliah *',
                  ),
                  items: widget.courses
                      .map(
                        (c) => DropdownMenuItem<int>(
                          value: c.id,
                          child: Text(
                            c.className.isNotEmpty
                                ? '${c.code} - ${c.name} (${c.className})'
                                : '${c.code} - ${c.name}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedCourseId = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _titleController,
                  style: const TextStyle(color: Colors.white),
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Judul Penugasan *',
                    hintText: 'Contoh: Proyek Akhir Aplikasi Offline',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Judul penugasan wajib diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<TaskType>(
                        initialValue: _selectedType,
                        dropdownColor: const Color(0xFF181C23),
                        style: const TextStyle(color: Colors.white),
                        decoration:
                            const InputDecoration(labelText: 'Kategori'),
                        items: TaskType.values
                            .map(
                              (t) => DropdownMenuItem<TaskType>(
                                value: t,
                                child: Text(
                                  t.label,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedType = val);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _weightController,
                        style: const TextStyle(color: Colors.white),
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Bobot (%)',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: weightMismatch
                        ? const Color(0x44F59E0B)
                        : const Color(0x44166534),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: weightMismatch
                          ? const Color(0xFFFCD34D)
                          : const Color(0xFF4ADE80),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        weightMismatch
                            ? Icons.info_outline
                            : Icons.check_circle_outline,
                        size: 16,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Total bobot mata kuliah: ${projectedWeight.toStringAsFixed(0)}% / 100%',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _gradedController,
                        style: const TextStyle(color: Colors.white),
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Sudah Dinilai',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _totalStudentsController,
                        style: const TextStyle(color: Colors.white),
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Total Mahasiswa',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: _pickDueDate,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Deadline Pengumpulan *',
                      suffixIcon: Icon(
                        Icons.calendar_today_outlined,
                        color: Colors.white70,
                      ),
                    ),
                    child: Text(
                      formatDateTimeId(_selectedDueDate),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<TaskStatus>(
                  initialValue: _selectedStatus,
                  dropdownColor: const Color(0xFF181C23),
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Status Penilaian',
                  ),
                  items: TaskStatus.values
                      .map(
                        (status) => DropdownMenuItem<TaskStatus>(
                          value: status,
                          child: Text(status.label),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedStatus = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descController,
                  style: const TextStyle(color: Colors.white),
                  maxLines: 3,
                  minLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Instruksi / Rubrik Singkat',
                    hintText: 'Kriteria penilaian atau format pengumpulan',
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 48,
                  child: FilledButton(
                    onPressed: _isSaving ? null : _submit,
                    child: Text(_isSaving ? 'Menyimpan...' : 'Simpan Tugas'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TaskPresetChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _TaskPresetChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        label: Text(
          label,
          style: const TextStyle(color: Colors.white, fontSize: 12),
        ),
        backgroundColor: Colors.white.withValues(alpha: 0.14),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
        onPressed: onTap,
      ),
    );
  }
}
