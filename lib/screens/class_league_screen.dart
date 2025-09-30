import 'package:flutter/material.dart';

class ClassLeagueScreen extends StatefulWidget {
  const ClassLeagueScreen({super.key});

  @override
  State<ClassLeagueScreen> createState() => _ClassLeagueScreenState();
}

class _ClassLeagueScreenState extends State<ClassLeagueScreen> {
  int selectedTab = 0;
  bool showOnlineUsers = true;

  // Mock data - API'den gelecek
  final List<ClassRankingUser> allTimeRanking = [
    ClassRankingUser(rank: 1, name: 'Zeynep Kaya', xp: 4850, weeklyIncrease: 320, isOnline: true, avatar: '👑', studentNumber: '1542'),
    ClassRankingUser(rank: 2, name: 'Ahmet Özkan', xp: 4620, weeklyIncrease: 280, isOnline: false, avatar: '⭐', studentNumber: '1523'),
    ClassRankingUser(rank: 3, name: 'Sen', xp: 4420, weeklyIncrease: 250, isOnline: true, avatar: '👤', studentNumber: '1534', isCurrentUser: true),
    ClassRankingUser(rank: 4, name: 'Elif Demir', xp: 4280, weeklyIncrease: 190, isOnline: true, avatar: '🌟', studentNumber: '1567'),
    ClassRankingUser(rank: 5, name: 'Can Yılmaz', xp: 4150, weeklyIncrease: 220, isOnline: false, avatar: '🚀', studentNumber: '1589'),
    ClassRankingUser(rank: 6, name: 'Selin Aslan', xp: 3980, weeklyIncrease: 160, isOnline: true, avatar: '💎', studentNumber: '1512'),
    ClassRankingUser(rank: 7, name: 'Burak Kaya', xp: 3820, weeklyIncrease: 180, isOnline: true, avatar: '⚡', studentNumber: '1578'),
    ClassRankingUser(rank: 8, name: 'Ayşe Güneş', xp: 3650, weeklyIncrease: 140, isOnline: false, avatar: '🌸', studentNumber: '1591'),
    ClassRankingUser(rank: 9, name: 'Enes Çelik', xp: 3480, weeklyIncrease: 200, isOnline: true, avatar: '🔥', studentNumber: '1556'),
    ClassRankingUser(rank: 10, name: 'Merve Şahin', xp: 3320, weeklyIncrease: 120, isOnline: false, avatar: '💫', studentNumber: '1545'),
  ];

