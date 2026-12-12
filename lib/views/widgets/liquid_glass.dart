import 'dart:ui';

import 'package:flutter/material.dart';

class LiquidGlassBackground extends StatefulWidget {
  final Widget child;

  const LiquidGlassBackground({super.key, required this.child});

  @override
  State<LiquidGlassBackground> createState() => _LiquidGlassBackgroundState();
}

class _LiquidGlassBackgroundState extends State<LiquidGlassBackground> {
  static const double _maxShift = 12.0;
  Offset _parallaxOffset = Offset.zero;

  void _updateParallax(Offset localPosition, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final nx = ((localPosition.dx / size.width) - 0.5) * 2.0;
    final ny = ((localPosition.dy / size.height) - 0.5) * 2.0;
    final next = Offset(
      (-nx.clamp(-1.0, 1.0)) * _maxShift,
      (-ny.clamp(-1.0, 1.0)) * _maxShift,
    );
    if ((next - _parallaxOffset).distance < 0.6) return;
    setState(() => _parallaxOffset = next);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        return MouseRegion(
          onHover: (event) => _updateParallax(event.localPosition, size),
          onExit: (_) => setState(() => _parallaxOffset = Offset.zero),
          child: ClipRect(
            child: Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(
                  child: TweenAnimationBuilder<Offset>(
                    tween: Tween<Offset>(end: _parallaxOffset),
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    builder: (_, offset, image) {
                      return Transform.translate(
                        offset: offset,
                        child: Transform.scale(
                          scale: 1.04,
                          child: image,
                        ),
                      );
                    },
                    child: Image.asset(
                      'assets/images/bg_poliwangi.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 450),
                  curve: Curves.easeInOutCubic,
                  color: isDark
                      ? Colors.black.withValues(alpha: 0.52)
                      : Colors.black.withValues(alpha: 0.16),
                ),
                widget.child,
              ],
            ),
          ),
        );
      },
    );
  }
}

class LiquidGlassContainer extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double blurSigma;
  final Color? tintColor;
  final Color? borderColor;
  final VoidCallback? onTap;
  final double pressScale;

  const LiquidGlassContainer({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 18,
    this.blurSigma = 7.0,
    this.tintColor,
    this.borderColor,
    this.onTap,
    this.pressScale = 0.96,
  });

  @override
  State<LiquidGlassContainer> createState() => _LiquidGlassContainerState();
}

class _LiquidGlassContainerState extends State<LiquidGlassContainer> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(widget.borderRadius);

    final defaultTint = isDark
        ? Colors.black.withValues(alpha: 0.36)
        : Colors.white.withValues(alpha: 0.16);
    final defaultBorder = isDark
        ? Colors.white.withValues(alpha: 0.22)
        : Colors.white.withValues(alpha: 0.48);

    final sheenColors = isDark
        ? [
            Colors.white.withValues(alpha: 0.10),
            const Color(0xFF93C5FD).withValues(alpha: 0.03),
          ]
        : [
            Colors.white.withValues(alpha: 0.30),
            Colors.white.withValues(alpha: 0.05),
          ];

    final content = Container(
      margin: widget.margin,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.30 : 0.18),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: widget.blurSigma,
            sigmaY: widget.blurSigma,
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeInOutCubic,
            padding: widget.padding,
            decoration: BoxDecoration(
              borderRadius: radius,
              color: widget.tintColor ?? defaultTint,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: sheenColors,
              ),
              border: Border.all(
                color: widget.borderColor ?? defaultBorder,
                width: 1.1,
              ),
            ),
            child: widget.child,
          ),
        ),
      ),
    );

    if (widget.onTap == null) return content;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? widget.pressScale : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        child: content,
      ),
    );
  }
}

class GlassThemeToggle extends StatelessWidget {
  final ValueNotifier<ThemeMode> themeModeNotifier;

  const GlassThemeToggle({super.key, required this.themeModeNotifier});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeModeNotifier,
      builder: (context, mode, _) {
        final isDark = mode == ThemeMode.dark;
        return LiquidGlassContainer(
          borderRadius: 14,
          padding: const EdgeInsets.all(10),
          onTap: () {
            themeModeNotifier.value =
                isDark ? ThemeMode.light : ThemeMode.dark;
          },
          child: AnimatedRotation(
            turns: isDark ? 0.0 : 0.5,
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutBack,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Icon(
                isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                key: ValueKey(isDark),
                size: 20,
                color: isDark ? const Color(0xFF93C5FD) : const Color(0xFFFDE047),
              ),
            ),
          ),
        );
      },
    );
  }
}

