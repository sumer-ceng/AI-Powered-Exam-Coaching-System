import 'package:flutter/material.dart';
import 'general_ranking_screen.dart';
import 'school_league_screen.dart';
import 'class_league_screen.dart';

class LeaguesScreen extends StatelessWidget {
  const LeaguesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF9600), Color(0xFFFF5722)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ligler ve Rekabet',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Bu hafta 1.250. sıradasın',
                  style: TextStyle(fontSize: 16, color: Colors.white70),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _RankCard(icon: Icons.emoji_events, label: 'Sıralama', value: '1.250'),
                    const SizedBox(width: 16),
                    _RankCard(icon: Icons.trending_up, label: 'Yükseliş', value: '+45'),
                    const SizedBox(width: 16),
                    _RankCard(icon: Icons.local_fire_department, label: 'Seri', value: '7'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          
          // Lig kartları
          const Text(
            'Ligler',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _LeagueCard(
            title: 'Genel Sıralama',
            subtitle: 'Tüm öğrenciler arasında',
            rank: '1.250',
            total: '50.000',
            color: const Color(0xFF58CC02),
            icon: Icons.emoji_events,
            isActive: true,
            targetPage: const GeneralRankingScreen(),
          ),
          const SizedBox(height: 12),
          _LeagueCard(
            title: 'Okul Ligi',
            subtitle: 'Okulunuzun sıralaması',
            rank: '15',
            total: '500',
            color: const Color(0xFF1CB0F6),
            icon: Icons.school,
            isActive: false,
            targetPage: const SchoolLeagueScreen(),
          ),
          const SizedBox(height: 12),
          _LeagueCard(
            title: 'Sınıf Ligi',
            subtitle: 'Sınıfınızın sıralaması',
            rank: '3',
            total: '30',
            color: const Color(0xFFCE82FF),
            icon: Icons.groups,
            isActive: false,
            targetPage: const ClassLeagueScreen(),
          ),
          const SizedBox(height: 20),
          
          // Haftalık liderler
          const Text(
            'Bu Haftanın Liderleri',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _LeaderboardItem(
            rank: 1,
            name: 'Ahmet Y.',
            xp: 2450,
            color: const Color(0xFFFFD700),
          ),
          _LeaderboardItem(
            rank: 2,
            name: 'Zeynep K.',
            xp: 2380,
            color: const Color(0xFFC0C0C0),
          ),
          _LeaderboardItem(
            rank: 3,
            name: 'Mehmet A.',
            xp: 2320,
            color: const Color(0xFFCD7F32),
          ),
          const SizedBox(height: 24),
          
          // Hızlı eylemler
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.add),
                  label: const Text('Okul Ligi'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1CB0F6),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const GeneralRankingScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.analytics),
                  label: const Text('Detaylı Sıralama'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF58CC02),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Duolingo tarzı sıralama kartı
class _RankCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _RankCard({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

// Duolingo tarzı lig kartı
class _LeagueCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String rank;
  final String total;
  final Color color;
  final IconData icon;
  final bool isActive;
  final Widget? targetPage;

  const _LeagueCard({
    required this.title,
    required this.subtitle,
    required this.rank,
    required this.total,
    required this.color,
    required this.icon,
    required this.isActive,
    this.targetPage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isActive ? color.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive ? color : Colors.grey.withOpacity(0.3),
          width: 2,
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
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isActive ? color : color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: isActive ? Colors.white : color,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isActive ? color : Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      '$rank / $total',
                      style: TextStyle(
                        color: isActive ? color : Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (isActive)
                      Icon(
                        Icons.check_circle,
                        color: color,
                        size: 16,
                      ),
                  ],
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              if (targetPage != null) {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => targetPage!,
                  ),
                );
              }
            },
            child: Text(
              'Görüntüle',
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

// Duolingo tarzı liderlik tablosu öğesi
class _LeaderboardItem extends StatelessWidget {
  final int rank;
  final String name;
  final int xp;
  final Color color;

  const _LeaderboardItem({
    required this.rank,
    required this.name,
    required this.xp,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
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
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$rank',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          Text(
            '$xp XP',
            style: const TextStyle(
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}


