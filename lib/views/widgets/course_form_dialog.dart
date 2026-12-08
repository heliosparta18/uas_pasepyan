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
  late final TextEditingController _lecturerController;
  late int _selectedSks;

  bool _isSaving = false;
  String? _submitError;

  bool get _isEditing => widget.initialCourse != null;

  @override
  void initState() {
    super.initState();
    _codeController =
        TextEditingController(text: widget.initialCourse?.code ?? '');
    _nameController =
        TextEditingController(text: widget.initialCourse?.name ?? '');
    _classController =
        TextEditingController(text: widget.initialCourse?.className ?? '');
    _lecturerController =
        TextEditingController(text: widget.initialCourse?.lecturer ?? '');
    _selectedSks = widget.initialCourse?.sks ?? 2;
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _classController.dispose();
    _lecturerController.dispose();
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
                          hintText: 'IF301',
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
                          labelText: 'Kelas / Smt',
                          hintText: 'TRPL 3A',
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
                TextFormField(
                  controller: _lecturerController,
                  style: const TextStyle(color: Colors.white),
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Dosen Pengampu',
                    hintText: 'Opsional (jika tim teaching)',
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
