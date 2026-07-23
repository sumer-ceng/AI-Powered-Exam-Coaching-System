import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/auth_provider.dart';
import '../../../../providers/app_state_provider.dart';
import 'teacher_auth_screen.dart';
import '../../../../providers/notification_provider.dart';
import '../../../../services/super_admin_service.dart';
import '../../../../theme/app_theme.dart';

class SuperAdminMainShell extends StatefulWidget {
  const SuperAdminMainShell({super.key});

  @override
  State<SuperAdminMainShell> createState() => _SuperAdminMainShellState();
}

class _SuperAdminMainShellState extends State<SuperAdminMainShell> {
  int _currentIndex = 0;
  final SuperAdminService _adminService = SuperAdminService();

  // State variable lists
  Map<String, dynamic>? _dashboardData;
  List<dynamic> _schools = [];
  List<dynamic> _filteredSchools = [];
  List<dynamic> _users = [];
  List<dynamic> _filteredUsers = [];
  Map<String, dynamic>? _aiLogs;
  
  bool _isLoading = true;
  String? _error;

  // Search & Filter controllers
  final TextEditingController _schoolSearchController = TextEditingController();
  final TextEditingController _userSearchController = TextEditingController();
  String _selectedUserRole = 'All'; // All, Müdür, Rehber Öğretmen, Öğretmen, Öğrenci

