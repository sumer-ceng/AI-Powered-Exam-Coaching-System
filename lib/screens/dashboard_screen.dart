import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/program_provider.dart';
import '../providers/pomodoro_provider.dart';
import '../providers/leaderboard_provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import 'pomodoro_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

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
      final leaderboardProvider = Provider.of<LeaderboardProvider>(context, listen: false);
      leaderboardProvider.loadUserLeague();
      leaderboardProvider.loadXpSummary();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: CustomScrollView(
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
                    _buildDailyProgress(),
                    const SizedBox(height: AppTheme.spacingLg),
                    _buildTodayProgram(),
                    const SizedBox(height: AppTheme.spacingLg),
                    _buildAISuggestions(),
                    const SizedBox(height: AppTheme.spacingXl),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernHeader() {
    return Consumer2<AuthProvider, LeaderboardProvider>(
      builder: (context, authProvider, leaderboardProvider, child) {
        final userName = authProvider.userName.split(' ').first;
        final totalXP = leaderboardProvider.totalXp;
        final currentStreak = leaderboardProvider.currentStreak;
        
        return SliverAppBar(
          expandedHeight: 220,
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
                            ],
                          ),
                          const SizedBox(height: 12),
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
                            const SizedBox(height: 16),
                          Row(
                            children: [
                              _GlassStatChip(
                                icon: Icons.local_fire_department_rounded,
                                iconColor: AppTheme.accentOrange,
                                value: '$currentStreak',
                                label: 'gün streak',
                              ),
                              const SizedBox(width: 12),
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

  Widget _buildQuickStats() {
    return Consumer<LeaderboardProvider>(
      builder: (context, leaderboardProvider, child) {
        final todayXP = leaderboardProvider.todayXp;
        final weekXP = leaderboardProvider.weekXp;
        final rank = leaderboardProvider.userGeneralRank ?? 0;
        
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
              Icons.self_improvement_rounded,
              size: 40,
              color: AppTheme.accentPurple,
            ),
          ),
          const SizedBox(height: AppTheme.spacingMd),
          Text(
            'Bugün dinlenme günü! 🧘',
            style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 8),
          Text(
            'Kendine zaman ayır veya eski konuları tekrar et',
            style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAISuggestions() {
    return Consumer<ProgramProvider>(
      builder: (context, programProvider, child) {
        final recommendations = programProvider.todayRecommendations;
        
        return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
        children: [
              Container(
                  padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    gradient: AppTheme.purpleGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'AI Önerileri',
                  style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary),
              ),
            ],
          ),
            const SizedBox(height: AppTheme.spacingMd),
            ...recommendations.map((rec) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _AISuggestionCard(
                title: rec.title,
                description: rec.description,
                duration: '${rec.estimatedTime} dk',
                priority: rec.priority,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PomodoroScreen()),
                  );
                },
              ),
            )),
          ],
        );
      },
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
