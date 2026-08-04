import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/program_provider.dart';
import '../providers/pomodoro_provider.dart';
import '../providers/leaderboard_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/notification_provider.dart';
import '../theme/app_theme.dart';
import '../providers/trial_provider.dart';
import 'remedial_quiz_screen.dart';
import '../models/trial_exam_models.dart';
import '../services/gamification_service.dart';
import '../models/streak_models.dart';
import 'pomodoro_screen.dart';
import 'student_notifications_screen.dart';
import 'student_announcements_screen.dart';
import 'student_homeworks_screen.dart';
import 'student_appointments_screen.dart';
import 'dashboard_skeleton.dart';
import 'appointment_screen.dart';
import 'official_exams_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/parent_panel_models.dart' show Appointment;
import '../services/parent_panel_service.dart';
import '../services/student_panel_service.dart';


class DashboardScreen extends StatefulWidget {

  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  CurrentStreakStatusDto? _currentStreakStatus;
  final GamificationService _gamificationService = GamificationService();
  
  Appointment? _nextAppointment;
  final ParentPanelService _parentService = ParentPanelService();

  Map<String, dynamic>? _studentDashboardData;
  final StudentPanelService _studentPanelService = StudentPanelService();

  bool _isLoadingDashboard = true;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );
    _animationController.forward();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAllDashboardData();
    });
  }

  Future<void> _loadAllDashboardData() async {
    if (!mounted) return;
    setState(() {
      _isLoadingDashboard = true;
    });

    final leaderboardProvider = Provider.of<LeaderboardProvider>(context, listen: false);
    final programProvider = Provider.of<ProgramProvider>(context, listen: false);
    final trialProvider = Provider.of<TrialProvider>(context, listen: false);

    try {
      await Future.wait([
        leaderboardProvider.loadUserLeague().catchError((e) => print('Dashboard: loadUserLeague error: $e')),
        leaderboardProvider.loadXpSummary().catchError((e) => print('Dashboard: loadXpSummary error: $e')),
        _fetchStreakStatus().catchError((e) => print('Dashboard: _fetchStreakStatus error: $e')),
        _fetchNextAppointment().catchError((e) => print('Dashboard: _fetchNextAppointment error: $e')),
        _fetchStudentDashboard().catchError((e) => print('Dashboard: _fetchStudentDashboard error: $e')),
        programProvider.fetchActiveSchedule().catchError((e) => print('Dashboard: fetchActiveSchedule error: $e')),
        trialProvider.loadDetailedTrials().catchError((e) => print('Dashboard: loadDetailedTrials error: $e')),
      ]);
    } catch (e) {
      print('Dashboard: Error loading dashboard data: $e');
    }

    if (mounted) {
      setState(() {
        _isLoadingDashboard = false;
      });
    }
  }

  Future<void> _fetchStudentDashboard() async {
    try {
      final data = await _studentPanelService.getDashboard();
      if (mounted) {
        setState(() {
          _studentDashboardData = data;
        });
      }
    } catch (e) {
      print('Dashboard: Error fetching student dashboard: $e');
    }
  }

  Future<void> _fetchNextAppointment() async {
    try {
      final appts = await _parentService.getAppointments(forParent: false);
      if (appts.isNotEmpty) {
        final datedAppts = appts.where((a) => a.appointmentDate != null).toList();
        if (datedAppts.isNotEmpty) {
          datedAppts.sort((a, b) => a.appointmentDate!.compareTo(b.appointmentDate!));
          final upcoming = datedAppts.where((a) => a.appointmentDate!.isAfter(DateTime.now())).toList();
          if (mounted && upcoming.isNotEmpty) {
            setState(() {
              _nextAppointment = upcoming.first;
            });
          }
        }
      }
    } catch (e) {
      print('Dashboard: Error fetching appointments: $e');
    }
  }

  Future<void> _fetchStreakStatus() async {
    try {
      // First check-in then get status
      await _gamificationService.checkIn();
      final status = await _gamificationService.getStreakStatus();
      if (mounted) {
        setState(() {
          _currentStreakStatus = status;
        });
      }
    } catch (e) {
      print('Dashboard: Error fetching streak status: $e');
    }
  }



  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingDashboard) {
      return const DashboardSkeleton();
    }

    return Consumer<LeaderboardProvider>(
      builder: (context, leaderboardProvider, child) {
        return Scaffold(
          backgroundColor: AppTheme.surfaceLight,
          body: FadeTransition(
            opacity: _fadeAnimation,
            child: RefreshIndicator(
              color: AppTheme.accentPurple,
              onRefresh: _loadAllDashboardData,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  _buildModernHeader(),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spacingMd),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildQuickStats(),
                          const SizedBox(height: AppTheme.spacingLg),
                          _buildQuickActionsGrid(),
                          const SizedBox(height: AppTheme.spacingLg),
                          _buildWeakTopicsWidget(),
                          const SizedBox(height: AppTheme.spacingLg),
                          _buildNextAppointmentWidget(),
                          const SizedBox(height: AppTheme.spacingLg),
                          _buildDailyProgress(),
                          _buildLeagueStandingCard(),
                          const SizedBox(height: AppTheme.spacingLg),
                          _buildTodayProgram(),
                          const SizedBox(height: AppTheme.spacingXl),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildModernHeader() {
    return Consumer2<AuthProvider, LeaderboardProvider>(
      builder: (context, authProvider, leaderboardProvider, child) {
        final userName = authProvider.userName.split(' ').first;
        final totalXP = _studentDashboardData?['totalXp'] ?? leaderboardProvider.totalXp;
        final currentStreak = _studentDashboardData?['currentStreak'] ?? _currentStreakStatus?.currentStreak ?? 0;
            return SliverAppBar(
          expandedHeight: 250,
          floating: false,
          pinned: true,
          backgroundColor: AppTheme.primaryDark,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: const BoxDecoration(
                gradient: AppTheme.primaryGradient,
              ),
              child: Stack(
                children: [
                  // Decorative circles
                  Positioned(
                    top: -50,
                    right: -50,
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.1),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -30,
                    left: -30,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.05),
                      ),
                    ),
                  ),
                  // Content
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spacingMd),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.wb_sunny_rounded,
                                      color: AppTheme.accentYellow,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      _getGreeting(),
                                      style: AppTheme.caption.copyWith(
                                        color: AppTheme.textOnDarkMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              _buildNotificationBell(),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Merhaba, $userName! 👋',
                            style: AppTheme.heading1.copyWith(
                              color: AppTheme.textOnDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Bugün harika bir gün için hazır mısın?',
                            style: AppTheme.bodyMedium.copyWith(
                              color: AppTheme.textOnDarkMuted,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 12,
                            runSpacing: 8,
                            children: [
                              _GlassStatChip(
                                icon: Icons.local_fire_department_rounded,
                                iconColor: AppTheme.accentOrange,
                                value: '$currentStreak',
                                label: 'gün streak',
                              ),
                              _GlassStatChip(
                                icon: Icons.star_rounded,
                                iconColor: AppTheme.accentYellow,
                                value: '$totalXP',
                                label: 'XP',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Günaydın';
    if (hour < 18) return 'İyi günler';
    return 'İyi akşamlar';
  }

  Widget _buildNotificationBell() {
    return Consumer<NotificationProvider>(
      builder: (context, provider, _) {
        return Stack(
          alignment: Alignment.center,
          children: [
            IconButton(
              icon: const Icon(
                Icons.notifications_none_rounded,
                color: Colors.white,
                size: 26,
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const StudentNotificationsScreen(initialIndex: 0)),
                );
              },
            ),
            if (provider.unreadCount > 0)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.redAccent,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 16,
                    minHeight: 16,
                  ),
                  child: Text(
                    '${provider.unreadCount}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildQuickStats() {
    return Consumer<LeaderboardProvider>(
      builder: (context, leaderboardProvider, child) {
        final todayXP = leaderboardProvider.todayXp;
        final weekXP = leaderboardProvider.weekXp;
        final rank = _studentDashboardData?['leagueRank'] ?? leaderboardProvider.userGeneralRank ?? 0;
        
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
            Text(
              'Hızlı Bakış',
              style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary),
            ),
            const SizedBox(height: AppTheme.spacingMd),
            Row(
              children: [
                Expanded(
                  child: _QuickStatCard(
                    title: 'Bugün',
                    value: '+$todayXP XP',
                    icon: Icons.today_rounded,
                    gradient: AppTheme.greenGradient,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickStatCard(
                    title: 'Bu Hafta',
                    value: '+$weekXP XP',
                    icon: Icons.date_range_rounded,
                    gradient: AppTheme.blueGradient,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickStatCard(
                    title: 'Sıralama',
                    value: rank > 0 ? '#$rank' : '-',
                    icon: Icons.emoji_events_rounded,
                    gradient: AppTheme.orangeGradient,
            ),
          ),
        ],
      ),
          ],
        );
      },
    );
  }

  Widget _buildQuickActionsGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hızlı Erişim',
          style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary),
        ),
        const SizedBox(height: AppTheme.spacingMd),
        Row(
          children: [
            Expanded(
              child: _QuickActionCard(
                title: 'Duyurular',
                subtitle: 'Duyuru & Mesaj',
                icon: Icons.campaign_rounded,
                color: AppTheme.accentBlue,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const StudentAnnouncementsScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickActionCard(
                title: 'Ödevlerim',
                subtitle: 'Ödev & Teslim',
                icon: Icons.assignment_rounded,
                color: AppTheme.accentGreen,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const StudentHomeworksScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickActionCard(
                title: 'Randevularım',
                subtitle: 'Etüt Planla',
                icon: Icons.calendar_month_rounded,
                color: AppTheme.accentPurple,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const StudentAppointmentsScreen(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _QuickActionCard(
                title: 'Pomodoro',
                subtitle: 'Odaklan & Çalış',
                icon: Icons.timer_rounded,
                color: AppTheme.accentOrange,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PomodoroScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickActionCard(
                title: 'Okul Notları',
                subtitle: 'Sınav & Karne',
                icon: Icons.history_edu_rounded,
                color: const Color(0xFFEC4899),
                onTap: () {
                  final authProvider = Provider.of<AuthProvider>(context, listen: false);
                  final sId = int.tryParse(authProvider.user?.id ?? '') ?? 0;
                  if (sId > 0) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OfficialExamsScreen(
                          studentId: sId,
                          isParent: false,
                          studentName: authProvider.user?.fullName,
                        ),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Kullanıcı bilgisi alınamadı.')),
                    );
                  }
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickActionCard(
                title: 'Quizlerim',
                subtitle: 'Eksikleri Kapat',
                icon: Icons.psychology_rounded,
                color: const Color(0xFFFF9600),
                onTap: () {
                  _showWeakTopicsBottomSheet(context);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }


  Widget _buildDailyProgress() {
    return Consumer<ProgramProvider>(
      builder: (context, programProvider, child) {
        final progress = programProvider.todayProgress;
        final progressPercentage = (progress * 100).toInt();
        final completedSessions = programProvider.completedTodaySessions.length;
        final totalSessions = programProvider.todaysSessions.length;
        
        return Container(
          padding: const EdgeInsets.all(AppTheme.spacingLg),
          decoration: AppTheme.cardDecoration(
            borderRadius: AppTheme.radiusXl,
            shadow: AppTheme.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Günlük Hedef',
                        style: AppTheme.heading3.copyWith(
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$completedSessions / $totalSessions görev tamamlandı',
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  _buildCircularProgress(progress, progressPercentage),
                ],
              ),
              const SizedBox(height: AppTheme.spacingMd),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: AppTheme.surfaceLight,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    progress >= 1.0 ? AppTheme.success : AppTheme.accentPurple,
                  ),
                ),
              ),
              if (progress >= 1.0) ...[
                const SizedBox(height: AppTheme.spacingMd),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.celebration_rounded,
                        color: AppTheme.success,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                          Text(
                        'Tebrikler! Günlük hedefe ulaştın! 🎉',
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.success,
                          fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildCircularProgress(double progress, int percentage) {
    return SizedBox(
      width: 70,
      height: 70,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: progress,
            strokeWidth: 6,
            strokeCap: StrokeCap.round,
            backgroundColor: AppTheme.surfaceLight,
            valueColor: AlwaysStoppedAnimation<Color>(
              progress >= 1.0 ? AppTheme.success : AppTheme.accentPurple,
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$percentage%',
                  style: AppTheme.bodyLarge.copyWith(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTodayProgram() {
    return Consumer<ProgramProvider>(
      builder: (context, programProvider, child) {
        final todaySessions = programProvider.todaysSessions;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
        children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Günün Programı',
                  style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary),
                ),
          Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
                    color: AppTheme.accentPurple.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    programProvider.todayName,
                    style: AppTheme.caption.copyWith(
                      color: AppTheme.accentPurple,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingMd),
            if (todaySessions.isEmpty)
              _buildEmptyState()
            else
              ...todaySessions.asMap().entries.map((entry) {
                final index = entry.key;
                final session = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _ModernSessionCard(
                    session: session,
                    index: index,
                    onTap: () => _startSession(session, index, programProvider),
                  ),
                );
              }),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingXl),
      width: double.infinity,
      decoration: AppTheme.cardDecoration(
        borderRadius: AppTheme.radiusXl,
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppTheme.accentPurple.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.calendar_month_rounded,
              size: 40,
              color: AppTheme.accentPurple,
            ),
          ),
          const SizedBox(height: AppTheme.spacingMd),
          Text(
            'Henüz Programın Yok',
            style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 8),
          Text(
            'Yapay zeka asistanınla kendine özel\nbir çalışma programı oluştur!',
            style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }



  void _startSession(StudySession session, int index, ProgramProvider programProvider) {
    if (!session.isCompleted) {
      final pomodoroProvider = Provider.of<PomodoroProvider>(context, listen: false);
      pomodoroProvider.startStudySession(session, index, programProvider.todayName);
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PomodoroScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${session.subject} zaten tamamlandı! ✅'),
          backgroundColor: AppTheme.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          ),
        ),
      );
    }
  }
  Widget _buildNextAppointmentWidget() {
    if (_nextAppointment == null) {
      return const SizedBox.shrink();
    }

    final apptDate = _nextAppointment!.appointmentDate;
    final dateStr = apptDate != null 
        ? '${apptDate.day}.${apptDate.month}.${apptDate.year}'
        : 'Belirtilmedi';
    final timeStr = _nextAppointment!.startTime ?? 'Belirtilmedi';
    final teacherName = _nextAppointment!.teacherName;
    final subject = _nextAppointment!.notes ?? 'Birebir Görüşme';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const StudentAppointmentsScreen(),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spacingLg),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppTheme.accentPurple, Color(0xFF8B5CF6)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppTheme.radiusXl),
          boxShadow: AppTheme.glowShadow(AppTheme.accentPurple),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.alarm_on_rounded, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Sıradaki Randevu', style: TextStyle(color: Colors.white70, fontSize: 10)),
                            const SizedBox(height: 2),
                            Text(
                              subject,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Yaklaşıyor',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(Icons.person_rounded, color: Colors.white70, size: 14),
                const SizedBox(width: 6),
                Text(
                  'Danışman: $teacherName',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded, color: Colors.white70, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      '$dateStr - Saat: $timeStr',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ],
                ),
                const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 16),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeagueStandingCard() {
    return Consumer<LeaderboardProvider>(
      builder: (context, provider, child) {
        final rank = provider.rankInLeague;
        final total = provider.totalUsersInLeague;
        final totalXp = provider.totalXp;

        return Container(
          margin: const EdgeInsets.only(top: 16),
          padding: const EdgeInsets.all(AppTheme.spacingLg),
          decoration: BoxDecoration(
            color: AppTheme.cardLight,
            borderRadius: BorderRadius.circular(AppTheme.radiusXl),
            boxShadow: AppTheme.softShadow,
            border: Border.all(
              color: AppTheme.accentPurple.withOpacity(0.12),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.accentPurple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: AppTheme.accentYellow,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lig Sıralaman',
                      style: AppTheme.heading3.copyWith(
                        color: AppTheme.textPrimary,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Toplam $totalXp XP ile $total öğrenci arasındasın',
                      style: AppTheme.caption.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppTheme.accentPurple,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
                child: Text(
                  rank > 0 ? '#$rank' : '-',
                  style: AppTheme.bodyLarge.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWeakTopicsWidget() {
    return Consumer<TrialProvider>(
      builder: (context, trialProvider, child) {
        if (trialProvider.isLoading && trialProvider.detailedTrials.isEmpty) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(
                child: CircularProgressIndicator(color: AppTheme.accentPurple),
              ),
            ),
          );
        }

        final weakTopics = _getWeakTopics(trialProvider.detailedTrials);
        if (weakTopics.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Eksiklerini Kapat',
                      style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Son denemelerindeki yanlış ve boşlara göre önerilenler',
                      style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingMd),
            SizedBox(
              height: 145,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: weakTopics.length.clamp(0, 5),
                itemBuilder: (context, index) {
                  final topic = weakTopics[index];
                  final subject = topic['subjectName'] as String;
                  final topicName = topic['topicName'] as String;
                  final wrongs = topic['wrongAnswers'] as int;
                  final empties = topic['emptyAnswers'] as int;
                  
                  final subjectColor = SubjectColors.getColor(subject);
                  
                  return Container(
                    width: 220,
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      boxShadow: AppTheme.softShadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: subjectColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                subject,
                                style: AppTheme.caption.copyWith(
                                  color: subjectColor,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 9,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              topicName,
                              style: AppTheme.bodySmall.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${wrongs}Y ${empties}B',
                              style: AppTheme.caption.copyWith(
                                color: AppTheme.error,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => RemedialQuizScreen(
                                      subjectName: subject,
                                      topicName: topicName,
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: AppTheme.accentPurple,
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: AppTheme.glowShadow(AppTheme.accentPurple),
                                ),
                                child: Text(
                                  'Çöz',
                                  style: AppTheme.caption.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  List<Map<String, dynamic>> _getWeakTopics(List<TrialExamDto> detailedTrials) {
    final List<Map<String, dynamic>> weakTopics = [];
    final Set<String> seenTopics = {};
    
    for (var trial in detailedTrials.reversed) {
      for (var subjectScore in trial.subjectScores) {
        for (var topicScore in subjectScore.topicScores) {
          final hasMistakes = topicScore.wrongAnswers > 0 || topicScore.emptyAnswers > 0;
          if (hasMistakes && !seenTopics.contains(topicScore.topicName)) {
            seenTopics.add(topicScore.topicName);
            weakTopics.add({
              'subjectName': subjectScore.subjectName,
              'topicName': topicScore.topicName,
              'wrongAnswers': topicScore.wrongAnswers,
              'emptyAnswers': topicScore.emptyAnswers,
              'correctAnswers': topicScore.correctAnswers,
            });
          }
        }
      }
    }
    return weakTopics;
  }

  void _showWeakTopicsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
          ),
          child: Consumer<TrialProvider>(
            builder: (context, trialProvider, child) {
              final weakTopics = _getWeakTopics(trialProvider.detailedTrials);
              
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Eksik Konularım (Quizler)',
                    style: AppTheme.heading2.copyWith(color: AppTheme.textPrimary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Son denemelerinde yanlış veya boş bıraktığın konular',
                    style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 20),
                  if (trialProvider.isLoading && trialProvider.detailedTrials.isEmpty)
                    const Center(child: CircularProgressIndicator(color: AppTheme.accentPurple))
                  else if (weakTopics.isEmpty)
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.stars_rounded, size: 64, color: AppTheme.success),
                            const SizedBox(height: 12),
                            Text(
                              'Harika! Hiç Eksik Konun Yok',
                              style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Denemelerindeki tüm soruları doğru yanıtladın.',
                              style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: weakTopics.length,
                        itemBuilder: (context, index) {
                          final topic = weakTopics[index];
                          final subject = topic['subjectName'] as String;
                          final topicName = topic['topicName'] as String;
                          final wrongs = topic['wrongAnswers'] as int;
                          final empties = topic['emptyAnswers'] as int;
                          final color = SubjectColors.getColor(subject);
                          
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                              boxShadow: AppTheme.softShadow,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: color.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          subject,
                                          style: AppTheme.caption.copyWith(
                                            color: color,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        topicName,
                                        style: AppTheme.bodyMedium.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '$wrongs Yanlış, $empties Boş',
                                        style: AppTheme.caption.copyWith(
                                          color: AppTheme.error,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(context); // Close bottom sheet
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => RemedialQuizScreen(
                                          subjectName: subject,
                                          topicName: topicName,
                                        ),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.accentPurple,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  ),
                                  child: const Text('Çöz'),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

// Glass Stat Chip
class _GlassStatChip extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _GlassStatChip({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: AppTheme.glassDecoration(borderRadius: 16),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 8),
              Text(
            value,
            style: AppTheme.bodyLarge.copyWith(
              color: AppTheme.textOnDark,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 4),
                    Text(
            label,
            style: AppTheme.caption.copyWith(
              color: AppTheme.textOnDarkMuted,
            ),
          ),
        ],
      ),
    );
  }
}

// Quick Stat Card
class _QuickStatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final LinearGradient gradient;

  const _QuickStatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        boxShadow: AppTheme.glowShadow(gradient.colors.first),
        ),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Icon(icon, color: Colors.white.withOpacity(0.9), size: 22),
          const SizedBox(height: 10),
            Text(
            value,
            style: AppTheme.bodyLarge.copyWith(
                color: Colors.white,
              fontWeight: FontWeight.w700,
              ),
            ),
            Text(
            title,
            style: AppTheme.caption.copyWith(
              color: Colors.white.withOpacity(0.8),
              ),
            ),
          ],
      ),
    );
  }
}

// Modern Session Card
class _ModernSessionCard extends StatelessWidget {
  final StudySession session;
  final int index;
  final VoidCallback? onTap;

  const _ModernSessionCard({
    required this.session,
    required this.index,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = SubjectColors.getColor(session.subject);
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        decoration: BoxDecoration(
          color: AppTheme.cardLight,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          border: Border.all(
            color: session.isCompleted 
                ? AppTheme.success.withOpacity(0.3)
                : color.withOpacity(0.2),
            width: 1.5,
          ),
          boxShadow: AppTheme.softShadow,
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: session.isCompleted 
                    ? AppTheme.success.withOpacity(0.1)
                    : color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              ),
              child: Icon(
                session.isCompleted ? Icons.check_circle_rounded : session.icon,
                color: session.isCompleted ? AppTheme.success : color,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    session.subject,
                    style: AppTheme.bodyLarge.copyWith(
                      color: session.isCompleted 
                          ? AppTheme.textMuted 
                          : AppTheme.textPrimary,
                      fontWeight: FontWeight.w600,
                      decoration: session.isCompleted 
                          ? TextDecoration.lineThrough 
                          : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    session.topic,
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.textSecondary,
                      decoration: session.isCompleted 
                          ? TextDecoration.lineThrough 
                          : null,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _InfoChip(
                        icon: Icons.schedule_rounded,
                        label: '${session.duration} dk',
                      ),
                      const SizedBox(width: 8),
                      _InfoChip(
                        icon: Icons.speed_rounded,
                        label: session.difficulty,
                        color: color,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (!session.isCompleted)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withOpacity(0.8)],
                ),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
                child: Text(
                  'Başlat',
                  style: AppTheme.caption.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            else
              const Icon(
                Icons.check_circle_rounded,
                color: AppTheme.success,
                size: 28,
              ),
          ],
        ),
      ),
    );
  }

}

// Info Chip
class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;

  const _InfoChip({
    required this.icon,
    required this.label,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final chipColor = color ?? AppTheme.textMuted;
    return Row(
      mainAxisSize: MainAxisSize.min,
        children: [
        Icon(icon, size: 12, color: chipColor),
        const SizedBox(width: 4),
          Text(
          label,
          style: AppTheme.caption.copyWith(
            color: chipColor,
          ),
        ),
      ],
    );
  }
}

// AI Suggestion Card
class _AISuggestionCard extends StatelessWidget {
  final String title;
  final String description;
  final String duration;
  final String priority;
  final VoidCallback? onTap;

  const _AISuggestionCard({
    required this.title,
    required this.description,
    required this.duration,
    required this.priority,
    this.onTap,
  });

  Color get _priorityColor {
    switch (priority) {
      case 'Yüksek':
        return AppTheme.error;
      case 'Orta':
        return AppTheme.warning;
      default:
        return AppTheme.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        decoration: BoxDecoration(
          color: AppTheme.cardLight,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          border: Border.all(
            color: AppTheme.accentPurple.withOpacity(0.15),
            width: 1,
          ),
          boxShadow: AppTheme.softShadow,
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: AppTheme.purpleGradient,
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              ),
              child: const Icon(
                Icons.lightbulb_rounded,
                color: Colors.white,
                size: 24,
            ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                    title,
                          style: AppTheme.bodyLarge.copyWith(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w600,
                        ),
                      ),
                      ),
                        Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                          decoration: BoxDecoration(
                          color: _priorityColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                          priority,
                          style: AppTheme.caption.copyWith(
                            color: _priorityColor,
                            fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.accentPurple.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusXs),
              ),
              child: Text(
                duration,
                style: AppTheme.caption.copyWith(
                  color: AppTheme.accentPurple,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(
            color: color.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: color,
                size: 24,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: AppTheme.bodyLarge.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: AppTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: AppTheme.caption.copyWith(
                color: AppTheme.textMuted,
                fontSize: 9,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

