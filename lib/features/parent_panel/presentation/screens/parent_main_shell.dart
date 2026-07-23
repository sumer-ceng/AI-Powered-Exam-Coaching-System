import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/app_state_provider.dart';
import '../../../../providers/auth_provider.dart';
import '../../../../providers/parent_provider.dart';
import 'parent_auth_screen.dart';
import 'parent_dashboard_screen.dart';
import 'parent_schedule_screen.dart';
import 'parent_homework_screen.dart';
import 'parent_communication_screen.dart';
import 'parent_profile_screen.dart';

class ParentMainShell extends StatefulWidget {
  const ParentMainShell({super.key});

  static Future<void> logout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.logout_rounded, color: Color(0xFF1E3A8A), size: 24),
            SizedBox(width: 12),
            Text(
              'Çıkış Yap',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
                fontSize: 18,
              ),
            ),
          ],
        ),
        content: const Text(
          'Veli portalından çıkış yapmak istediğinize emin misiniz?',
          style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'İptal',
              style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w600),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E3A8A),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            child: const Text('Çıkış Yap', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final appState = Provider.of<AppStateProvider>(context, listen: false);
      await auth.logout();
      await appState.logout();
      if (context.mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const ParentAuthScreen()),
          (route) => false,
        );
      }
    }
  }

  @override
  State<ParentMainShell> createState() => _ParentMainShellState();
}

class _ParentMainShellState extends State<ParentMainShell> {
  final List<Widget> _screens = [
    const ParentDashboardScreen(),
    const ParentScheduleScreen(),
    const ParentHomeworkScreen(),
    const ParentCommunicationScreen(),
    const ParentProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final parentProvider = context.watch<ParentProvider>();
    final currentIndex = parentProvider.currentTabIndex;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: _screens[currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: NavigationBarTheme(
              data: NavigationBarThemeData(
                indicatorColor: const Color(0xFFEFF6FF),
                labelTextStyle: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return const TextStyle(
                      color: Color(0xFF1E3A8A),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    );
                  }
                  return const TextStyle(
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  );
                }),
              ),
              child: NavigationBar(
                height: 65,
                selectedIndex: currentIndex,
                onDestinationSelected: (index) {
                  parentProvider.setCurrentTabIndex(index);
                },
                backgroundColor: Colors.transparent,
                elevation: 0,
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.dashboard_outlined, color: Color(0xFF64748B)),
                    selectedIcon: Icon(Icons.dashboard_rounded, color: Color(0xFF1E3A8A)),
                    label: 'Özet',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.calendar_month_outlined, color: Color(0xFF64748B)),
                    selectedIcon: Icon(Icons.calendar_month_rounded, color: Color(0xFF1E3A8A)),
                    label: 'Program',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.assignment_outlined, color: Color(0xFF64748B)),
                    selectedIcon: Icon(Icons.assignment_rounded, color: Color(0xFF1E3A8A)),
                    label: 'Ödevler',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.chat_bubble_outline_rounded, color: Color(0xFF64748B)),
                    selectedIcon: Icon(Icons.chat_bubble_rounded, color: Color(0xFF1E3A8A)),
                    label: 'İletişim',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.person_outline_rounded, color: Color(0xFF64748B)),
                    selectedIcon: Icon(Icons.person_rounded, color: Color(0xFF1E3A8A)),
                    label: 'Profil',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
