import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/parent_provider.dart';

class StudentPerformanceCard extends StatelessWidget {
  const StudentPerformanceCard({super.key});

  @override
  Widget build(BuildContext context) {
    final parentProvider = context.watch<ParentProvider>();
    final stats = parentProvider.studyStats;

    if (stats == null) return const SizedBox.shrink();

    final double completionPercent = stats.dailyGoalMinutes > 0
        ? (stats.todayStudyMinutes / stats.dailyGoalMinutes).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // Circular progress for Daily Goal
              Column(
                children: [
                  SizedBox(
                    width: 76,
                    height: 76,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CircularProgressIndicator(
                          value: completionPercent,
                          strokeWidth: 8,
                          backgroundColor: const Color(0xFFEFF6FF),
                          valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
                        ),
                        Center(
                          child: Text(
                            '${(completionPercent * 100).toInt()}%',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Günlük Hedef',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
                  ),
                  Text(
                    '${stats.todayStudyMinutes}/${stats.dailyGoalMinutes} dk',
                    style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                  ),
                ],
              ),

              // Streak Item
              _buildMetricBox(
                context: context,
                icon: Icons.local_fire_department_rounded,
                iconColor: const Color(0xFFF97316),
                bgColor: const Color(0xFFFFF7ED),
                value: '${stats.currentStreak} Gün',
                label: 'Çalışma Serisi',
              ),

              // XP Item
              _buildMetricBox(
                context: context,
                icon: Icons.stars_rounded,
                iconColor: const Color(0xFFF59E0B),
                bgColor: const Color(0xFFFEF3C7),
                value: '${stats.totalXp} XP',
                label: 'Toplam Puan',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricBox({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String value,
    required String label,
  }) {
    return Container(
      width: 100,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
