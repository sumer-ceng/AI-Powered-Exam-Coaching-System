import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class TeacherInfoScreen extends StatelessWidget {
  const TeacherInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      appBar: AppBar(
        title: const Text('Öğretmen Bilgilendirme'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: AppTheme.heading3.copyWith(color: AppTheme.textPrimary),
        iconTheme: IconThemeData(color: AppTheme.textPrimary),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        children: [
          _buildInfoCard(
            context,
            teacherName: 'Ayşe Yılmaz',
            subject: 'Matematik',
            date: '23 Ocak 2026',
            message: 'Matematik deneme sınavı sonuçları açıklandı. Fonksiyonlar konusunda eksikler var, tekrar yapılması gerekiyor.',
            isUrgent: true,
          ),
          const SizedBox(height: AppTheme.spacingMd),
          _buildInfoCard(
            context,
            teacherName: 'Mehmet Demir',
            subject: 'Fizik',
            date: '21 Ocak 2026',
            message: 'Bu hafta yapılması gereken ödevler sisteme yüklendi. Kontrol edebilirsiniz.',
            isUrgent: false,
          ),
          const SizedBox(height: AppTheme.spacingMd),
          _buildInfoCard(
            context,
            teacherName: 'Zeynep Kaya',
            subject: 'Felsefe',
            date: '20 Ocak 2026',
            message: 'Haftalık felsefe okumaları ve ödevleri sisteme yüklendi. Kontrol edebilirsiniz.',
            isUrgent: false,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context, {
    required String teacherName,
    required String subject,
    required String date,
    required String message,
    bool isUrgent = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingLg),
      decoration: AppTheme.cardDecoration(
        borderRadius: AppTheme.radiusLg,
        shadow: AppTheme.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isUrgent ? AppTheme.error.withOpacity(0.1) : AppTheme.accentBlue.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isUrgent ? Icons.priority_high_rounded : Icons.notifications_rounded,
                  color: isUrgent ? AppTheme.error : AppTheme.accentBlue,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      teacherName,
                      style: AppTheme.bodyLarge.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      subject,
                      style: AppTheme.caption.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.withOpacity(0.2)),
                ),
                child: Text(
                  date,
                  style: AppTheme.caption.copyWith(
                    color: AppTheme.textMuted,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingMd),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              message,
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.textPrimary,
                height: 1.5,
              ),
            ),
          ),
          if (isUrgent) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.warning_amber_rounded, size: 16, color: AppTheme.error),
                const SizedBox(width: 4),
                Text(
                  'Önemli Bilgilendirme',
                  style: AppTheme.caption.copyWith(
                    color: AppTheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
