import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/parent_panel_models.dart' show Appointment;
import '../services/parent_panel_service.dart';
import '../theme/app_theme.dart';
import 'appointment_screen.dart';

class StudentAppointmentsScreen extends StatefulWidget {
  const StudentAppointmentsScreen({super.key});

  @override
  State<StudentAppointmentsScreen> createState() => _StudentAppointmentsScreenState();
}

class _StudentAppointmentsScreenState extends State<StudentAppointmentsScreen> {
  final ParentPanelService _parentService = ParentPanelService();
  late Future<List<Appointment>> _appointmentsFuture;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    setState(() {
      _appointmentsFuture = _parentService.getAppointments(forParent: false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Etüt & Randevularım',
          style: AppTheme.heading2.copyWith(color: AppTheme.textPrimary),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<List<Appointment>>(
        future: _appointmentsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildSkeletonList();
          }
          if (snapshot.hasError) {
            return _buildError(snapshot.error.toString());
          }

          final appointments = snapshot.data ?? [];
          if (appointments.isEmpty) {
            return RefreshIndicator(
              onRefresh: () async => _refresh(),
              color: AppTheme.accentPurple,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(height: MediaQuery.of(context).size.height * 0.2),
                  const Center(
                    child: _EmptyState(
                      icon: Icons.event_busy_rounded,
                      title: 'Randevu Bulunmuyor',
                      subtitle: 'Henüz planlanmış veya talep edilmiş bir görüşmeniz bulunmuyor. Yeni bir randevu almak için aşağıdaki butona dokunun.',
                    ),
                  ),
                ],
              ),
            );
          }

          // Sort by date (upcoming first)
          appointments.sort((a, b) {
            if (a.appointmentDate == null && b.appointmentDate == null) return 0;
            if (a.appointmentDate == null) return 1;
            if (b.appointmentDate == null) return -1;
            return b.appointmentDate!.compareTo(a.appointmentDate!);
          });

          return RefreshIndicator(
            onRefresh: () async => _refresh(),
            color: AppTheme.accentPurple,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppTheme.spacingMd),
              itemCount: appointments.length,
              itemBuilder: (context, index) {
                final app = appointments[index];
                return _AppointmentCard(
                  appointment: app,
                  onRefresh: _refresh,
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AppointmentScreen()),
          );
          _refresh();
        },
        backgroundColor: AppTheme.accentPurple,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Randevu Al'),
      ),
    );
  }

  Widget _buildSkeletonList() {
    return ListView.builder(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      itemCount: 4,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          height: 150,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            boxShadow: AppTheme.softShadow,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(height: 18, width: 150, decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(4))),
                const SizedBox(height: 12),
                Container(height: 12, width: double.infinity, decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(4))),
                const SizedBox(height: 8),
                Container(height: 12, width: 180, decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(4))),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Container(height: 10, width: 80, decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(4))),
                    const Spacer(),
                    Container(height: 10, width: 60, decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(4))),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildError(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingXl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: AppTheme.error.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(Icons.wifi_off_rounded, color: AppTheme.error, size: 40),
            ),
            const SizedBox(height: 20),
            Text('Bağlantı Hatası', style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary)),
            const SizedBox(height: 8),
            Text(
              'Randevular yüklenemedi. Lütfen internetinizi kontrol edin.',
              style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _refresh,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Tekrar Dene'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  final Appointment appointment;
  final VoidCallback onRefresh;

  const _AppointmentCard({
    required this.appointment,
    required this.onRefresh,
  });

  String _formatDateOnly(DateTime date) {
    return '${date.day}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  String _formatTimeSpan(String timeSpan) {
    final parts = timeSpan.split(':');
    if (parts.length >= 2) {
      return '${parts[0]}:${parts[1]}';
    }
    return timeSpan;
  }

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
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: [
          BoxShadow(
            color: AppTheme.accentPurple.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: AppTheme.accentPurple.withOpacity(0.08),
          width: 1,
        ),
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
                    style: AppTheme.heading3.copyWith(
                      fontSize: 16,
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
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
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: badgeTextColor,
                    ),
                  ),
                ),
              ],
            ),
            if (appointment.notes != null && appointment.notes!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                'Talep Notu: ${appointment.notes!}',
                style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
              ),
            ],
            if (appointment.teacherNotes != null && appointment.teacherNotes!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Öğretmen Notu: ${appointment.teacherNotes!}',
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.textPrimary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
            if (appointment.meetingUrl != null && appointment.meetingUrl!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.link_rounded, size: 16, color: AppTheme.accentBlue),
                  const SizedBox(width: 6),
                  Expanded(
                    child: GestureDetector(
                      onTap: () async {
                        final Uri? url = Uri.tryParse(appointment.meetingUrl!);
                        if (url != null && 
                            (url.scheme == 'http' || url.scheme == 'https') && 
                            await canLaunchUrl(url)) {
                          await launchUrl(url, mode: LaunchMode.externalApplication);
                        }
                      },
                      child: Text(
                        appointment.meetingUrl!,
                        style: AppTheme.bodyMedium.copyWith(
                          color: AppTheme.accentBlue,
                          decoration: TextDecoration.underline,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(Icons.calendar_today_rounded, size: 14, color: AppTheme.textMuted),
                const SizedBox(width: 6),
                Text(
                  appointment.appointmentDate != null ? _formatDateOnly(appointment.appointmentDate!) : 'Tarih Belirlenmedi',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                const Icon(Icons.access_time_rounded, size: 14, color: AppTheme.textMuted),
                const SizedBox(width: 6),
                Text(
                  appointment.startTime != null && appointment.endTime != null
                      ? '${_formatTimeSpan(appointment.startTime!)} - ${_formatTimeSpan(appointment.endTime!)}'
                      : 'Saat Belirlenmedi',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingXl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.accentPurple.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 48, color: AppTheme.accentPurple),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
