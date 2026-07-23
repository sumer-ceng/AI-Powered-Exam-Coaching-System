import 'package:flutter/material.dart';
import '../models/achievement_models.dart';
import '../services/gamification_service.dart';
import '../theme/app_theme.dart';
import '../widgets/skeleton.dart';

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  final GamificationService _gamificationService = GamificationService();
  late Future<List<AchievementDto>> _achievementsFuture;

  @override
  void initState() {
    super.initState();
    _achievementsFuture = _gamificationService.getAllAchievements();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      appBar: AppBar(
        title: const Text('Başarımlar'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: AppTheme.heading3.copyWith(color: AppTheme.textPrimary),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FutureBuilder<List<AchievementDto>>(
        future: _achievementsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const _AchievementsSkeleton();
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline_rounded, color: AppTheme.error, size: 48),
                  const SizedBox(height: 16),
                  Text(
                    'Bir hata oluştu',
                    style: AppTheme.bodyLarge.copyWith(color: AppTheme.textPrimary),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _achievementsFuture = _gamificationService.getAllAchievements();
                      });
                    },
                    child: const Text('Tekrar Dene'),
                  ),
                ],
              ),
            );
          }

          final achievements = snapshot.data ?? [];

          if (achievements.isEmpty) {
            return Center(
              child: Text(
                'Henüz başarım bulunmuyor.',
                style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
              ),
            );
          }

          // Sort: Earned first, then by ID
          achievements.sort((a, b) {
            if (a.isEarned == b.isEarned) return a.id.compareTo(b.id);
            return b.isEarned ? 1 : -1; // Earned first
          });

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                _achievementsFuture = _gamificationService.getAllAchievements();
              });
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(AppTheme.spacingMd),
              itemCount: achievements.length,
              itemBuilder: (context, index) {
                return _AchievementCard(achievement: achievements[index]);
              },
            ),
          );
        },
      ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  final AchievementDto achievement;

  const _AchievementCard({required this.achievement});

  @override
  Widget build(BuildContext context) {
    final isEarned = achievement.isEarned;
    final baseColor = isEarned 
        ? (achievement.badgeColor != null 
            ? _parseColor(achievement.badgeColor!) 
            : AppTheme.accentPurple)
        : AppTheme.textMuted;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.cardLight,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(
          color: isEarned ? baseColor.withOpacity(0.3) : Colors.transparent,
          width: 1.5,
        ),
        boxShadow: isEarned ? [
          BoxShadow(
            color: baseColor.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ] : AppTheme.softShadow,
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacingMd),
            child: Row(
              children: [
                // Icon Section
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: isEarned ? baseColor.withOpacity(0.1) : AppTheme.surfaceLight,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _getIcon(achievement.icon),
                    color: isEarned ? baseColor : AppTheme.textMuted,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 16),
                // Text Section
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        achievement.name,
                        style: AppTheme.bodyLarge.copyWith(
                          color: isEarned ? AppTheme.textPrimary : AppTheme.textMuted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        achievement.description ?? '',
                        style: AppTheme.bodySmall.copyWith(
                          color: isEarned ? AppTheme.textSecondary : AppTheme.textMuted,
                        ),
                      ),
                      if (isEarned) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.success.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Kazanıldı',
                            style: AppTheme.caption.copyWith(
                              color: AppTheme.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Locked Overlay
          if (!isEarned)
            Positioned(
              top: 12,
              right: 12,
              child: Icon(
                Icons.lock_rounded,
                color: AppTheme.textMuted.withOpacity(0.3),
                size: 20,
              ),
            ),
        ],
      ),
    );
  }

  IconData _getIcon(String? iconName) {
    // Map backend icon string to Flutter IconData
    // This is a simple default mapping, can be expanded
    switch (iconName?.toLowerCase()) {
      case 'cup': return Icons.emoji_events_rounded;
      case 'star': return Icons.star_rounded;
      case 'fire': return Icons.local_fire_department_rounded;
      case 'book': return Icons.menu_book_rounded;
      case 'target': return Icons.track_changes_rounded;
      default: return Icons.military_tech_rounded;
    }
  }

  Color _parseColor(String colorObj) {
    try {
      // Assuming colorObj is hex string like "#FF0000"
      if (colorObj.startsWith('#')) {
        return Color(int.parse(colorObj.replaceAll('#', '0xFF')));
      }
      return AppTheme.accentPurple;
    } catch (e) {
      return AppTheme.accentPurple;
    }
  }
}

class _AchievementsSkeleton extends StatelessWidget {
  const _AchievementsSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(AppTheme.spacingMd),
          decoration: AppTheme.cardDecoration(borderRadius: AppTheme.radiusMd),
          child: Row(
            children: [
              Skeleton(width: 60, height: 60, borderRadius: BorderRadius.circular(30)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Skeleton(width: 120, height: 16),
                    SizedBox(height: 8),
                    Skeleton(width: 200, height: 12),
                    SizedBox(height: 4),
                    Skeleton(width: 150, height: 12),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
