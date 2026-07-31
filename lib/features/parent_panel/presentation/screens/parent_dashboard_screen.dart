import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/parent_provider.dart';
import '../../../../theme/app_theme.dart';
import '../widgets/parent_header.dart';
import '../widgets/student_performance_card.dart';
import '../widgets/weekly_summary_card.dart';
import '../widgets/unread_announcements_card.dart';
import '../widgets/ai_feedback_card.dart';
import '../widgets/weekly_study_chart_card.dart';
import '../widgets/academic_progress_card.dart';
import '../widgets/upcoming_exams_card.dart';
import '../widgets/teacher_meetings_button.dart';
import '../widgets/official_exams_card.dart';
import '../widgets/parent_accounting_button.dart';

class ParentDashboardScreen extends StatefulWidget {
  const ParentDashboardScreen({super.key});

  @override
  State<ParentDashboardScreen> createState() => _ParentDashboardScreenState();
}

class _ParentDashboardScreenState extends State<ParentDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<ParentProvider>(context, listen: false);
      if (provider.dashboard == null) {
        provider.loadAllData();
      }
    });
  }

  Future<void> _refreshData() async {
    await Provider.of<ParentProvider>(context, listen: false).loadAllData();
  }

  @override
  Widget build(BuildContext context) {
    final parentProvider = context.watch<ParentProvider>();

    if (parentProvider.isLoading && parentProvider.dashboard == null) {
      return const Scaffold(
        backgroundColor: AppTheme.surfaceLight,
        body: Center(
          child: CircularProgressIndicator(color: AppTheme.accentPurple),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        color: AppTheme.accentPurple,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            const ParentHeader(),
            if (parentProvider.error != null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _buildErrorState(parentProvider.error!),
              )
            else
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ─── Hızlı Erişim ───────────────────────────────────
                      const TeacherMeetingsButton(),
                      const SizedBox(height: 12),
                      const ParentAccountingButton(),

                      const SizedBox(height: 28),

                      // ─── Duyurular ──────────────────────────────────────
                      const UnreadAnnouncementsCard(),

                      const SizedBox(height: 28),

                      // ─── Günlük Performans ───────────────────────────────
                      _sectionTitle(Icons.bar_chart_rounded, 'Günlük Performans', AppTheme.accentPurple),
                      const SizedBox(height: 12),
                      const StudentPerformanceCard(),

                      const SizedBox(height: 28),

                      // ─── Haftalık Özet ────────────────────────────────────
                      _sectionTitle(Icons.date_range_rounded, 'Haftalık Özet', AppTheme.accentBlue),
                      const SizedBox(height: 12),
                      const WeeklySummaryCard(),
                      const SizedBox(height: 12),
                      _buildSectionSubLabel('Günlük çalışma dağılımı (dakika)'),
                      const SizedBox(height: 8),
                      const WeeklyStudyChartCard(),

                      const SizedBox(height: 28),

                      // ─── Sınavlar ─────────────────────────────────────────
                      _sectionTitle(Icons.assignment_rounded, 'Sınavlar & İlerleme', AppTheme.accentGreen),
                      const SizedBox(height: 12),
                      const ParentOfficialExamsCard(),
                      const SizedBox(height: 12),
                      _buildSectionSubLabel('Deneme sınavı netleri ve yaklaşan sınavlar'),
                      const SizedBox(height: 8),
                      const AcademicProgressCard(),
                      const SizedBox(height: 12),
                      const UpcomingExamsCard(),

                      const SizedBox(height: 28),

                      // ─── Yapay Zeka Değerlendirmesi ───────────────────────
                      _sectionTitle(Icons.auto_awesome_rounded, 'AI Değerlendirmesi', const Color(0xFF0891B2)),
                      const SizedBox(height: 12),
                      const AIFeedbackCard(),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Bölüm başlığı – sol ikon + renk çizgisi + yazı
  Widget _sectionTitle(IconData icon, String title, Color color) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 22,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }

  /// Alt açıklama label
  Widget _buildSectionSubLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        color: AppTheme.textSecondary,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.error_outline_rounded, color: AppTheme.error, size: 48),
            ),
            const SizedBox(height: 20),
            const Text(
              'Veriler yüklenemedi',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _refreshData,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Tekrar Dene'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
