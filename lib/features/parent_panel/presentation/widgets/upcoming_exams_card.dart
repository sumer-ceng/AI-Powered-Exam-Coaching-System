import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/parent_provider.dart';

class UpcomingExamsCard extends StatelessWidget {
  const UpcomingExamsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final parentProvider = context.watch<ParentProvider>();
    final dashboard = parentProvider.dashboard;

    if (dashboard == null) return const SizedBox.shrink();

    if (dashboard.upcomingExams.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Text('Yaklaşan sınav bulunmuyor.', style: TextStyle(color: Color(0xFF64748B))),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
        children: dashboard.upcomingExams.asMap().entries.map((entry) {
          final isLast = entry.key == dashboard.upcomingExams.length - 1;
          final exam = entry.value;
          final days = exam.examDate.difference(DateTime.now()).inDays;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: _buildExamRow(
                  context,
                  exam.title,
                  '${exam.examDate.day.toString().padLeft(2, '0')}.${exam.examDate.month.toString().padLeft(2, '0')}.${exam.examDate.year}',
                  days < 0 ? 0 : days,
                ),
              ),
              if (!isLast) const Divider(height: 1, color: Color(0xFFF1F5F9)),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildExamRow(BuildContext context, String title, String date, int daysLeft) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Center(
            child: Icon(Icons.event_note_rounded, color: Theme.of(context).primaryColor),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E293B)),
              ),
              const SizedBox(height: 4),
              Text(date, style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                '$daysLeft',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1D4ED8)),
              ),
              const Text(
                'Gün',
                style: TextStyle(fontSize: 11, color: Color(0xFF3B82F6), fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
