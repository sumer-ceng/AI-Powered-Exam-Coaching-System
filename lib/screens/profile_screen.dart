import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Profil header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF58CC02), Color(0xFF4CAF50)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.white.withOpacity(0.2),
                      child: const Icon(Icons.person, size: 40, color: Colors.white),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFF9600),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.star, size: 16, color: Colors.white),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Öğrenci Adı',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Seviye 12 • Bronz II',
                  style: TextStyle(fontSize: 16, color: Colors.white70),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _StatItem(icon: Icons.local_fire_department, label: 'Seri', value: '7 gün'),
                    _StatItem(icon: Icons.star, label: 'XP', value: '2.450'),
                    _StatItem(icon: Icons.emoji_events, label: 'Rozet', value: '12'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // Rozetler bölümü
          const Text(
            'Rozetler',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            children: const [
              _AchievementBadge(
                icon: Icons.local_fire_department,
                title: 'Seri Çalışan',
                isEarned: true,
                color: Color(0xFFFF9600),
              ),
              _AchievementBadge(
                icon: Icons.timer,
                title: 'Günlük Hedef',
                isEarned: true,
                color: Color(0xFF58CC02),
              ),
              _AchievementBadge(
                icon: Icons.emoji_events,
                title: 'Lig Şampiyonu',
                isEarned: false,
                color: Color(0xFFCE82FF),
              ),
              _AchievementBadge(
                icon: Icons.school,
                title: 'Matematik Ustası',
                isEarned: true,
                color: Color(0xFF1CB0F6),
              ),
              _AchievementBadge(
                icon: Icons.menu_book,
                title: 'Türkçe Ustası',
                isEarned: false,
                color: Color(0xFF1CB0F6),
              ),
              _AchievementBadge(
                icon: Icons.science,
                title: 'Fizik Ustası',
                isEarned: false,
                color: Color(0xFFFF9600),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // İlerleme çubuğu
          Container(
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Seviye İlerlemesi',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: 0.6,
                        backgroundColor: Colors.grey[300],
                        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF58CC02)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text('600/1000 XP', style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Seviye 13 için 400 XP daha gerekli',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Duolingo tarzı istatistik öğesi
class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatItem({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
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
    );
  }
}

// Duolingo tarzı başarı rozeti
class _AchievementBadge extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isEarned;
  final Color color;

  const _AchievementBadge({
    required this.icon,
    required this.title,
    required this.isEarned,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isEarned ? color.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isEarned ? color : Colors.grey.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: isEarned ? color : Colors.grey,
            size: 32,
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isEarned ? color : Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
          if (isEarned)
            const Icon(
              Icons.check_circle,
              color: Color(0xFF58CC02),
              size: 16,
            ),
        ],
      ),
    );
  }
}


