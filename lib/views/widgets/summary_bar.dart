import 'package:flutter/material.dart';

import '../../models/task_item.dart';
import '../../viewmodels/task_viewmodel.dart';
import 'liquid_glass.dart';

class SummaryBar extends StatelessWidget {
  final TaskSummary summary;
  final TaskStatus? selectedStatus;
  final bool overdueOnly;
  final ValueChanged<TaskStatus?> onSelectStatus;
  final VoidCallback onSelectOverdue;

  const SummaryBar({
    super.key,
    required this.summary,
    required this.selectedStatus,
    required this.overdueOnly,
    required this.onSelectStatus,
    required this.onSelectOverdue,
  });

  int get _activeTabIndex {
    if (overdueOnly) return 2;
    if (selectedStatus == TaskStatus.pending) return 1;
    if (selectedStatus == TaskStatus.completed) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      _FilterTabData(
        label: 'Semua',
        count: summary.total,
        accent: Colors.white,
        onTap: () => onSelectStatus(null),
      ),
      _FilterTabData(
        label: 'Berjalan',
        count: summary.active,
        accent: const Color(0xFF7DD3FC),
        onTap: () => onSelectStatus(TaskStatus.pending),
      ),
      _FilterTabData(
        label: 'Tenggat Lewat',
        count: summary.overdue,
        accent: const Color(0xFFFCA5A5),
        onTap: onSelectOverdue,
      ),
      _FilterTabData(
        label: 'Selesai Dinilai',
        count: summary.done,
        accent: const Color(0xFF86EFAC),
        onTap: () => onSelectStatus(TaskStatus.completed),
      ),
    ];

    final activeIndex = _activeTabIndex;

    return LiquidGlassContainer(
      borderRadius: 18,
      padding: const EdgeInsets.all(5),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 460;
          if (isCompact) {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 500,
                height: 44,
                child: _SlidingTabTrack(
                  tabs: tabs,
                  activeIndex: activeIndex,
                ),
              ),
            );
          }
          return SizedBox(
            height: 44,
            child: _SlidingTabTrack(
              tabs: tabs,
              activeIndex: activeIndex,
            ),
          );
        },
      ),
    );
  }
}

class _SlidingTabTrack extends StatelessWidget {
  final List<_FilterTabData> tabs;
  final int activeIndex;

  const _SlidingTabTrack({
    required this.tabs,
    required this.activeIndex,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tabWidth = constraints.maxWidth / tabs.length;
        final activeAccent = tabs[activeIndex].accent;

        return Stack(
          children: [
            AnimatedPositioned(
              key: const ValueKey('sliding_pill'),
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeOutCubic,
              left: activeIndex * tabWidth,
              top: 0,
              bottom: 0,
              width: tabWidth,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13),
                  color: Colors.white.withValues(alpha: 0.24),
                  border: Border.all(
                    color: activeAccent.withValues(alpha: 0.72),
                    width: 1,
                  ),
                ),
              ),
            ),
            Row(
              children: List.generate(tabs.length, (i) {
                final tab = tabs[i];
                final selected = i == activeIndex;
                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: tab.onTap,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                tab.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${tab.count}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: tab.accent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        );
      },
    );
  }
}

class _FilterTabData {
  final String label;
  final int count;
  final Color accent;
  final VoidCallback onTap;

  const _FilterTabData({
    required this.label,
    required this.count,
    required this.accent,
    required this.onTap,
  });
}
