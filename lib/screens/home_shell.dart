import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'dashboard_screen.dart';
import 'schedule_screen.dart';
import 'exams_screen.dart';
import 'profile_screen.dart';
import 'leagues_screen.dart';
import 'package:provider/provider.dart';
import '../providers/notification_provider.dart';
import '../providers/leaderboard_provider.dart';
import '../providers/trial_provider.dart';
import 'student_notifications_screen.dart';

class HomeShell extends StatefulWidget {
  final int initialIndex;

  const HomeShell({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int _currentIndex;

  final List<Widget> _pages = const [
    DashboardScreen(),
    ScheduleScreen(),
    ExamsScreen(),
    LeaguesScreen(),
    ProfileScreen(),
  ];

  final List<_NavItem> _navItems = const [
    _NavItem(icon: Icons.dashboard_rounded, label: 'Ana Sayfa'),
    _NavItem(icon: Icons.calendar_today_rounded, label: 'Program'),
    _NavItem(icon: Icons.quiz_rounded, label: 'Denemeler'),
    _NavItem(icon: Icons.emoji_events_rounded, label: 'Ligler'),
    _NavItem(icon: Icons.person_rounded, label: 'Profil'),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, _pages.length - 1);
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifProvider = Provider.of<NotificationProvider>(context, listen: false);
      notifProvider.initSignalRAndFCM();
      notifProvider.addListener(_onNotificationChange);
    });
  }

  void _onNotificationChange() {
    final notifProvider = Provider.of<NotificationProvider>(context, listen: false);
    final lastNotif = notifProvider.lastIncomingNotification;
    if (lastNotif != null) {
      _showNotificationSnackbar(lastNotif);
      notifProvider.clearLastIncomingNotification();
    }
  }

  void _showNotificationSnackbar(Map<String, dynamic> notif) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.notifications_active, color: Colors.white, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notif['title'] ?? 'Yeni Bildirim',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    notif['message'] ?? '',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        action: SnackBarAction(
          label: 'Gör',
          textColor: Colors.white,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StudentNotificationsScreen(initialIndex: 0)),
            );
          },
        ),
        backgroundColor: AppTheme.accentBlue,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  void dispose() {
    try {
      final notifProvider = Provider.of<NotificationProvider>(context, listen: false);
      notifProvider.removeListener(_onNotificationChange);
    } catch (_) {}
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: _buildModernBottomNav(),
    );
  }

  Widget _buildModernBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(
              _navItems.length,
              (index) => Expanded(
                child: _buildNavItem(index, _navItems[index]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, _NavItem item) {
    final isSelected = _currentIndex == index;
    
    return GestureDetector(
      onTap: () {
        if (_currentIndex != index) {
          setState(() {
            _currentIndex = index;
          });
          _refreshTab(index);
        }
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 4,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: isSelected 
              ? AppTheme.accentPurple.withOpacity(0.1) 
              : Colors.transparent,
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              item.icon,
              color: isSelected ? AppTheme.accentPurple : AppTheme.textMuted,
              size: 20,
            ),
            const SizedBox(height: 2),
            Text(
              item.label,
              style: TextStyle(
                fontSize: 9,
                color: isSelected ? AppTheme.accentPurple : AppTheme.textMuted,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }

  void _refreshTab(int index) {
    try {
      if (index == 0) {
        // Ana Sayfa - XP, lig durumu verilerini yenile
        final leaderboardProvider = Provider.of<LeaderboardProvider>(context, listen: false);
        leaderboardProvider.loadUserLeague();
        leaderboardProvider.loadXpSummary();
      } else if (index == 2) {
        // Denemeler - Denemeleri ve detaylarını yenile
        final trialProvider = Provider.of<TrialProvider>(context, listen: false);
        trialProvider.loadTrials(examType: trialProvider.selectedTrialType).then((_) {
          trialProvider.loadDetailedTrials();
        });
      } else if (index == 3) {
        // Ligler - Lig sıralamasını ve detaylarını yenile
        Provider.of<LeaderboardProvider>(context, listen: false).loadLeagueData();
      }
    } catch (e) {
      debugPrint('Sekme yenileme hatası: $e');
    }
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  
  const _NavItem({required this.icon, required this.label});
}
