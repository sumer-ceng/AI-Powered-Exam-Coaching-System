import 'package:flutter/material.dart';

class SchoolLeagueScreen extends StatefulWidget {
  const SchoolLeagueScreen({super.key});

  @override
  State<SchoolLeagueScreen> createState() => _SchoolLeagueScreenState();
}

class _SchoolLeagueScreenState extends State<SchoolLeagueScreen> {
  int selectedTab = 0;
  bool showOnlineUsers = true;

  // Mock data - API'den gelecek
  final List<SchoolRankingUser> allTimeRanking = [
    SchoolRankingUser(rank: 1, name: 'Ahmet Yılmaz', xp: 8420, weeklyIncrease: 520, isOnline: true, avatar: '🏆', className: '12-A'),
    SchoolRankingUser(rank: 2, name: 'Zeynep Kaya', xp: 8150, weeklyIncrease: 480, isOnline: true, avatar: '⭐', className: '12-B'),
    SchoolRankingUser(rank: 3, name: 'Mehmet Aslan', xp: 7890, weeklyIncrease: 620, isOnline: false, avatar: '🚀', className: '11-A'),
    SchoolRankingUser(rank: 4, name: 'Ayşe Demir', xp: 7650, weeklyIncrease: 390, isOnline: true, avatar: '💎', className: '12-C'),
    SchoolRankingUser(rank: 5, name: 'Can Özkan', xp: 7420, weeklyIncrease: 510, isOnline: false, avatar: '🎯', className: '11-B'),
    SchoolRankingUser(rank: 6, name: 'Selin Tura', xp: 7190, weeklyIncrease: 340, isOnline: true, avatar: '🌟', className: '10-A'),
    SchoolRankingUser(rank: 7, name: 'Burak Güneş', xp: 6980, weeklyIncrease: 450, isOnline: true, avatar: '⚡', className: '12-A'),
    SchoolRankingUser(rank: 8, name: 'Elif Şahin', xp: 6750, weeklyIncrease: 280, isOnline: false, avatar: '🌸', className: '11-C'),
    SchoolRankingUser(rank: 9, name: 'Enes Kılıç', xp: 6520, weeklyIncrease: 470, isOnline: true, avatar: '🔥', className: '10-B'),
    SchoolRankingUser(rank: 10, name: 'Arda Çelik', xp: 6290, weeklyIncrease: 320, isOnline: false, avatar: '💫', className: '9-A'),
    // Kullanıcının konumu
    SchoolRankingUser(rank: 15, name: 'Sen', xp: 5720, weeklyIncrease: 280, isOnline: true, avatar: '👤', className: '11-A', isCurrentUser: true),
  ];