  final List<ClassRankingUser> weeklyRanking = [
    ClassRankingUser(rank: 1, name: 'Zeynep Kaya', xp: 980, weeklyIncrease: 320, isOnline: true, avatar: '👑', studentNumber: '1542'),
    ClassRankingUser(rank: 2, name: 'Ahmet Özkan', xp: 850, weeklyIncrease: 280, isOnline: false, avatar: '⭐', studentNumber: '1523'),
    ClassRankingUser(rank: 3, name: 'Sen', xp: 750, weeklyIncrease: 250, isOnline: true, avatar: '👤', studentNumber: '1534', isCurrentUser: true),
    ClassRankingUser(rank: 4, name: 'Can Yılmaz', xp: 680, weeklyIncrease: 220, isOnline: false, avatar: '🚀', studentNumber: '1589'),
    ClassRankingUser(rank: 5, name: 'Enes Çelik', xp: 620, weeklyIncrease: 200, isOnline: true, avatar: '🔥', studentNumber: '1556'),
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
          colors: [Color(0xFFCE82FF), Color(0xFF9C27B0)],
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
                  'Sınıf Ligi Sıralaması',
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
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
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
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.class_, color: Colors.white, size: 16),
                    SizedBox(width: 8),
                    Text(
                      '11-A Sınıfı',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.people, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                '${_getOnlineUserCount()} sınıf arkadaşın çevrimiçi',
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
    ClassRankingUser currentUser = _getCurrentUser();
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: _StatsCard(
              title: 'Sınıftaki Sıran',
              value: '#${currentUser.rank}',
              subtitle: '${_getTotalUsers()} öğrenci arasında',
              color: const Color(0xFFCE82FF),
              icon: Icons.emoji_events,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StatsCard(
              title: 'Öğrenci No',
              value: currentUser.studentNumber,
              subtitle: 'Sınıf numarası',
              color: const Color(0xFF1CB0F6),
              icon: Icons.badge,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StatsCard(
              title: 'Sınıf XP',
              value: '${currentUser.xp}',
              subtitle: 'Toplam puan',
              color: const Color(0xFF58CC02),
              icon: Icons.star,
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
                  color: selectedTab == 0 ? const Color(0xFFCE82FF) : Colors.transparent,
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
                  color: selectedTab == 1 ? const Color(0xFFCE82FF) : Colors.transparent,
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
                color: showOnlineUsers ? const Color(0xFFCE82FF).withOpacity(0.1) : Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: showOnlineUsers ? const Color(0xFFCE82FF) : Colors.grey.withOpacity(0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.circle,
                    size: 8,
                    color: showOnlineUsers ? const Color(0xFFCE82FF) : Colors.grey,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Çevrimiçi Göster',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: showOnlineUsers ? const Color(0xFFCE82FF) : Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          Text(
            'Son güncelleme: 15 sn önce',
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
    List<ClassRankingUser> currentRanking = selectedTab == 0 ? allTimeRanking : weeklyRanking;
    if (showOnlineUsers) {
      currentRanking = currentRanking.where((user) => user.isOnline || user.isCurrentUser).toList();
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: currentRanking.length,
      itemBuilder: (context, index) {
        ClassRankingUser user = currentRanking[index];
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

  void _showUserProfile(ClassRankingUser user) {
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
                  colors: [Color(0xFFCE82FF), Color(0xFF9C27B0)],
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
                color: const Color(0xFFCE82FF).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Öğrenci No: ${user.studentNumber}',
                style: const TextStyle(
                  fontSize: 16,
                  color: Color(0xFFCE82FF),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _ProfileStat(
                    title: 'Sınıf Sırası',
                    value: '#${user.rank}',
                    color: const Color(0xFFCE82FF),
                  ),
                ),
                Expanded(
                  child: _ProfileStat(
                    title: 'Sınıf XP',
                    value: '${user.xp}',
                    color: const Color(0xFF58CC02),
                  ),
                ),
                Expanded(
                  child: _ProfileStat(
                    title: 'Bu Hafta',
                    value: '+${user.weeklyIncrease}',
                    color: const Color(0xFF1CB0F6),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${user.name} ile sınıf yarışması başlatılıyor...')),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFCE82FF),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Sınıf Yarışması Başlat',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  ClassRankingUser _getCurrentUser() {
    return allTimeRanking.firstWhere((user) => user.isCurrentUser);
  }

  int _getTotalUsers() {
    return selectedTab == 0 ? 30 : 25;
  }

  int _getOnlineUserCount() {
    return selectedTab == 0 
        ? allTimeRanking.where((user) => user.isOnline).length
        : weeklyRanking.where((user) => user.isOnline).length;
  }
}

// Sınıf kullanıcı veri modeli
class ClassRankingUser {
  final int rank;
  final String name;
  final int xp;
  final int weeklyIncrease;
  final bool isOnline;
  final String avatar;
  final String studentNumber;
  final bool isCurrentUser;

  ClassRankingUser({
    required this.rank,
    required this.name,
    required this.xp,
    required this.weeklyIncrease,
    required this.isOnline,
    required this.avatar,
    required this.studentNumber,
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
  final ClassRankingUser user;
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
        ? const Color(0xFFCE82FF).withOpacity(0.1)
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
                ? const Color(0xFFCE82FF)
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
                color: isTopThree ? rankColor : (user.isCurrentUser ? const Color(0xFFCE82FF) : Colors.grey.withOpacity(0.1)),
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
                            color: user.isCurrentUser ? const Color(0xFFCE82FF) : Colors.black,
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
                      color: const Color(0xFF1CB0F6).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'No: ${user.studentNumber}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF1CB0F6),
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
