import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Color brand = const Color(0xFF0A2342);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: brand,
        title: SizedBox(
          height: 32,
          child: Image.asset('assets/comentor.png', fit: BoxFit.contain),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(
              'Günlük Ders Programı',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: brand,
              ),
            ),
            const SizedBox(height: 12),
            _ScheduleCard(
              brand: brand,
              title: 'Matematik - 60 dk',
              subtitle: 'Konu: Fonksiyonlar, 30 soru çözümü',
              icon: Icons.calculate,
            ),
            _ScheduleCard(
              brand: brand,
              title: 'Fizik - 45 dk',
              subtitle: 'Konu: Newton Hareket Yasaları',
              icon: Icons.science,
            ),
            _ScheduleCard(
              brand: brand,
              title: 'Türkçe - 40 dk',
              subtitle: 'Paragraf - Hız ve Doğruluk çalışması',
              icon: Icons.menu_book,
            ),
            const SizedBox(height: 20),
            Text(
              'Bildirimler',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: brand,
              ),
            ),
            const SizedBox(height: 12),
            _NotificationTile(
              brand: brand,
              title: 'Yeni çalışma planı hazır',
              body: 'Eksik konularınız için güncel plan oluşturuldu.',
              icon: Icons.event_available,
            ),
            _NotificationTile(
              brand: brand,
              title: 'Deneme sonucu analizi',
              body: 'Son denemenizde paragraf netiniz %15 arttı.',
              icon: Icons.insights,
            ),
            const SizedBox(height: 20),
            Text(
              'Hızlı İşlemler',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: brand,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _QuickAction(
                    brand: brand,
                    icon: Icons.play_lesson,
                    label: 'Ders Başlat',
                    onTap: () {},
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickAction(
                    brand: brand,
                    icon: Icons.query_stats,
                    label: 'Analizler',
                    onTap: () {},
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickAction(
                    brand: brand,
                    icon: Icons.emoji_events,
                    label: 'Rozetler',
                    onTap: () {},
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  final Color brand;
  final String title;
  final String subtitle;
  final IconData icon;

  const _ScheduleCard({
    required this.brand,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: brand.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: brand.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.all(10),
            child: Icon(icon, color: brand),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final Color brand;
  final String title;
  final String body;
  final IconData icon;

  const _NotificationTile({
    required this.brand,
    required this.title,
    required this.body,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: brand.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: brand),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(body, style: const TextStyle(color: Colors.black54)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final Color brand;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({
    required this.brand,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: brand.withOpacity(0.06),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: brand),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}


