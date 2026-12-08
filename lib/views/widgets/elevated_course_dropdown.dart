import 'package:flutter/material.dart';

import '../../models/course.dart';
import 'liquid_glass.dart';

class ElevatedCourseDropdown extends StatefulWidget {
  final List<Course> courses;
  final int? selectedCourseId;
  final ValueChanged<int?> onChanged;

  const ElevatedCourseDropdown({
    super.key,
    required this.courses,
    required this.selectedCourseId,
    required this.onChanged,
  });

  @override
  State<ElevatedCourseDropdown> createState() => _ElevatedCourseDropdownState();
}

class _ElevatedCourseDropdownState extends State<ElevatedCourseDropdown>
    with SingleTickerProviderStateMixin {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  late final AnimationController _animController;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _fadeAnim;

  bool get _isOpen => _overlayEntry != null;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      reverseDuration: const Duration(milliseconds: 160),
    );
    _scaleAnim = Tween<double>(begin: 0.94, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      ),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeIn,
    );
  }

  @override
  void dispose() {
    _removeOverlayImmediate();
    _animController.dispose();
    super.dispose();
  }

  void _removeOverlayImmediate() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  Future<void> _closeMenu() async {
    if (!_isOpen) return;
    await _animController.reverse();
    _removeOverlayImmediate();
    if (mounted) setState(() {});
  }

  void _toggleMenu() {
    if (_isOpen) {
      _closeMenu();
    } else {
      _openMenu();
    }
  }

  void _openMenu() {
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    final size = renderBox.size;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    _overlayEntry = OverlayEntry(
      builder: (overlayContext) {
        final surfaceColor =
            isDark ? const Color(0xFF181C23) : const Color(0xFFFFFFFF);
        final textColor =
            isDark ? Colors.white : const Color(0xFF111827);
        final subtleBorder = isDark
            ? Colors.white.withValues(alpha: 0.14)
            : Colors.black.withValues(alpha: 0.08);
        final accentColor =
            isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7);

        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _closeMenu,
              ),
            ),
            Positioned(
              width: size.width,
              child: CompositedTransformFollower(
                link: _layerLink,
                showWhenUnlinked: false,
                offset: Offset(0, size.height + 6),
                child: FadeTransition(
                  opacity: _fadeAnim,
                  child: ScaleTransition(
                    scale: _scaleAnim,
                    alignment: Alignment.topCenter,
                    child: Material(
                      color: Colors.transparent,
                      child: Container(
                        constraints: const BoxConstraints(maxHeight: 280),
                        decoration: BoxDecoration(
                          color: surfaceColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: subtleBorder, width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.22),
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.10),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: ListView(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            shrinkWrap: true,
                            children: [
                              _DropdownOptionRow(
                                label: 'Semua Mata Kuliah',
                                selected: widget.selectedCourseId == null,
                                textColor: textColor,
                                accentColor: accentColor,
                                onTap: () {
                                  widget.onChanged(null);
                                  _closeMenu();
                                },
                              ),
                              ...widget.courses.map((course) {
                                final subtitle = course.className.isNotEmpty
                                    ? ' • ${course.className}'
                                    : '';
                                return _DropdownOptionRow(
                                  label:
                                      '${course.code} - ${course.name}$subtitle',
                                  selected:
                                      widget.selectedCourseId == course.id,
                                  textColor: textColor,
                                  accentColor: accentColor,
                                  onTap: () {
                                    widget.onChanged(course.id);
                                    _closeMenu();
                                  },
                                );
                              }),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );

    Overlay.of(context).insert(_overlayEntry!);
    _animController.forward();
    setState(() {});
  }

  String get _selectedLabel {
    if (widget.selectedCourseId == null) return 'Semua Mata Kuliah';
    for (final c in widget.courses) {
      if (c.id == widget.selectedCourseId) {
        final cls = c.className.isNotEmpty ? ' • ${c.className}' : '';
        return '${c.code} - ${c.name}$cls';
      }
    }
    return 'Semua Mata Kuliah';
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: LiquidGlassContainer(
        borderRadius: 14,
        pressScale: 0.98,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        onTap: _toggleMenu,
        child: Row(
          children: [
            Expanded(
              child: Text(
                _selectedLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 8),
            AnimatedRotation(
              turns: _isOpen ? 0.5 : 0.0,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              child: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DropdownOptionRow extends StatelessWidget {
  final String label;
  final bool selected;
  final Color textColor;
  final Color accentColor;
  final VoidCallback onTap;

  const _DropdownOptionRow({
    required this.label,
    required this.selected,
    required this.textColor,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        color: selected ? accentColor.withValues(alpha: 0.12) : null,
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? accentColor : textColor,
                ),
              ),
            ),
            if (selected) ...[
              const SizedBox(width: 8),
              Icon(Icons.check_rounded, size: 18, color: accentColor),
            ],
          ],
        ),
      ),
    );
  }
}
