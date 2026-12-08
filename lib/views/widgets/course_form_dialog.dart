import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/course.dart';
import '../../viewmodels/course_viewmodel.dart';
import 'liquid_glass.dart';

class CourseFormDialog extends StatefulWidget {
  final Course? initialCourse;

  const CourseFormDialog({super.key, this.initialCourse});

  @override
  State<CourseFormDialog> createState() => _CourseFormDialogState();
}

class _CourseFormDialogState extends State<CourseFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _codeController;
  late final TextEditingController _nameController;
  late final TextEditingController _classController;
  late final TextEditingController _semesterController;
  late final TextEditingController _lecturerController;
  late final TextEditingController _jamMulaiController;
  late final TextEditingController _jamSelesaiController;
  late final TextEditingController _ruanganController;
  late final TextEditingController _rpsController;
  late int _selectedSks;
  late String _selectedHari;

  bool _isSaving = false;
  String? _submitError;

  static const _hariOptions = [
    '',
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
  ];

  bool get _isEditing => widget.initialCourse != null;

  @override
  void initState() {
    super.initState();
    final c = widget.initialCourse;
    _codeController = TextEditingController(text: c?.code ?? '');
    _nameController = TextEditingController(text: c?.name ?? '');
    _classController = TextEditingController(text: c?.className ?? '');
    _semesterController = TextEditingController(
      text: (c?.semester ?? '').isNotEmpty ? c!.semester : 'Ganjil 2026/2027',
    );
    _lecturerController = TextEditingController(text: c?.lecturer ?? '');
    _jamMulaiController = TextEditingController(text: c?.jamMulai ?? '');
    _jamSelesaiController = TextEditingController(text: c?.jamSelesai ?? '');
    _ruanganController = TextEditingController(text: c?.ruangan ?? '');
    _rpsController = TextEditingController(text: c?.deskripsiRps ?? '');
    _selectedSks = c?.sks ?? 2;
    _selectedHari = _hariOptions.contains(c?.hari ?? '') ? (c?.hari ?? '') : '';
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _classController.dispose();
    _semesterController.dispose();
    _lecturerController.dispose();
    _jamMulaiController.dispose();
    _jamSelesaiController.dispose();
    _ruanganController.dispose();
    _rpsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
      _submitError = null;
    });

    final error = await context.read<CourseViewModel>().saveCourse(
          id: widget.initialCourse?.id,
          code: _codeController.text,
          name: _nameController.text,
          lecturer: _lecturerController.text,
          className: _classController.text,
          sks: _selectedSks,
          semester: _semesterController.text,
          hari: _selectedHari,
          jamMulai: _jamMulaiController.text,
          jamSelesai: _jamSelesaiController.text,
          ruangan: _ruanganController.text,
          deskripsiRps: _rpsController.text,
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
                            ? 'Ubah Mata Kuliah'
                            : 'Tambah Mata Kuliah',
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
                        _CoursePresetChip(
                          label: 'Mobile Flutter',
                          onTap: () => setState(() {
                            _codeController.text = 'TRPL301';
                            _nameController.text =
                                'Pemrograman Perangkat Bergerak';
                            _classController.text = 'TRPL 2E';
                            _selectedSks = 3;
                            _rpsController.text =
                                'Membangun aplikasi mobile offline-first dengan arsitektur MVVM dan SQLite.';
                          }),
                        ),
                        _CoursePresetChip(
                          label: 'Web Lanjut',
                          onTap: () => setState(() {
                            _codeController.text = 'TRPL302';
                            _nameController.text = 'Pemrograman Web Lanjut';
                            _classController.text = 'TRPL 2E';
                            _selectedSks = 3;
                            _rpsController.text =
                                'Pengembangan aplikasi web modern berbasis REST API dan arsitektur modular.';
                          }),
                        ),
                        _CoursePresetChip(
                          label: 'Basis Data',
                          onTap: () => setState(() {
                            _codeController.text = 'TRPL303';
                            _nameController.text = 'Basis Data Lanjut';
                            _classController.text = 'TRPL 2E';
                            _selectedSks = 2;
                            _rpsController.text =
                                'Perancangan skema relasional, optimasi indeks, dan integritas referensial.';
                          }),
                        ),
                        _CoursePresetChip(
                          label: 'Rekayasa Perangkat Lunak',
                          onTap: () => setState(() {
                            _codeController.text = 'TRPL304';
                            _nameController.text = 'Rekayasa Perangkat Lunak';
                            _classController.text = 'TRPL 2E';
                            _selectedSks = 3;
                            _rpsController.text =
                                'Siklus hidup perangkat lunak, pemodelan kebutuhan, dan pengujian sistem.';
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
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _codeController,
                        style: const TextStyle(color: Colors.white),
                        textCapitalization: TextCapitalization.characters,
                        decoration: const InputDecoration(
                          labelText: 'Kode MK *',
                          hintText: 'TRPL304',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Wajib diisi';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _classController,
                        style: const TextStyle(color: Colors.white),
                        textCapitalization: TextCapitalization.characters,
                        decoration: const InputDecoration(
                          labelText: 'Kelas',
                          hintText: 'TRPL 2E',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        initialValue: _selectedSks,
                        dropdownColor: const Color(0xFF181C23),
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'SKS'),
                        items: [1, 2, 3, 4, 6]
                            .map(
                              (s) => DropdownMenuItem<int>(
                                value: s,
                                child: Text('$s'),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedSks = val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameController,
                  style: const TextStyle(color: Colors.white),
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nama Mata Kuliah *',
                    hintText: 'Contoh: Pemrograman Perangkat Bergerak',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama mata kuliah wajib diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _semesterController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Semester',
                          hintText: 'Ganjil 2026/2027',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _ruanganController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Ruang / Lab',
                          hintText: 'Lab RPL 2',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedHari,
                        dropdownColor: const Color(0xFF181C23),
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Hari'),
                        items: _hariOptions
                            .map(
                              (h) => DropdownMenuItem<String>(
                                value: h,
                                child: Text(h.isEmpty ? 'Pilih Hari' : h),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _selectedHari = val);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _jamMulaiController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Mulai',
                          hintText: '08:00',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: _jamSelesaiController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Selesai',
                          hintText: '10:30',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _lecturerController,
                  style: const TextStyle(color: Colors.white),
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Dosen Pengampu',
                    hintText: 'Opsional (tim teaching)',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _rpsController,
                  style: const TextStyle(color: Colors.white),
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Ringkasan RPS / Capaian Pembelajaran',
                    hintText: 'Opsional',
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 48,
                  child: FilledButton(
                    onPressed: _isSaving ? null : _submit,
                    child: Text(_isSaving ? 'Menyimpan...' : 'Simpan'),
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

class _CoursePresetChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _CoursePresetChip({required this.label, required this.onTap});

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
