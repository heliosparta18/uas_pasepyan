import 'package:flutter/material.dart';

import '../../viewmodels/task_viewmodel.dart';

class SummaryBar extends StatelessWidget {
  final TaskSummary summary;

  const SummaryBar({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final items = [
      _SummaryMetric(
        label: 'Total',
        value: summary.total.toString(),
        color: const Color(0xFF1A1D23),
      ),
      _SummaryMetric(
        label: 'Aktif',
        value: summary.active.toString(),
        color: const Color(0xFF0F5C4D),
      ),
      _SummaryMetric(
        label: 'Selesai',
        value: summary.done.toString(),
        color: const Color(0xFF166534),
      ),
      _SummaryMetric(
        label: 'Terlambat',
        value: summary.overdue.toString(),
        color: const Color(0xFFB91C1C),
      ),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E0D8)),
      ),
      child: Row(
        children: items
            .map(
              (item) => Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.value,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: item.color,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.label,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF4B5260),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _SummaryMetric {
  final String label;
  final String value;
  final Color color;

  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.color,
  });
}