  @override
  void initState() {
    super.initState();
    _loadAllData();
    
    // Register Notification settings
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<NotificationProvider>(context, listen: false).initSignalRAndFCM();
    });
  }

  @override
  void dispose() {
    _schoolSearchController.dispose();
    _userSearchController.dispose();
    super.dispose();
  }

  Future<void> _loadAllData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final results = await Future.wait([
        _adminService.getDashboard().catchError((e) => <String, dynamic>{}),
        _adminService.getSchools().catchError((e) => []),
        _adminService.getUsers().catchError((e) => []),
        _adminService.getAiLogs().catchError((e) => <String, dynamic>{}),
      ]);

      if (!mounted) return;

      setState(() {
        _dashboardData = results[0] as Map<String, dynamic>;
        _schools = results[1] as List<dynamic>;
        _filteredSchools = List.from(_schools);
        _users = results[2] as List<dynamic>;
        _filteredUsers = List.from(_users);
        _aiLogs = results[3] as Map<String, dynamic>;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Veriler yüklenirken hata oluştu: $e';
        _isLoading = false;
      });
    }
  }

  void _filterSchools(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredSchools = List.from(_schools);
      } else {
        _filteredSchools = _schools.where((school) {
          final name = (school['name'] ?? '').toString().toLowerCase();
          final principal = (school['principalName'] ?? '').toString().toLowerCase();
          return name.contains(query.toLowerCase()) || principal.contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  void _filterUsers() {
    final query = _userSearchController.text.toLowerCase();
    setState(() {
      _filteredUsers = _users.where((user) {
        final name = '${user['name'] ?? ''} ${user['surname'] ?? ''}'.toLowerCase();
        final email = (user['email'] ?? '').toString().toLowerCase();
        final role = (user['role'] ?? '').toString();

        final matchesSearch = name.contains(query) || email.contains(query);
        final matchesRole = _selectedUserRole == 'All' || role == _selectedUserRole;

        return matchesSearch && matchesRole;
      }).toList();
    });
  }

  Future<void> _toggleSchoolStatus(int schoolId, bool currentStatus) async {
    final newStatus = !currentStatus;
    try {
      final success = await _adminService.updateSchoolStatus(schoolId, newStatus);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Okul durumu ${newStatus ? "Aktif" : "Pasif"} olarak güncellendi.'),
            backgroundColor: AppTheme.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
        _loadAllData();
      } else {
        throw Exception('API error');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Okul durumu güncellenemedi.'),
          backgroundColor: AppTheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _logout() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Çıkış Yap', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text('Sistem yöneticisi oturumunu sonlandırmak istiyor musunuz?', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Vazgeç', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Çıkış Yap', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final appState = Provider.of<AppStateProvider>(context, listen: false);
      Provider.of<NotificationProvider>(context, listen: false).disconnectSignalR();
      await auth.logout();
      await appState.logout();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const TeacherAuthScreen()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                gradient: AppTheme.primaryGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.admin_panel_settings_rounded, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CoMentor Sistem Yönetimi',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                ),
                Text(
                  'Süper Admin Paneli',
                  style: TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white70),
            onPressed: _loadAllData,
            tooltip: 'Yenile',
          ),
          IconButton(
            icon: const Icon(Icons.power_settings_new_rounded, color: Colors.redAccent),
            onPressed: _logout,
            tooltip: 'Oturumu Kapat',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.indigoAccent))
          : _error != null
              ? _buildErrorView()
              : SafeArea(
                  child: IndexedStack(
                    index: _currentIndex,
                    children: [
                      _buildOverviewSection(),
                      _buildSchoolsSection(),
                      _buildUsersSection(),
                      _buildAiLogsSection(),
                    ],
                  ),
                ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF1E293B),
          border: Border(top: BorderSide(color: Colors.white10, width: 0.5)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          backgroundColor: const Color(0xFF1E293B),
          selectedItemColor: Colors.indigoAccent,
          unselectedItemColor: Colors.white54,
          type: BottomNavigationBarType.fixed,
          onTap: (index) => setState(() => _currentIndex = index),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'Genel Bakış'),
            BottomNavigationBarItem(icon: Icon(Icons.apartment_rounded), label: 'Okullar'),
            BottomNavigationBarItem(icon: Icon(Icons.people_rounded), label: 'Kullanıcılar'),
            BottomNavigationBarItem(icon: Icon(Icons.psychology_rounded), label: 'AI Logları'),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 48),
            const SizedBox(height: 16),
            Text(
              _error ?? 'Bir hata oluştu.',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loadAllData,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.indigoAccent),
              child: const Text('Tekrar Dene'),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // TAB 1: OVERVIEW SECTION
  // ==========================================
  Widget _buildOverviewSection() {
    final totalSchools = _dashboardData?['totalSchools'] ?? 0;
    final activeSchools = _dashboardData?['activeSchools'] ?? 0;
    final totalTeachers = _dashboardData?['totalTeachers'] ?? 0;
    final totalStudents = _dashboardData?['totalStudents'] ?? 0;
    final totalCounselors = _dashboardData?['totalCounselors'] ?? 0;
    final totalTokens = _dashboardData?['totalAiTokensUsed'] ?? 0;
    final serverLoad = _dashboardData?['serverLoad'] ?? '%0';
    final systemStatus = _dashboardData?['systemStatus'] ?? 'Bilinmiyor';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Server Health Dashboard Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.indigoAccent.withOpacity(0.2)),
              boxShadow: [
                BoxShadow(
                  color: Colors.indigoAccent.withOpacity(0.05),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('SİSTEM SAĞLIK RAPORU', style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        systemStatus,
                        style: const TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Sunucu Yükü', style: TextStyle(color: Colors.white38, fontSize: 11)),
                          const SizedBox(height: 4),
                          Text(serverLoad, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('AI Token Kullanımı', style: TextStyle(color: Colors.white38, fontSize: 11)),
                          const SizedBox(height: 4),
                          Text('$totalTokens', style: const TextStyle(color: Colors.indigoAccent, fontSize: 20, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          const Text('Sistem Dağılımı', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),

          // Stats cards grid
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 1.3,
            children: [
              _buildStatCard('Okullar', '$activeSchools/$totalSchools', Icons.apartment_rounded, Colors.purple),
              _buildStatCard('Öğretmenler', '$totalTeachers', Icons.school_rounded, Colors.blue),
              _buildStatCard('Rehberler', '$totalCounselors', Icons.psychology_rounded, Colors.teal),
              _buildStatCard('Öğrenciler', '$totalStudents', Icons.people_rounded, Colors.orange),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.03)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(color: Colors.white38, fontSize: 11)),
        ],
      ),
    );
  }

  // ==========================================
  // TAB 2: SCHOOLS LIST SECTION
  // ==========================================
  Widget _buildSchoolsSection() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            controller: _schoolSearchController,
            onChanged: _filterSchools,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Okul adı veya müdür ismi ile ara...',
              hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
              prefixIcon: const Icon(Icons.search_rounded, color: Colors.white38),
              filled: true,
              fillColor: const Color(0xFF1E293B),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
            ),
          ),
        ),
        Expanded(
          child: _filteredSchools.isEmpty
              ? const Center(child: Text('Okul bulunamadı.', style: TextStyle(color: Colors.white38)))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _filteredSchools.length,
                  itemBuilder: (context, index) {
                    final school = _filteredSchools[index];
                    final int id = school['id'] ?? 0;
                    final String name = school['name'] ?? '';
                    final bool isActive = school['isActive'] ?? false;
                    final String principal = school['principalName'] ?? 'Belirtilmedi';
                    final int studentCount = school['studentCount'] ?? 0;
                    final int teacherCount = school['teacherCount'] ?? 0;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: isActive ? Colors.indigoAccent.withOpacity(0.1) : Colors.transparent),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  name,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Switch(
                                value: isActive,
                                activeColor: Colors.indigoAccent,
                                activeTrackColor: Colors.indigoAccent.withOpacity(0.3),
                                onChanged: (value) => _toggleSchoolStatus(id, isActive),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.person_outline_rounded, color: Colors.white38, size: 14),
                              const SizedBox(width: 6),
                              Text('Müdür: $principal', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Divider(color: Colors.white10, height: 1),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Öğretmen: $teacherCount', style: const TextStyle(color: Colors.white38, fontSize: 11)),
                              Text('Öğrenci: $studentCount', style: const TextStyle(color: Colors.white38, fontSize: 11)),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // ==========================================
  // TAB 3: USERS LIST SECTION
  // ==========================================
  Widget _buildUsersSection() {
    final roles = ['All', 'Öğretmen', 'Öğrenci'];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                controller: _userSearchController,
                onChanged: (_) => _filterUsers(),
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Kullanıcı adı veya e-posta ile ara...',
                  hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
                  prefixIcon: const Icon(Icons.search_rounded, color: Colors.white38),
                  filled: true,
                  fillColor: const Color(0xFF1E293B),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 10),
              // Role Filter chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: roles.map((role) {
                    final isSelected = _selectedUserRole == role;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: Text(role == 'All' ? 'Tümü' : role),
                        selected: isSelected,
                        selectedColor: Colors.indigoAccent,
                        backgroundColor: const Color(0xFF1E293B),
                        labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.white54, fontSize: 12),
                        onSelected: (val) {
                          if (val) {
                            setState(() {
                              _selectedUserRole = role;
                              _filterUsers();
                            });
                          }
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _filteredUsers.isEmpty
              ? const Center(child: Text('Kullanıcı bulunamadı.', style: TextStyle(color: Colors.white38)))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _filteredUsers.length,
                  itemBuilder: (context, index) {
                    final user = _filteredUsers[index];
                    final String name = '${user['name'] ?? ''} ${user['surname'] ?? ''}';
                    final String email = user['email'] ?? '';
                    final String role = user['role'] ?? '';
                    final String schoolName = user['schoolName'] ?? '-';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white.withOpacity(0.02)),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.indigoAccent.withOpacity(0.12),
                            radius: 20,
                            child: Text(
                              name.isNotEmpty ? name[0].toUpperCase() : '?',
                              style: const TextStyle(color: Colors.indigoAccent, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                                const SizedBox(height: 2),
                                Text(email, style: const TextStyle(color: Colors.white38, fontSize: 11)),
                                const SizedBox(height: 4),
                                Text('Okul: $schoolName', style: const TextStyle(color: Colors.white38, fontSize: 10)),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.indigoAccent.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              role,
                              style: const TextStyle(color: Colors.indigoAccent, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // ==========================================
  // TAB 4: AI LOGS SECTION
  // ==========================================
  Widget _buildAiLogsSection() {
    final totalPredictions = _aiLogs?['totalPredictions'] ?? 0;
    final totalSchedules = _aiLogs?['totalScheduleGenerations'] ?? 0;
    final totalVideos = _aiLogs?['totalVideoRecommendations'] ?? 0;
    final List<dynamic> logs = _aiLogs?['recentLogs'] ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Yapay Zeka Servis Kullanımı', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),

          // Mini statistics list
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.02)),
            ),
            child: Column(
              children: [
                _buildLogMetricRow('Net Tahmin Hesaplamaları', '$totalPredictions'),
                const Divider(color: Colors.white10, height: 24),
                _buildLogMetricRow('Çalışma Programı Üretimi', '$totalSchedules'),
                const Divider(color: Colors.white10, height: 24),
                _buildLogMetricRow('Video Öneri İstekleri', '$totalVideos'),
              ],
            ),
          ),
          const SizedBox(height: 28),

          const Text('Son Sistem Logları', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),

          // Console Log Container
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.indigoAccent.withOpacity(0.2)),
            ),
            child: logs.isEmpty
                ? const Text('Log bulunamadı.', style: TextStyle(color: Colors.green, fontFamily: 'monospace', fontSize: 12))
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: logs.map((log) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Text(
                          log.toString(),
                          style: const TextStyle(
                            color: Colors.greenAccent,
                            fontFamily: 'monospace',
                            fontSize: 11,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogMetricRow(String label, String count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13)),
        Text(
          count,
          style: const TextStyle(color: Colors.indigoAccent, fontSize: 15, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
