import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/leaderboard_provider.dart';
import '../models/league_models.dart';
import '../theme/app_theme.dart';

class LeaguesScreen extends StatefulWidget {
  const LeaguesScreen({super.key});

  @override
  State<LeaguesScreen> createState() => _LeaguesScreenState();
}

class _LeaguesScreenState extends State<LeaguesScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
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

  Future<void> _loadData() async {
    final provider = Provider.of<LeaderboardProvider>(context, listen: false);
    await provider.loadLeagueData();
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
        child: Consumer<LeaderboardProvider>(
          builder: (context, provider, child) {
            return RefreshIndicator(
              onRefresh: _loadData,
              color: AppTheme.accentPurple,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  _buildHeader(provider),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppTheme.spacingMd,
                        AppTheme.spacingMd,
                        AppTheme.spacingMd,
                        0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildUserSummaryCard(provider),
                          const SizedBox(height: AppTheme.spacingLg),
                          Text(
                            'Sıralama Tablosu',
                            style: AppTheme.heading2.copyWith(color: AppTheme.textPrimary),
                          ),
                          const SizedBox(height: AppTheme.spacingSm),
                        ],
                      ),
                    ),
                  ),
                  _buildLeaderboardList(provider),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppTheme.spacingXl),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(LeaderboardProvider provider) {
    final userLeague = provider.userLeague;
    final leagueName = userLeague?.currentLeague.name ?? 'Lig';

    return SliverAppBar(
      expandedHeight: 180,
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
              // Decorative background shapes
              Positioned(
                top: -40,
                right: -40,
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.1),
                  ),
                ),
              ),
              Positioned(
                bottom: -20,
                left: -20,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.05),
                  ),
                ),
              ),
              // Main title & subtitle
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
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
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
                                  'Öğrenci Ligleri',
                                  style: AppTheme.heading1.copyWith(
                                    color: Colors.white,
                                    fontSize: 26,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$leagueName kategorisi sıralaması',
                                  style: AppTheme.bodyMedium.copyWith(
                                    color: AppTheme.textOnDarkMuted,
                                  ),
                                ),
                              ],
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
  }

  Widget _buildUserSummaryCard(LeaderboardProvider provider) {
    final rank = provider.rankInLeague;
    final totalXp = provider.totalXp;
    final totalUsers = provider.totalUsersInLeague;

    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      decoration: BoxDecoration(
        color: AppTheme.cardLight,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.softShadow,
        border: Border.all(
          color: AppTheme.accentPurple.withOpacity(0.12),
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatColumn(
            icon: Icons.star_rounded,
            iconColor: AppTheme.accentYellow,
            value: '$totalXp',
            label: 'Toplam XP',
          ),
          Container(
            height: 40,
            width: 1,
            color: Colors.grey.withOpacity(0.2),
          ),
          _buildStatColumn(
            icon: Icons.leaderboard_rounded,
            iconColor: AppTheme.accentPurple,
            value: rank > 0 ? '#$rank' : '-',
            label: 'Sıralaman',
          ),
          Container(
            height: 40,
            width: 1,
            color: Colors.grey.withOpacity(0.2),
          ),
          _buildStatColumn(
            icon: Icons.people_alt_rounded,
            iconColor: AppTheme.accentBlue,
            value: '$totalUsers',
            label: 'Yarışmacı',
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(width: 6),
            Text(
              value,
              style: AppTheme.heading3.copyWith(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTheme.caption.copyWith(
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildLeaderboardList(LeaderboardProvider provider) {
    if (provider.isLoading) {
      return const SliverFillRemaining(
        child: Center(
          child: CircularProgressIndicator(
            color: AppTheme.accentPurple,
          ),
        ),
      );
    }

    final leaderboard = provider.leagueLeaderboard;
    if (leaderboard == null || leaderboard.rankings.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: _buildEmptyState(),
      );
    }

    final rankings = leaderboard.rankings;
    final hasPodium = rankings.length >= 3;

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          if (index == 0 && hasPodium) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
              child: _buildPodiumSection(rankings),
            );
          }

          final rankingIndex = hasPodium ? index + 2 : index;
          if (rankingIndex >= rankings.length) {
            return const SizedBox.shrink();
          }

          final item = rankings[rankingIndex];
          return Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacingMd,
              vertical: 4,
            ),
            child: _RankCard(
              rank: item.rank,
              name: item.fullName,
              xp: item.totalXp,
              streak: item.currentStreak,
              isCurrentUser: item.isCurrentUser,
            ),
          );
        },
        childCount: hasPodium ? 1 + (rankings.length - 3) : rankings.length,
      ),
    );
  }

  Widget _buildPodiumSection(List<LeagueLeaderboardItemDto> rankings) {
    final first = rankings[0];
    final second = rankings[1];
    final third = rankings[2];

    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingLg, top: AppTheme.spacingSm),
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      decoration: BoxDecoration(
        color: AppTheme.cardLight,
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        boxShadow: AppTheme.softShadow,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.workspace_premium_rounded, color: AppTheme.accentYellow, size: 20),
              const SizedBox(width: 6),
              Text(
                'Lider Kürsüsü',
                style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingLg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _PodiumPillar(
                rank: 2,
                item: second,
                height: 90,
                color: const Color(0xFF94A3B8),
                badgeEmoji: '🥈',
              ),
              _PodiumPillar(
                rank: 1,
                item: first,
                height: 120,
                color: const Color(0xFFF59E0B),
                badgeEmoji: '🥇',
              ),
              _PodiumPillar(
                rank: 3,
                item: third,
                height: 70,
                color: const Color(0xFFD97706),
                badgeEmoji: '🥉',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingXl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.emoji_events_outlined,
              size: 64,
              color: AppTheme.accentPurple.withOpacity(0.5),
            ),
            const SizedBox(height: AppTheme.spacingMd),
            Text(
              'Henüz Sıralama Oluşmadı',
              style: AppTheme.heading2.copyWith(color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              'Bu grupta henüz aktif kullanıcı bulunmuyor.\nSoru çözüp XP kazanarak ilk sırada yer alabilirsin!',
              style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTheme.spacingLg),
            ElevatedButton.icon(
              onPressed: _loadData,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Yenile'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PodiumPillar extends StatelessWidget {
  final int rank;
  final LeagueLeaderboardItemDto item;
  final double height;
  final Color color;
  final String badgeEmoji;

  const _PodiumPillar({
    required this.rank,
    required this.item,
    required this.height,
    required this.color,
    required this.badgeEmoji,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 95,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(badgeEmoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 2),
          Container(
            width: rank == 1 ? 48 : 42,
            height: rank == 1 ? 48 : 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.15),
              border: Border.all(color: color, width: 2.5),
            ),
            child: Center(
              child: Text(
                item.fullName.isNotEmpty ? item.fullName[0].toUpperCase() : '?',
                style: AppTheme.heading3.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: rank == 1 ? 20 : 16,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            item.fullName.split(' ').first,
            style: AppTheme.bodySmall.copyWith(
              color: item.isCurrentUser ? AppTheme.accentPurple : AppTheme.textPrimary,
              fontWeight: item.isCurrentUser ? FontWeight.bold : FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            '${item.totalXp} XP',
            style: AppTheme.caption.copyWith(
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: height,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color, color.withOpacity(0.75)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppTheme.radiusMd),
              ),
            ),
            child: Center(
              child: Text(
                '#$rank',
                style: AppTheme.heading2.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RankCard extends StatelessWidget {
  final int rank;
  final String name;
  final int xp;
  final int streak;
  final bool isCurrentUser;

  const _RankCard({
    required this.rank,
    required this.name,
    required this.xp,
    required this.streak,
    required this.isCurrentUser,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingMd,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: isCurrentUser
            ? AppTheme.accentPurple.withOpacity(0.08)
            : AppTheme.cardLight,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(
          color: isCurrentUser
              ? AppTheme.accentPurple.withOpacity(0.4)
              : Colors.grey.withOpacity(0.1),
          width: isCurrentUser ? 1.5 : 1.0,
        ),
        boxShadow: AppTheme.softShadow,
      ),
      child: Row(
        children: [
          // Rank Badge
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isCurrentUser
                  ? AppTheme.accentPurple
                  : AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: Center(
              child: Text(
                '$rank',
                style: AppTheme.bodyLarge.copyWith(
                  color: isCurrentUser ? Colors.white : AppTheme.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          // User Name & Streak
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        style: AppTheme.bodyLarge.copyWith(
                          color: isCurrentUser
                              ? AppTheme.accentPurple
                              : AppTheme.textPrimary,
                          fontWeight: isCurrentUser ? FontWeight.bold : FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isCurrentUser) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.accentPurple,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Sen',
                          style: AppTheme.caption.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (streak > 0) ...[
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(
                        Icons.local_fire_department_rounded,
                        size: 14,
                        color: AppTheme.accentOrange,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$streak gün seri',
                        style: AppTheme.caption.copyWith(
                          color: AppTheme.accentOrange,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          // XP
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$xp',
                style: AppTheme.heading3.copyWith(
                  color: isCurrentUser
                      ? AppTheme.accentPurple
                      : AppTheme.textPrimary,
                  fontSize: 18,
                ),
              ),
              Text(
                'XP',
                style: AppTheme.caption.copyWith(
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
