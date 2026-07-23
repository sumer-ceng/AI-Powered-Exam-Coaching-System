import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/leaderboard_provider.dart';
import '../providers/trial_provider.dart';
import '../providers/pomodoro_provider.dart';
import '../theme/app_theme.dart';
import '../providers/app_state_provider.dart';
import 'auth_screen.dart';
import 'achievements_screen.dart';
import 'official_exams_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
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
      _loadData();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final leaderboardProvider = Provider.of<LeaderboardProvider>(context, listen: false);
    final trialProvider = Provider.of<TrialProvider>(context, listen: false);
    final pomodoroProvider = Provider.of<PomodoroProvider>(context, listen: false);
    
    await Future.wait([
      leaderboardProvider.loadUserLeague(),
      leaderboardProvider.loadXpSummary(),
      trialProvider.loadTrials(),
      pomodoroProvider.loadStats(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: CustomScrollView(
          slivers: [
            _buildProfileHeader(),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spacingMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                    _buildStatsGrid(),
                    const SizedBox(height: AppTheme.spacingLg),
                    _buildAchievements(),
                    const SizedBox(height: AppTheme.spacingLg),
                    _buildSettings(),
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

  Widget _buildProfileHeader() {
    return Consumer2<AuthProvider, LeaderboardProvider>(
      builder: (context, authProvider, leaderboardProvider, child) {
        final totalXP = leaderboardProvider.totalXp;
        final currentStreak = leaderboardProvider.currentStreak;
        final rankInLeague = leaderboardProvider.rankInLeague;
        
        // Lig bilgileri
        final leagueName = leaderboardProvider.currentLeagueName;
        final leagueProgress = leaderboardProvider.leagueProgress;
        
        final userName = authProvider.userName;
        
        return SliverAppBar(
          expandedHeight: 300,
          floating: false,
          pinned: true,
          backgroundColor: AppTheme.accentGreen,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: const BoxDecoration(
                gradient: AppTheme.greenGradient,
              ),
              child: Stack(
                children: [
                  // Decorative elements
                  Positioned(
                    top: -80,
                    right: -80,
                    child: Container(
                      width: 250,
                      height: 250,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.1),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -40,
                    left: -40,
                    child: Container(
                      width: 150,
                      height: 150,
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
                        mainAxisAlignment: MainAxisAlignment.end,
            children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              // Avatar
                              Stack(
                                children: [
                                  Container(
                                    width: 90,
                                    height: 90,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white.withOpacity(0.2),
                                      border: Border.all(
                                        color: Colors.white.withOpacity(0.5),
                                        width: 3,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        userName.isNotEmpty 
                                            ? userName[0].toUpperCase() 
                                            : '?',
                                        style: AppTheme.heading1.copyWith(
                                          color: Colors.white,
                                          fontSize: 40,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.2),
                                            blurRadius: 4,
                                          ),
                                        ],
                                      ),
                                      child: Center(
                                        child: Text(
                                          _getLeagueEmoji(leagueName),
                                          style: const TextStyle(fontSize: 18),
                                        ),
                                      ),
                                    ),
          ),
        ],
      ),
                              const SizedBox(width: 16),
                              // User info
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
            children: [
                                    Text(
                                      userName,
                                      style: AppTheme.heading2.copyWith(
                                        color: Colors.white,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 8),
                                    _buildLeagueProgress(leagueName, leagueProgress, leaderboardProvider.xpToNextLeague),
                                  ],
                                ),
            ),
          ],
        ),
                          const SizedBox(height: 20),
                          // Stats row
                          Row(
            children: [
                              Expanded(
                                child: _GlassStatCard(
                                  icon: Icons.local_fire_department_rounded,
                                  iconColor: AppTheme.accentOrange,
                                  value: '$currentStreak',
                                  label: 'gün streak',
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _GlassStatCard(
                                  icon: Icons.star_rounded,
                                  iconColor: AppTheme.accentYellow,
                                  value: '$totalXP',
                                  label: 'XP',
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _GlassStatCard(
                                  icon: Icons.emoji_events_rounded,
                                  iconColor: AppTheme.accentYellow,
                                  value: rankInLeague > 0 ? '#$rankInLeague' : '-',
                                  label: 'lig sırası',
                                ),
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

  String _getLeagueEmoji(String leagueName) {
    switch (leagueName.toLowerCase()) {
      case 'bronz':
        return '🥉';
      case 'gümüş':
        return '🥈';
      case 'altın':
        return '🥇';
      case 'platin':
        return '💎';
      case 'elmas':
        return '👑';
      default:
        return '🏆';
    }
  }

  Widget _buildLeagueProgress(String leagueName, double progress, int xpToNext) {
    return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
            children: [
              Text(
              '$leagueName Ligi ${_getLeagueEmoji(leagueName)}',
              style: AppTheme.caption.copyWith(
                color: Colors.white.withOpacity(0.9),
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            if (xpToNext > 0)
              Text(
              '$xpToNext XP',
              style: AppTheme.caption.copyWith(
                color: Colors.white.withOpacity(0.9),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress / 100,
            minHeight: 6,
            backgroundColor: Colors.white.withOpacity(0.3),
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid() {
    return Consumer3<TrialProvider, PomodoroProvider, LeaderboardProvider>(
      builder: (context, trialProvider, pomodoroProvider, leaderboardProvider, child) {
        final stats = pomodoroProvider.stats;
        final totalTrials = trialProvider.trials.length;
        final totalMinutesStudied = stats?.totalMinutesStudied ?? 0;
        final totalHours = (totalMinutesStudied / 60).toStringAsFixed(1);
        final totalSessions = stats?.totalSessions ?? 0;
        final currentStreak = leaderboardProvider.currentStreak;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'İstatistikler',
              style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary),
            ),
            const SizedBox(height: AppTheme.spacingMd),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    title: 'Deneme',
                    value: '$totalTrials',
                    icon: Icons.quiz_rounded,
                    gradient: AppTheme.greenGradient,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    title: 'Pomodoro',
                    value: '$totalSessions',
                    icon: Icons.timer_rounded,
                    gradient: AppTheme.blueGradient,
                  ),
          ),
        ],
      ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    title: 'Streak',
                    value: '$currentStreak gün',
                    icon: Icons.local_fire_department_rounded,
                    gradient: AppTheme.orangeGradient,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    title: 'Çalışma',
                    value: '$totalHours saat',
                    icon: Icons.schedule_rounded,
                    gradient: AppTheme.purpleGradient,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildAchievements() {
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AchievementsScreen()),
              );
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: AppTheme.orangeGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.emoji_events_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Başarımlar',
                      style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary),
                    ),
                  ],
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: AppTheme.textSecondary,
                ),
              ],
            ),
          ),
        const SizedBox(height: AppTheme.spacingMd),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.0,
          children: [
            _AchievementCard(
              title: 'İlk Deneme',
              description: 'İlk denemeni tamamla',
              icon: Icons.star_rounded,
              isUnlocked: true,
              color: AppTheme.accentYellow,
            ),
            _AchievementCard(
              title: '7 Gün Streak',
              description: '7 gün üst üste çalış',
              icon: Icons.local_fire_department_rounded,
              isUnlocked: true,
              color: AppTheme.accentOrange,
            ),
            _AchievementCard(
              title: '100+ Net',
              description: 'Bir denemede 100+ net',
              icon: Icons.trending_up_rounded,
              isUnlocked: false,
              color: AppTheme.accentGreen,
            ),
            _AchievementCard(
              title: 'Top 100',
              description: 'Sıralamada ilk 100',
              icon: Icons.emoji_events_rounded,
              isUnlocked: false,
              color: AppTheme.accentPurple,
                  ),
                ],
              ),
      ],
    );
  }

  Widget _buildSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ayarlar',
          style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary),
        ),
        const SizedBox(height: AppTheme.spacingMd),
        _SettingsItem(
          icon: Icons.person_rounded,
          title: 'Profil Bilgileri',
          subtitle: 'Ad, e-posta bilgilerini görüntüle',
          onTap: _showProfileInfo,
        ),
        _SettingsItem(
          icon: Icons.history_edu_rounded,
          title: 'Okul Notları',
          subtitle: 'Yazılı sınav sonuçları ve karne notları',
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
        _SettingsItem(
          icon: Icons.notifications_rounded,
          title: 'Bildirimler',
          subtitle: 'Hatırlatmalar ve güncellemeler',
          onTap: _showNotificationsDialog,
        ),
        _SettingsItem(
          icon: Icons.security_rounded,
          title: 'Gizlilik',
          subtitle: 'Gizlilik ayarları',
          onTap: _showPrivacyDialog,
        ),
        _SettingsItem(
          icon: Icons.help_rounded,
          title: 'Yardım',
          subtitle: 'SSS ve destek',
          onTap: _showHelpDialog,
        ),
        _SettingsItem(
          icon: Icons.logout_rounded,
          title: 'Çıkış Yap',
          subtitle: 'Hesabından çıkış yap',
          isDestructive: true,
          onTap: () => _showLogoutDialog(),
        ),
      ],
    );
  }

  void _showProfileInfo() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppTheme.spacingLg),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
                        mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.textMuted.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Profil Bilgileri',
              style: AppTheme.heading2.copyWith(color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 20),
            _ProfileInfoRow(
              icon: Icons.person_rounded,
              label: 'Ad Soyad',
              value: authProvider.userName,
            ),
            _ProfileInfoRow(
              icon: Icons.email_rounded,
              label: 'E-posta',
              value: authProvider.userEmail,
            ),
            const SizedBox(height: 20),
                  ],
                ),
              ),
    );
  }

  void _showNotificationsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Bildirim Ayarları'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SwitchListTile(
              title: const Text('Sınav Hatırlatmaları'),
              value: true,
              onChanged: (val) {},
              activeColor: AppTheme.accentBlue,
            ),
            SwitchListTile(
              title: const Text('Günlük Motivasyon'),
              value: true,
              onChanged: (val) {},
              activeColor: AppTheme.accentBlue,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Gizlilik Politikası'),
        content: const SingleChildScrollView(
          child: Text(
            'Verileriniz güvenle saklanmaktadır. Kişisel bilgileriniz üçüncü şahıslarla paylaşılmaz.\n\n'
            'Detaylı bilgi için web sitemizi ziyaret edebilirsiniz.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Kapat'),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Yardım ve Destek'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               Text('Sıkça Sorulan Sorular:', style: TextStyle(fontWeight: FontWeight.bold)),
               SizedBox(height: 8),
               Text('• Deneme nasıl eklenir?'),
               Text('  Ana sayfadaki "+" butonuna basarak ekleyebilirsiniz.'),
               SizedBox(height: 8),
               Text('• Pomodoro sayacı nasıl çalışır?'),
               Text('  Çalışma sekmesinden süreyi başlatabilirsiniz.'),
               SizedBox(height: 16),
               Text('İletişim: destek@comentor.com'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final appStateProvider = Provider.of<AppStateProvider>(context, listen: false);
    
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        ),
        title: Text(
          'Çıkış Yap',
          style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary),
        ),
        content: Text(
          'Hesabınızdan çıkış yapmak istediğinize emin misiniz?',
          style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'İptal',
              style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () async {
              // Close dialog first
              Navigator.pop(dialogContext);

              // Perform logout
              await authProvider.logout();
              await appStateProvider.logout();
              
              if (context.mounted) {
                 Navigator.of(context).pushAndRemoveUntil(
                   MaterialPageRoute(builder: (context) => const AuthScreen()),
                   (route) => false,
                 );
              }
            },
            child: Text(
              'Çıkış Yap',
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Glass Stat Card
class _GlassStatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _GlassStatCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: AppTheme.glassDecoration(borderRadius: 16),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTheme.bodyLarge.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            label,
            style: AppTheme.caption.copyWith(
              color: Colors.white.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }
}

// Stat Card
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final LinearGradient gradient;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        boxShadow: AppTheme.glowShadow(gradient.colors.first),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
          Text(
            value,
                  style: AppTheme.heading3.copyWith(color: Colors.white),
            ),
          Text(
            title,
                  style: AppTheme.caption.copyWith(
                    color: Colors.white.withOpacity(0.8),
            ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Achievement Card
class _AchievementCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final bool isUnlocked;
  final Color color;

  const _AchievementCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.isUnlocked,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      decoration: BoxDecoration(
        color: AppTheme.cardLight,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(
          color: isUnlocked 
              ? color.withOpacity(0.3) 
              : AppTheme.textMuted.withOpacity(0.2),
          width: 1.5,
        ),
        boxShadow: isUnlocked ? AppTheme.glowShadow(color) : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isUnlocked 
                  ? color.withOpacity(0.1) 
                  : AppTheme.textMuted.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon, 
              color: isUnlocked ? color : AppTheme.textMuted,
              size: 24,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: AppTheme.bodyMedium.copyWith(
              color: isUnlocked ? AppTheme.textPrimary : AppTheme.textMuted,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            description,
            style: AppTheme.caption.copyWith(
              color: AppTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// Settings Item
class _SettingsItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool isDestructive;

  const _SettingsItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppTheme.cardLight,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          boxShadow: AppTheme.softShadow,
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isDestructive 
                    ? AppTheme.error.withOpacity(0.1)
                    : AppTheme.accentBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              ),
              child: Icon(
                icon,
                color: isDestructive ? AppTheme.error : AppTheme.accentBlue,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTheme.bodyLarge.copyWith(
                      color: isDestructive 
                          ? AppTheme.error 
                          : AppTheme.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: AppTheme.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

// Profile Info Row
class _ProfileInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.accentPurple, size: 22),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTheme.caption.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
              Text(
                value,
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
