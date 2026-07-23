import 'package:flutter/material.dart';
import '../../../../models/parent_panel_models.dart';

class HomeworkCardItem extends StatelessWidget {
  final Homework homework;

  const HomeworkCardItem({super.key, required this.homework});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isOverdue = homework.dueDate.isBefore(now) && !homework.isCompleted;

    Color badgeColor;
    Color badgeTextColor;
    String statusText;
    IconData statusIcon;

    if (homework.isCompleted) {
      badgeColor = const Color(0xFFECFDF5);
      badgeTextColor = const Color(0xFF059669);
      statusText = 'Tamamlandı';
      statusIcon = Icons.check_circle_outline_rounded;
    } else if (isOverdue) {
      badgeColor = const Color(0xFFFEF2F2);
      badgeTextColor = const Color(0xFFEF4444);
      statusText = 'Gecikti';
      statusIcon = Icons.error_outline_rounded;
    } else {
      badgeColor = const Color(0xFFEFF6FF);
      badgeTextColor = const Color(0xFF2563EB);
      statusText = 'Aktif';
      statusIcon = Icons.pending_actions_rounded;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        homework.subject,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        homework.topic,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF64748B),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 14, color: badgeTextColor),
                      const SizedBox(width: 4),
                      Text(
                        statusText,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: badgeTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (homework.description != null && homework.description!.isNotEmpty) ...[
                  Text(
                    homework.description!,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF475569),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Row(
                  children: [
                    const Icon(Icons.person_outline_rounded, size: 16, color: Color(0xFF94A3B8)),
                    const SizedBox(width: 6),
                    Text(
                      'Öğretmen: ${homework.teacherName}',
                      style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.date_range_rounded, size: 16, color: Color(0xFF94A3B8)),
                    const SizedBox(width: 6),
                    Text(
                      'Teslim Tarihi: ${_formatDateTime(homework.dueDate)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isOverdue ? const Color(0xFFEF4444) : const Color(0xFF64748B),
                        fontWeight: isOverdue ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year} - ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
