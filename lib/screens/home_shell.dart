import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'schedule_screen.dart';
import 'leagues_screen.dart';
import 'exams_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;
  final Color _brand = const Color(0xFF0A2342);

  final List<Widget> _pages = const [
    DashboardScreen(),
    ScheduleScreen(),
    LeaguesScreen(),
    ExamsScreen(),
    ProfileScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: _brand,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Ana Sayfa'),
          BottomNavigationBarItem(icon: Icon(Icons.schedule), label: 'Program'),
          BottomNavigationBarItem(icon: Icon(Icons.emoji_events), label: 'Ligler'),
          BottomNavigationBarItem(icon: Icon(Icons.query_stats), label: 'Denemeler'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Ayarlar'),
        ],
      ),
    );
  }
}