  final List<SchoolRankingUser> weeklyRanking = [
    SchoolRankingUser(rank: 1, name: 'Mehmet Aslan', xp: 1890, weeklyIncrease: 620, isOnline: false, avatar: '🚀', className: '11-A'),
    SchoolRankingUser(rank: 2, name: 'Ahmet Yılmaz', xp: 1650, weeklyIncrease: 520, isOnline: true, avatar: '🏆', className: '12-A'),
    SchoolRankingUser(rank: 3, name: 'Can Özkan', xp: 1420, weeklyIncrease: 510, isOnline: false, avatar: '🎯', className: '11-B'),
    SchoolRankingUser(rank: 4, name: 'Zeynep Kaya', xp: 1280, weeklyIncrease: 480, isOnline: true, avatar: '⭐', className: '12-B'),
    SchoolRankingUser(rank: 5, name: 'Enes Kılıç', xp: 1150, weeklyIncrease: 470, isOnline: true, avatar: '🔥', className: '10-B'),
    // Kullanıcının konumu
    SchoolRankingUser(rank: 12, name: 'Sen', xp: 820, weeklyIncrease: 280, isOnline: true, avatar: '👤', className: '11-A', isCurrentUser: true),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildStatsCards(),
            _buildTabBar(),
            _buildFilterControls(),
            Expanded(child: _buildRankingList()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1CB0F6), Color(0xFF2196F3)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back, color: Colors.white),
              ),
              const Expanded(
                child: Text(
                  'Okul Ligi Sıralaması',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              IconButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Arama özelliği geliştiriliyor...')),
                  );
                },
                icon: const Icon(Icons.search, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.school, color: Colors.white, size: 16),
                SizedBox(width: 8),
                Text(
                  'Fen Lisesi',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.people, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                '${_getOnlineUserCount()} öğrenci çevrimiçi',
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.update, color: Colors.white, size: 16),
                    SizedBox(width: 4),
                    Text(
                      'Canlı',
                      style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCards() {
    SchoolRankingUser currentUser = _getCurrentUser();
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: _StatsCard(
              title: 'Okuldaki Sıran',
              value: '#${currentUser.rank}',
              subtitle: '${_getTotalUsers()} öğrenci arasında',
              color: const Color(0xFF1CB0F6),
              icon: Icons.school,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StatsCard(
              title: 'Sınıfın',
              value: currentUser.className,
              subtitle: 'Aktif sınıf',
              color: const Color(0xFFCE82FF),
              icon: Icons.class_,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StatsCard(
              title: 'Bu Hafta',
              value: '+${currentUser.weeklyIncrease}',
              subtitle: 'XP kazandın',
              color: const Color(0xFF58CC02),
              icon: Icons.trending_up,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => selectedTab = 0),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: selectedTab == 0 ? const Color(0xFF1CB0F6) : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Tüm Zamanlar',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: selectedTab == 0 ? Colors.white : Colors.grey[700],
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => selectedTab = 1),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: selectedTab == 1 ? const Color(0xFF1CB0F6) : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Bu Hafta',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: selectedTab == 1 ? Colors.white : Colors.grey[700],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterControls() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => setState(() => showOnlineUsers = !showOnlineUsers),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: showOnlineUsers ? const Color(0xFF1CB0F6).withOpacity(0.1) : Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: showOnlineUsers ? const Color(0xFF1CB0F6) : Colors.grey.withOpacity(0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.circle,
                    size: 8,
                    color: showOnlineUsers ? const Color(0xFF1CB0F6) : Colors.grey,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Çevrimiçi Göster',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: showOnlineUsers ? const Color(0xFF1CB0F6) : Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          Text(
            'Son güncelleme: 30 sn önce',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRankingList() {
    List<SchoolRankingUser> currentRanking = selectedTab == 0 ? allTimeRanking : weeklyRanking;
    if (showOnlineUsers) {
      currentRanking = currentRanking.where((user) => user.isOnline || user.isCurrentUser).toList();
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: currentRanking.length,
      itemBuilder: (context, index) {
        SchoolRankingUser user = currentRanking[index];
        bool isTopThree = user.rank <= 3 && !user.isCurrentUser;
        
        return _RankingCard(
          user: user,
          isTopThree: isTopThree,
          onTap: () {
            if (!user.isCurrentUser) {
              _showUserProfile(user);
            }
          },
        );
      },
    );
  }

  void _showUserProfile(SchoolRankingUser user) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1CB0F6), Color(0xFF2196F3)],
                ),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  user.avatar,
                  style: const TextStyle(fontSize: 32),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              user.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0A2342),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF1CB0F6).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${user.className} Sınıfı',
                style: const TextStyle(
                  fontSize: 16,
                  color: Color(0xFF1CB0F6),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _ProfileStat(
                    title: 'Okul Sırası',
                    value: '#${user.rank}',
                    color: const Color(0xFF1CB0F6),
                  ),
                ),
                Expanded(
                  child: _ProfileStat(
                    title: 'Okul XP',
                    value: '${user.xp}',
                    color: const Color(0xFF58CC02),
                  ),
                ),
                Expanded(
                  child: _ProfileStat(
                    title: 'Bu Hafta',
                    value: '+${user.weeklyIncrease}',
                    color: const Color(0xFFCE82FF),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${user.name} ile okul yarışması başlatılıyor...')),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1CB0F6),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Okul Yarışması Başlat',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  SchoolRankingUser _getCurrentUser() {
    return allTimeRanking.firstWhere((user) => user.isCurrentUser);
  }

  int _getTotalUsers() {
    return selectedTab == 0 ? 500 : 320;
  }

  int _getOnlineUserCount() {
    return selectedTab == 0 
        ? allTimeRanking.where((user) => user.isOnline).length * 12
        : weeklyRanking.where((user) => user.isOnline).length * 8;
  }
}

// Okul kullanıcı veri modeli
class SchoolRankingUser {
  final int rank;
  final String name;
  final int xp;
  final int weeklyIncrease;
  final bool isOnline;
  final String avatar;
  final String className;
  final bool isCurrentUser;

  SchoolRankingUser({
    required this.rank,
    required this.name,
    required this.xp,
    required this.weeklyIncrease,
    required this.isOnline,
    required this.avatar,
    required this.className,
    this.isCurrentUser = false,
  });
}

// İstatistik kartı
class _StatsCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color color;
  final IconData icon;

  const _StatsCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const Spacer(),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0A2342),
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}

// Sıralama kartı
class _RankingCard extends StatelessWidget {
  final SchoolRankingUser user;
  final bool isTopThree;
  final VoidCallback? onTap;

  const _RankingCard({
    required this.user,
    required this.isTopThree,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color rankColor = _getRankColor();
    Color bgColor = user.isCurrentUser 
        ? const Color(0xFF1CB0F6).withOpacity(0.1)
        : (isTopThree ? rankColor.withOpacity(0.05) : Colors.white);
        
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: user.isCurrentUser 
                ? const Color(0xFF1CB0F6)
                : (isTopThree ? rankColor.withOpacity(0.3) : Colors.grey.withOpacity(0.2)),
            width: user.isCurrentUser ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Sıralama
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isTopThree ? rankColor : (user.isCurrentUser ? const Color(0xFF1CB0F6) : Colors.grey.withOpacity(0.1)),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  isTopThree ? user.avatar : '${user.rank}',
                  style: TextStyle(
                    color: isTopThree || user.isCurrentUser ? Colors.white : Colors.grey[700],
                    fontWeight: FontWeight.bold,
                    fontSize: isTopThree ? 20 : 14,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            
            // Kullanıcı bilgileri
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          user.name,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: user.isCurrentUser ? const Color(0xFF1CB0F6) : Colors.black,
                          ),
                        ),
                      ),
                      if (user.isOnline)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF58CC02).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.circle, size: 6, color: Color(0xFF58CC02)),
                              SizedBox(width: 4),
                              Text(
                                'Çevrimiçi',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF58CC02),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFCE82FF).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      user.className,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFFCE82FF),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // XP ve artış
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${user.xp} XP',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0A2342),
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF58CC02).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '+${user.weeklyIncrease}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF58CC02),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getRankColor() {
    switch (user.rank) {
      case 1: return const Color(0xFFFFD700);
      case 2: return const Color(0xFFC0C0C0);
      case 3: return const Color(0xFFCD7F32);
      default: return Colors.grey;
    }
  }
}

// Profil istatistiği
class _ProfileStat extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _ProfileStat({
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}
