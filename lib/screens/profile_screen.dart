import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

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
                  // İstatistikler
                  const Text(
                    'İstatistikler',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _StatsCard(
                        title: 'Toplam Deneme',
                        value: '25',
                        icon: Icons.quiz,
                        color: const Color(0xFF58CC02),
                      )),
                      const SizedBox(width: 12),
                      Expanded(child: _StatsCard(
                        title: 'Ortalama Net',
                        value: '85.5',
                        icon: Icons.trending_up,
                        color: const Color(0xFF1CB0F6),
                      )),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _StatsCard(
                        title: 'Çalışma Günü',
                        value: '45',
                        icon: Icons.calendar_today,
                        color: const Color(0xFFFF9600),
                      )),
                      const SizedBox(width: 12),
                      Expanded(child: _StatsCard(
                        title: 'Toplam Saat',
                        value: '128',
                        icon: Icons.access_time,
                        color: const Color(0xFFCE82FF),
                      )),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Başarımlar
                  const Text(
                    'Başarımlar',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _AchievementCard(
                        title: 'İlk Deneme',
                        description: 'İlk denemenizi tamamladınız',
                        icon: Icons.star,
                        isUnlocked: true,
                      )),
                      const SizedBox(width: 12),
                      Expanded(child: _AchievementCard(
                        title: '7 Gün Streak',
                        description: '7 gün üst üste çalıştınız',
                        icon: Icons.local_fire_department,
                        isUnlocked: true,
                      )),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _AchievementCard(
                        title: '100+ Net',
                        description: '100+ net yapın',
                        icon: Icons.emoji_events,
                        isUnlocked: false,
                      )),
                      const SizedBox(width: 12),
                      Expanded(child: _AchievementCard(
                        title: 'Top 100',
                        description: 'İlk 100\'e girin',
                        icon: Icons.trending_up,
                        isUnlocked: false,
                      )),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Profil Ayarları
                  const Text(
                    'Profil Ayarları',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  _SettingsCard(
                    title: 'Kişisel Bilgiler',
                    description: 'Ad, soyad, okul bilgileri',
                    icon: Icons.person,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Kişisel bilgiler sayfası açılıyor...')),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _SettingsCard(
                    title: 'Bildirimler',
                    description: 'Hatırlatmalar ve güncellemeler',
                    icon: Icons.notifications,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Bildirim ayarları açılıyor...')),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _SettingsCard(
                    title: 'Gizlilik',
                    description: 'Gizlilik ve güvenlik ayarları',
                    icon: Icons.security,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Gizlilik ayarları açılıyor...')),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _SettingsCard(
                    title: 'Yardım',
                    description: 'SSS ve destek',
                    icon: Icons.help,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Yardım sayfası açılıyor...')),
                      );
                    },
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
          colors: [Color(0xFF58CC02), Color(0xFF4CAF50)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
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
          const SizedBox(height: 4),
          const Text(
            'Anadolu Lisesi - 12/A',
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
                icon: Icons.star, 
                label: 'XP', 
                value: '3.850'
              )),
              const SizedBox(width: 12),
              Expanded(child: _StatCard(
                icon: Icons.local_fire_department, 
                label: 'Streak', 
                value: '7 gün'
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

// İstatistik kartları
class _StatsCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatsCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// Başarım kartları
class _AchievementCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final bool isUnlocked;

  const _AchievementCard({
    required this.title,
    required this.description,
    required this.icon,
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
          color: isUnlocked 
              ? const Color(0xFF58CC02).withOpacity(0.3)
              : Colors.grey.withOpacity(0.3),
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
                  ? const Color(0xFF58CC02).withOpacity(0.1)
                  : Colors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon, 
              color: isUnlocked 
                  ? const Color(0xFF58CC02)
                  : Colors.grey, 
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
        ],
      ),
    );
  }
}

// Ayar kartları
class _SettingsCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final VoidCallback? onTap;

  const _SettingsCard({
    required this.title,
    required this.description,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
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
                color: const Color(0xFF1CB0F6).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: const Color(0xFF1CB0F6), size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
          ],
        ),
      ),
    );
  }
}