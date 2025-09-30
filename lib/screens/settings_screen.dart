import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _SectionTitle('Hesap'),
        const _SettingsTile(icon: Icons.lock, title: 'Şifre Değiştir'),
        const _SettingsTile(icon: Icons.notifications, title: 'Bildirimler'),
        const SizedBox(height: 16),
        const _SectionTitle('Uygulama'),
        const _SettingsTile(icon: Icons.color_lens, title: 'Tema'),
        const _SettingsTile(icon: Icons.language, title: 'Dil'),
        const SizedBox(height: 16),
        const _SectionTitle('Hakkında'),
        const _SettingsTile(icon: Icons.info, title: 'Hakkında'),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  const _SettingsTile({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(border: Border.all(color: Colors.grey.withOpacity(0.2)), borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        Icon(icon),
        const SizedBox(width: 10),
        Expanded(child: Text(title)),
        const Icon(Icons.chevron_right),
      ]),
    );
  }
}


