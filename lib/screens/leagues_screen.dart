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

class _LeaguesScreenState extends State<LeaguesScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _progressController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..forward();
    
    _progressController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final provider = Provider.of<LeaderboardProvider>(context, listen: false);
    await provider.loadLeagueData();
    _progressController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      body: FadeTransition(
        opacity: CurvedAnimation(
          parent: _animationController,
          curve: Curves.easeOut,
        ),
        child: Consumer<LeaderboardProvider>(
          builder: (context, provider, child) {
            return RefreshIndicator(
              onRefresh: _loadData,
              color: AppTheme.accentPurple,
              child: CustomScrollView(
                slivers: [
                  _buildHeader(provider),
                  SliverToBoxAdapter(
                    child: _buildLeagueSelector(provider),
                  ),
                  SliverToBoxAdapter(
                    child: _buildProgressCard(provider),
                  ),
                  _buildLeaderboardList(provider),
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
    final leagueName = userLeague?.currentLeague.name ?? 'Bronz';
    final leagueColor = Color(userLeague?.currentLeague.colorValue ?? 0xFFCD7F32);
    
    return SliverAppBar(
      expandedHeight: 240,
      floating: false,
      pinned: true,
      backgroundColor: leagueColor,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                leagueColor,
                leagueColor.withOpacity(0.7),
              ],
            ),
          ),
          child: Stack(
            children: [
              // Dekoratif elementler
              Positioned(
                top: -60,
                right: -60,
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
                bottom: 20,
                left: -30,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.05),
                  ),
                ),
              ),
              // İçerik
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
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$leagueName Ligi ${_getLeagueEmoji(leagueName)}',
                                style: AppTheme.heading1.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'XP kazanarak üst liglere yüksel!',
                                style: AppTheme.bodyMedium.copyWith(
                                  color: Colors.white.withOpacity(0.9),
                                ),
                              ),
                            ],
                          ),
                          _buildLeagueBadge(leagueName, leagueColor),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _GlassStatCard(
                              icon: Icons.star_rounded,
                              value: '${provider.totalXp}',
                              label: 'Toplam XP',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _GlassStatCard(
                              icon: Icons.leaderboard_rounded,
                              value: provider.rankInLeague > 0 
                                  ? '#${provider.rankInLeague}'
                                  : '-',
                              label: 'Lig Sırası',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _GlassStatCard(
                              icon: Icons.people_rounded,
                              value: '${provider.totalUsersInLeague}',
                              label: 'Kullanıcı',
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

  Widget _buildLeagueBadge(String leagueName, Color leagueColor) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(0.2),
        border: Border.all(
          color: Colors.white.withOpacity(0.4),
          width: 2,
        ),
      ),
      child: Center(
        child: Text(
          _getLeagueEmoji(leagueName),
          style: const TextStyle(fontSize: 28),
        ),
      ),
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

  Widget _buildLeagueSelector(LeaderboardProvider provider) {
    final leagues = provider.leagues;
    final selectedId = provider.selectedLeagueId ?? provider.userLeague?.currentLeague.id;
    
    if (leagues.isEmpty) {
      return const SizedBox.shrink();
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingMd),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
        child: Row(
          children: leagues.map((league) {
            final isSelected = league.id == selectedId;
            final isUserLeague = league.id == provider.userLeague?.currentLeague.id;
            final leagueColor = Color(league.colorValue);
            
            return Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: () => provider.selectLeague(league.id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected 
                        ? leagueColor 
                        : leagueColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    border: Border.all(
                      color: isSelected 
                          ? leagueColor 
                          : leagueColor.withOpacity(0.3),
                      width: 2,
                    ),
                    boxShadow: isSelected ? [
                      BoxShadow(
                        color: leagueColor.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ] : null,
                  ),
                  child: Row(
                    children: [
                      Text(
                        _getLeagueEmoji(league.name),
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        league.name,
                        style: AppTheme.bodyMedium.copyWith(
                          color: isSelected ? Colors.white : leagueColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (isUserLeague && !isSelected) ...[
                        const SizedBox(width: 6),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: leagueColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildProgressCard(LeaderboardProvider provider) {
    final userLeague = provider.userLeague;
    if (userLeague == null) return const SizedBox.shrink();
    
    final nextLeague = userLeague.nextLeague;
    if (nextLeague == null) {
      // En üst ligde
      return Container(
        margin: const EdgeInsets.all(AppTheme.spacingMd),
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(userLeague.currentLeague.colorValue),
              Color(userLeague.currentLeague.colorValue).withOpacity(0.7),
            ],
          ),
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        ),
        child: Row(
          children: [
            const Text('👑', style: TextStyle(fontSize: 40)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'En Üst Ligdesin!',
                    style: AppTheme.heading3.copyWith(color: Colors.white),
                  ),
                  Text(
                    'Tebrikler! Elmas Ligi\'nin en iyi oyuncularından birisin.',
                    style: AppTheme.bodySmall.copyWith(
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    
    final currentColor = Color(userLeague.currentLeague.colorValue);
    final nextColor = Color(nextLeague.colorValue);
    
    return Container(
      margin: const EdgeInsets.all(AppTheme.spacingMd),
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      decoration: BoxDecoration(
        color: AppTheme.cardLight,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Bir Sonraki Lig',
                style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: nextColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
                child: Row(
                  children: [
                    Text(
                      _getLeagueEmoji(nextLeague.name),
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      nextLeague.name,
                      style: AppTheme.bodySmall.copyWith(
                        color: nextColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: currentColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _getLeagueEmoji(userLeague.currentLeague.name),
                  style: const TextStyle(fontSize: 24),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    children: [
                      AnimatedBuilder(
                        animation: _progressController,
                        builder: (context, child) {
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: userLeague.progressPercentage / 100 * 
                                  _progressController.value,
                              minHeight: 12,
                              backgroundColor: AppTheme.surfaceLight,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                currentColor,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${userLeague.xpInCurrentLeague} XP',
                            style: AppTheme.caption.copyWith(
                              color: currentColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${nextLeague.minXp} XP',
                            style: AppTheme.caption.copyWith(
                              color: nextColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: nextColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _getLeagueEmoji(nextLeague.name),
                  style: const TextStyle(fontSize: 24),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              '${userLeague.xpToNextLeague} XP daha kazan!',
              style: AppTheme.bodySmall.copyWith(
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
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
        child: _buildEmptyState(),
      );
    }
    
    final rankings = leaderboard.rankings;
    final hasPodium = rankings.length >= 3;
    
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          // İlk item her zaman podium (eğer 3+ kullanıcı varsa)
          if (index == 0 && hasPodium) {
            return _buildPodium(rankings, leaderboard.league);
          }
          
          // Podium varsa, index 1'den sonrası 4. sıradan başlar (rankings[3])
          // Podium yoksa, direkt rankings[index] kullan
          final rankingIndex = hasPodium ? index + 2 : index;
          
          if (rankingIndex >= rankings.length) {
            return const SizedBox.shrink();
          }
          
          final item = rankings[rankingIndex];
          return Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacingMd,
            ),
            child: _ModernRankCard(
              rank: item.rank,
              name: item.fullName,
              xp: item.totalXp,
              streak: item.currentStreak,
              isCurrentUser: item.isCurrentUser,
              leagueColor: Color(leaderboard.league.colorValue),
            ),
          );
        },
        // Podium varsa: 1 (podium) + (rankings.length - 3) (4. sıradan sonrakiler)
        // Podium yoksa: rankings.length
        childCount: hasPodium 
            ? 1 + (rankings.length - 3)
            : rankings.length,
      ),
    );
  }

  Widget _buildPodium(List<LeagueLeaderboardItemDto> rankings, LeagueDto league) {
    if (rankings.length < 3) return const SizedBox.shrink();
    
    final first = rankings[0];
    final second = rankings[1];
    final third = rankings[2];
    final leagueColor = Color(league.colorValue);
    
    return Container(
      margin: const EdgeInsets.all(AppTheme.spacingMd),
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            leagueColor.withOpacity(0.1),
            leagueColor.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
      ),
      child: Column(
        children: [
          Text(
            '🏆 ${league.name} Ligi - Top 3',
            style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary),
          ),
          const SizedBox(height: AppTheme.spacingMd),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: _PodiumItem(
                  rank: 2,
                  name: second.fullName,
                  xp: second.totalXp,
                  isCurrentUser: second.isCurrentUser,
                  height: 80,
                  color: const Color(0xFFC0C0C0),
                ),
              ),
              Flexible(
                child: _PodiumItem(
                  rank: 1,
                  name: first.fullName,
                  xp: first.totalXp,
                  isCurrentUser: first.isCurrentUser,
                  height: 100,
                  color: const Color(0xFFFFD700),
                ),
              ),
              Flexible(
                child: _PodiumItem(
                  rank: 3,
                  name: third.fullName,
                  xp: third.totalXp,
                  isCurrentUser: third.isCurrentUser,
                  height: 60,
                  color: const Color(0xFFCD7F32),
                ),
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
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppTheme.accentPurple.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.emoji_events_outlined,
                size: 50,
                color: AppTheme.accentPurple,
              ),
            ),
            const SizedBox(height: AppTheme.spacingLg),
            Text(
              'Henüz Sıralama Yok',
              style: AppTheme.heading2.copyWith(color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              'Bu ligde henüz kullanıcı bulunmuyor.\nÇalışmaya başla ve bu ligte sıralamada yerini al!',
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

// Glass Stat Card
class _GlassStatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _GlassStatCard({
    required this.icon,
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
          Icon(icon, color: Colors.white, size: 22),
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

// Podium Item
class _PodiumItem extends StatelessWidget {
  final int rank;
  final String name;
  final int xp;
  final bool isCurrentUser;
  final double height;
  final Color color;

  const _PodiumItem({
    required this.rank,
    required this.name,
    required this.xp,
    required this.isCurrentUser,
    required this.height,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Avatar
          Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Container(
                width: rank == 1 ? 56 : 46,
                height: rank == 1 ? 56 : 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withOpacity(0.2),
                  border: Border.all(color: color, width: 3),
                ),
                child: Center(
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                    style: AppTheme.heading3.copyWith(
                      color: color,
                      fontSize: rank == 1 ? 22 : 18,
                    ),
                  ),
                ),
              ),
              if (rank == 1)
                const Positioned(
                  top: -12,
                  child: Text('👑', style: TextStyle(fontSize: 20)),
                ),
            ],
          ),
          const SizedBox(height: 8),
          // Name
          Text(
            name.split(' ').first,
            style: AppTheme.bodySmall.copyWith(
              color: isCurrentUser ? AppTheme.accentPurple : AppTheme.textPrimary,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          // XP
          Text(
            '$xp XP',
            style: AppTheme.caption.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          // Podium
          Container(
            height: height,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color, color.withOpacity(0.7)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
            ),
            child: Center(
              child: Text(
                '$rank',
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

// Modern Rank Card
class _ModernRankCard extends StatelessWidget {
  final int rank;
  final String name;
  final int xp;
  final int streak;
  final bool isCurrentUser;
  final Color leagueColor;

  const _ModernRankCard({
    required this.rank,
    required this.name,
    required this.xp,
    required this.streak,
    required this.isCurrentUser,
    required this.leagueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      decoration: BoxDecoration(
        color: isCurrentUser 
            ? leagueColor.withOpacity(0.1) 
            : AppTheme.cardLight,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(
          color: isCurrentUser 
              ? leagueColor.withOpacity(0.3) 
              : Colors.transparent,
          width: 2,
        ),
        boxShadow: AppTheme.softShadow,
      ),
      child: Row(
        children: [
          // Rank number
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isCurrentUser 
                  ? leagueColor 
                  : AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: Center(
              child: Text(
                '$rank',
                style: AppTheme.bodyLarge.copyWith(
                  color: isCurrentUser ? Colors.white : AppTheme.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          // User info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        style: AppTheme.bodyLarge.copyWith(
                          color: isCurrentUser 
                              ? leagueColor 
                              : AppTheme.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isCurrentUser)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: leagueColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Sen',
                          style: AppTheme.caption.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                if (streak > 0) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.local_fire_department_rounded,
                        size: 14,
                        color: AppTheme.accentOrange,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$streak gün streak',
                        style: AppTheme.caption.copyWith(
                          color: AppTheme.accentOrange,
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
                      ? leagueColor 
                      : AppTheme.textPrimary,
                ),
              ),
              Text(
                'XP',
                style: AppTheme.caption.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