class PulseGlassFab extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const PulseGlassFab({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  State<PulseGlassFab> createState() => _PulseGlassFabState();
}

class _PulseGlassFabState extends State<PulseGlassFab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final scale = 1.0 + (_controller.value * 0.025);
        return Transform.scale(scale: scale, child: child);
      },
      child: LiquidGlassContainer(
        borderRadius: 24,
        tintColor: const Color(0x660284C7),
        borderColor: Colors.white.withValues(alpha: 0.55),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        onTap: widget.onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(widget.icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              widget.label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SlideGlassPageRoute<T> extends PageRouteBuilder<T> {
  SlideGlassPageRoute({required WidgetBuilder builder})
      : super(
          transitionDuration: const Duration(milliseconds: 320),
          reverseTransitionDuration: const Duration(milliseconds: 280),
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutQuart,
            );
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.15, 0),
                end: Offset.zero,
              ).animate(curved),
              child: FadeTransition(
                opacity: curved,
                child: child,
              ),
            );
          },
        );
}

class StaggeredSlideFade extends StatefulWidget {
  final int index;
  final Widget child;

  const StaggeredSlideFade({
    super.key,
    required this.index,
    required this.child,
  });

  @override
  State<StaggeredSlideFade> createState() => _StaggeredSlideFadeState();
}

class _StaggeredSlideFadeState extends State<StaggeredSlideFade> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    final delayMs = (widget.index.clamp(0, 6)) * 45;
    Future.delayed(Duration(milliseconds: delayMs), () {
      if (mounted) setState(() => _visible = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSlide(
      offset: _visible ? Offset.zero : const Offset(0, 0.08),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutQuart,
      child: AnimatedOpacity(
        opacity: _visible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutQuart,
        child: widget.child,
      ),
    );
  }
}

Future<void> showLiquidGlassAlert(
  BuildContext context, {
  required String title,
  required String message,
  String dismissLabel = 'Paham',
  String? actionLabel,
  VoidCallback? onAction,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierLabel: title,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    transitionDuration: Duration.zero,
    pageBuilder: (dialogContext, _, _) {
      return _LiquidGlassAlertDialog(
        title: title,
        message: message,
        dismissLabel: dismissLabel,
        actionLabel: actionLabel,
        onAction: onAction,
      );
    },
  );
}

class _LiquidGlassAlertDialog extends StatefulWidget {
  final String title;
  final String message;
  final String dismissLabel;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _LiquidGlassAlertDialog({
    required this.title,
    required this.message,
    required this.dismissLabel,
    this.actionLabel,
    this.onAction,
  });

  @override
  State<_LiquidGlassAlertDialog> createState() =>
      _LiquidGlassAlertDialogState();
}

class _LiquidGlassAlertDialogState extends State<_LiquidGlassAlertDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
      reverseDuration: const Duration(milliseconds: 320),
    );
    _scale = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeInCubic,
      ),
    );
    _opacity = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeIn,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _dismiss([VoidCallback? afterPop]) async {
    if (_closing) return;
    _closing = true;
    await _controller.reverse();
    if (!mounted) return;
    Navigator.of(context).pop();
    afterPop?.call();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Align(
        alignment: const Alignment(0, -0.15),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: FadeTransition(
            opacity: _opacity,
            child: ScaleTransition(
              scale: _scale,
              child: Material(
                color: Colors.transparent,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: LiquidGlassContainer(
                    borderRadius: 24,
                    blurSigma: 14,
                    tintColor: const Color(0xCC181C23),
                    borderColor: Colors.white.withValues(alpha: 0.35),
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0x44F59E0B),
                            border: Border.all(
                              color: const Color(0xFFFCD34D),
                            ),
                          ),
                          child: const Icon(
                            Icons.warning_amber_rounded,
                            color: Color(0xFFFCD34D),
                            size: 26,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          widget.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.message,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.45,
                            color: Colors.white.withValues(alpha: 0.86),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (widget.actionLabel != null &&
                                widget.onAction != null) ...[
                              TextButton(
                                onPressed: () => _dismiss(widget.onAction),
                                style: TextButton.styleFrom(
                                  foregroundColor: const Color(0xFF7DD3FC),
                                ),
                                child: Text(widget.actionLabel!),
                              ),
                              const SizedBox(width: 8),
                            ],
                            FilledButton(
                              onPressed: () => _dismiss(),
                              child: Text(widget.dismissLabel),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
