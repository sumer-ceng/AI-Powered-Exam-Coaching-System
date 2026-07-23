import 'package:flutter/material.dart';
import '../../../../models/parent_panel_models.dart';

class AppointmentCardItem extends StatelessWidget {
  final Appointment appointment;

  const AppointmentCardItem({super.key, required this.appointment});

  @override
  Widget build(BuildContext context) {
    Color badgeColor;
    Color badgeTextColor;
    String statusText;

    switch (appointment.status.toLowerCase()) {
      case 'scheduled':
        badgeColor = const Color(0xFFECFDF5);
        badgeTextColor = const Color(0xFF059669);
        statusText = 'Planlandı';
        break;
      case 'cancelled':
        badgeColor = const Color(0xFFFEF2F2);
        badgeTextColor = const Color(0xFFEF4444);
        statusText = 'İptal Edildi';
        break;
      case 'completed':
        badgeColor = const Color(0xFFF1F5F9);
        badgeTextColor = const Color(0xFF64748B);
        statusText = 'Tamamlandı';
        break;
      default:
        badgeColor = const Color(0xFFFFFBEB);
        badgeTextColor = const Color(0xFFD97706);
        statusText = 'Beklemede';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.01),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    appointment.teacherName,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E293B)),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: badgeTextColor),
                  ),
                ),
              ],
            ),
            if (appointment.notes != null && appointment.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                appointment.notes!,
                style: const TextStyle(fontSize: 13, color: Color(0xFF475569)),
              ),
            ],
            const SizedBox(height: 12),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.calendar_today_rounded, size: 14, color: Color(0xFF94A3B8)),
                const SizedBox(width: 6),
                Text(
                  appointment.appointmentDate != null ? _formatDateOnly(appointment.appointmentDate!) : 'Tarih Belirlenmedi',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                ),
                const Spacer(),
                const Icon(Icons.access_time_rounded, size: 14, color: Color(0xFF94A3B8)),
                const SizedBox(width: 6),
                Text(
                  appointment.startTime != null && appointment.endTime != null ? '${_formatTimeSpan(appointment.startTime!)} - ${_formatTimeSpan(appointment.endTime!)}' : 'Saat Belirlenmedi',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                ),
              ],
            ),
            if (appointment.meetingUrl != null && appointment.meetingUrl!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.videocam_rounded, color: Color(0xFF2563EB), size: 18),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Online Görüşme Linki',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1E3A8A)),
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios_rounded, color: const Color(0xFF2563EB), size: 12),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDateOnly(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year}';
  }

  String _formatTimeSpan(String ts) {
    if (ts.length > 5) return ts.substring(0, 5);
    return ts;
  }
}
