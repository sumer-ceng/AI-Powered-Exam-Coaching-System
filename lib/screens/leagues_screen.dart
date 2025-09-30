import 'package:flutter/material.dart';
import 'general_ranking_screen.dart';
import 'school_league_screen.dart';
import 'class_league_screen.dart';

class LeaguesScreen extends StatelessWidget {
  const LeaguesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          // Header with gradient (similar to exams screen)
          _buildHeader(),
          
          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Liga Kartları
                  _LeagueCard(
                    title: 'Genel Sıralama',
                    description: 'Türkiye geneli rekabet',
                    participants: '125.000',
                    color: const Color(0xFF58CC02),
                    icon: Icons.public,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const GeneralRankingScreen()),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  _LeagueCard(
                    title: 'Okul Ligi',
                    description: 'Okulunuzdaki öğrencilerle rekabet',
                    participants: '450',
                    color: const Color(0xFF1CB0F6),
                    icon: Icons.school,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const SchoolLeagueScreen()),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  _LeagueCard(
                    title: 'Sınıf Ligi',
                    description: 'Sınıf arkadaşlarınızla rekabet',
                    participants: '32',
                    color: const Color(0xFFCE82FF),
                    icon: Icons.groups,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ClassLeagueScreen()),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  
                  // Bu Haftanın Liderleri
                  const Text(
                    'Bu Haftanın Liderleri',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  _TopPlayersCard(),
                  const SizedBox(height: 24),
                  
                  // Ödüller
                  const Text(
                    'Ödüller ve Başarımlar',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _AchievementCard(
                        title: 'Haftalık Şampiyon',
                        description: 'En yüksek puan',
                        icon: Icons.emoji_events,
                        color: const Color(0xFFFFD700),
                        isUnlocked: false,
                      )),
                      const SizedBox(width: 12),
                      Expanded(child: _AchievementCard(
                        title: 'Güçlü Rakip',
                        description: '5 gün streak',
                        icon: Icons.local_fire_department,
                        color: const Color(0xFFFF9600),
                        isUnlocked: true,
                      )),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _AchievementCard(
                        title: 'Hızlı Yükseliş',
                        description: '100 sıra atlama',
                        icon: Icons.trending_up,
                        color: const Color(0xFF58CC02),
                        isUnlocked: false,
                      )),
                      const SizedBox(width: 12),
                      Expanded(child: _AchievementCard(
                        title: 'Takım Oyuncusu',
                        description: 'Okul liginde 1.',
                        icon: Icons.groups,
                        color: const Color(0xFF1CB0F6),
                        isUnlocked: true,
                      )),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 48, 16, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFF9600), Color(0xFFFF5722)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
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
              Expanded(child: _StatCard(
                icon: Icons.emoji_events, 
                label: 'Sıralama', 
                value: '1.250'
              )),
              const SizedBox(width: 12),
              Expanded(child: _StatCard(
                icon: Icons.trending_up, 
                label: 'Yükseliş', 
                value: '+45'
              )),
              const SizedBox(width: 12),
              Expanded(child: _StatCard(
                icon: Icons.local_fire_department, 
                label: 'Seri', 
                value: '7'
              )),
            ],
          ),
        ],
      ),
    );
  }
}

// Stat Card from exams screen
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatCard({required this.icon, required this.label, required this.value});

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

// Liga kartları
class _LeagueCard extends StatelessWidget {
  final String title;
  final String description;
  final String participants;
  final Color color;
  final IconData icon;
  final VoidCallback? onTap;

  const _LeagueCard({
    required this.title,
    required this.description,
    required this.participants,
    required this.color,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$participants katılımcı',
                    style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
          ],
        ),
      ),
    );
  }
}

// Bu haftanın liderleri kartı
class _TopPlayersCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _PlayerRankItem(rank: 1, name: 'Ahmet Y.', score: '2.850', isMe: false),
          const SizedBox(height: 12),
          _PlayerRankItem(rank: 2, name: 'Zeynep K.', score: '2.720', isMe: false),
          const SizedBox(height: 12),
          _PlayerRankItem(rank: 3, name: 'Mehmet A.', score: '2.650', isMe: false),
          const Divider(),
          _PlayerRankItem(rank: 1250, name: 'Sen', score: '1.890', isMe: true),
        ],
      ),
    );
  }
}

class _PlayerRankItem extends StatelessWidget {
  final int rank;
  final String name;
  final String score;
  final bool isMe;

  const _PlayerRankItem({
    required this.rank,
    required this.name,
    required this.score,
    required this.isMe,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isMe 
                ? const Color(0xFFCE82FF).withOpacity(0.1)
                : rank <= 3 
                    ? const Color(0xFFFFD700).withOpacity(0.1)
                    : Colors.grey.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              '$rank',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isMe 
                    ? const Color(0xFFCE82FF)
                    : rank <= 3 
                        ? const Color(0xFFFFD700)
                        : Colors.grey,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            name,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isMe ? FontWeight.bold : FontWeight.normal,
              color: isMe ? const Color(0xFFCE82FF) : Colors.black,
            ),
          ),
        ),
        Text(
          '$score XP',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: isMe ? const Color(0xFFCE82FF) : Colors.grey,
          ),
        ),
      ],
    );
  }
}

// Başarım kartları
class _AchievementCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final bool isUnlocked;

  const _AchievementCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.isUnlocked,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUnlocked ? color.withOpacity(0.3) : Colors.grey.withOpacity(0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isUnlocked 
                  ? color.withOpacity(0.1)
                  : Colors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon, 
              color: isUnlocked ? color : Colors.grey, 
              size: 24
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isUnlocked ? Colors.black : Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: TextStyle(
              fontSize: 12,
              color: isUnlocked ? Colors.grey : Colors.grey.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
          if (isUnlocked) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'Kazanıldı!',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}