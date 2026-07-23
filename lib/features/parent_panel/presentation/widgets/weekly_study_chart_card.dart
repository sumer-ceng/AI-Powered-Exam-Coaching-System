import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/parent_provider.dart';

class WeeklyStudyChartCard extends StatelessWidget {
  const WeeklyStudyChartCard({super.key});

  @override
  Widget build(BuildContext context) {
    final parentProvider = context.watch<ParentProvider>();
    final stats = parentProvider.studyStats;

    if (stats == null) return const SizedBox.shrink();

    final List<String> days = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
    final int maxVal = stats.weeklyStudyMinutes.isEmpty 
        ? 120 
        : stats.weeklyStudyMinutes.reduce((a, b) => a > b ? a : b).clamp(60, 480);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.01),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(7, (index) {
          final mins = index < stats.weeklyStudyMinutes.length ? stats.weeklyStudyMinutes[index] : 0;
          final double factor = maxVal > 0 ? (mins / maxVal).clamp(0.05, 1.0) : 0.05;
          final isToday = index == (DateTime.now().weekday - 1);

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${mins}d',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: isToday ? Theme.of(context).primaryColor : const Color(0xFF94A3B8),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: 14,
                height: 80 * factor,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isToday 
                        ? [Theme.of(context).primaryColor, const Color(0xFF3B82F6)]
                        : [const Color(0xFF94A3B8).withOpacity(0.4), const Color(0xFFCBD5E1)],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                days[index],
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                  color: isToday ? Theme.of(context).primaryColor : const Color(0xFF64748B),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
