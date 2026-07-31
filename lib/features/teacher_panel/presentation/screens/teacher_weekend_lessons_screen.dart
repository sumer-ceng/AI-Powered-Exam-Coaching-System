import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../../theme/app_theme.dart';
import '../../../../services/teacher_panel_service.dart';
import '../../../../providers/auth_provider.dart';
import 'teacher_etut_attendance_screen.dart';

class TeacherWeekendLessonsScreen extends StatefulWidget {
  const TeacherWeekendLessonsScreen({super.key});

  @override
  State<TeacherWeekendLessonsScreen> createState() => _TeacherWeekendLessonsScreenState();
}

class _TeacherWeekendLessonsScreenState extends State<TeacherWeekendLessonsScreen> {
  final TeacherPanelService _teacherPanelService = TeacherPanelService();
  List<Map<String, dynamic>> _myLessons = [];
  bool _isLoading = true;
  String? _errorMessage;

  // Selected day: 6 = Saturday, 7 = Sunday
  int _selectedDayOfWeek = 6;

  @override
  void initState() {
    super.initState();
    _loadWeekendLessons();
  }

  DateTime _getDateForDayOfWeek(int targetDayOfWeek) {
    final now = DateTime.now();
    final currentDayOfWeek = now.weekday;
    final difference = targetDayOfWeek - currentDayOfWeek;
    return now.add(Duration(days: difference));
  }

  Future<void> _loadWeekendLessons() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final teacherId = auth.user?.teacherId ?? 1;

      // Determine target date (Saturday or Sunday)
      final targetDate = _getDateForDayOfWeek(_selectedDayOfWeek);
      final dateStr = DateFormat('yyyy-MM-dd').format(targetDate);

      // Fetch all sessions for that date
      final allSessions = await _teacherPanelService.getEtutSessions(dateStr);

      // Filter sessions for the current teacher
      final filteredSessions = allSessions.where((s) {
        final tId = (s['teacher_id'] ?? s['teacherId'] as num?)?.toInt();
        return tId == teacherId;
      }).toList();

      if (mounted) {
        setState(() {
          _myLessons = filteredSessions;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = "Etüt bilgileri yüklenemedi: $e";
        });
      }
    }
  }

  String _formatDayLabel(int dayOfWeek) {
    final date = _getDateForDayOfWeek(dayOfWeek);
    return DateFormat('d MMMM', 'tr_TR').format(date);
  }

  @override
  Widget build(BuildContext context) {
    Widget content;

    if (_isLoading) {
      content = const Center(
        child: CircularProgressIndicator(color: AppTheme.accentBlue),
      );
    } else if (_errorMessage != null) {
      content = Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded, size: 48, color: Colors.redAccent),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadWeekendLessons,
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentBlue, foregroundColor: Colors.white),
                child: const Text("Tekrar Dene"),
              ),
            ],
          ),
        ),
      );
    } else if (_myLessons.isEmpty) {
      content = Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.calendar_today_rounded, size: 48, color: AppTheme.textMuted),
              const SizedBox(height: 16),
              Text(
                "${_selectedDayOfWeek == 6 ? 'Cumartesi' : 'Pazar'} günü için planlanmış etütünüz bulunmamaktadır.",
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
              ),
            ],
          ),
        ),
      );
    } else {
      content = ListView.builder(
        itemCount: _myLessons.length,
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          final lesson = _myLessons[index];
          final subject = lesson['subject']?.toString() ?? 'Genel';
          final topic = lesson['topic']?.toString() ?? 'Etüt Çalışması';
          final classroom = lesson['classroom']?.toString() ?? 'Sınıf Bilgisi Yok';
          final startTime = lesson['start_time'] ?? lesson['startTime'] ?? '';
          final endTime = lesson['end_time'] ?? lesson['endTime'] ?? '';
          final sessionType = lesson['session_type'] ?? lesson['sessionType'] ?? 'MINI_GROUP';
          final studentsList = lesson['students'] as List? ?? [];
          final isClassStudy = sessionType == 'CLASS_STUDY';

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              side: BorderSide(color: Colors.grey.shade200),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.class_rounded, size: 14, color: AppTheme.accentPurple),
                          const SizedBox(width: 6),
                          Text(
                            classroom,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.accentPurple),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: (isClassStudy ? Colors.blue : Colors.teal).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isClassStudy ? 'Sınıf Etüdü' : 'Mini Grup',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: isClassStudy ? Colors.blue : Colors.teal,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '$subject - $topic',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.primaryDark),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.access_time_rounded, size: 14, color: AppTheme.textSecondary),
                      const SizedBox(width: 6),
                      Text(
                        "$startTime - $endTime",
                        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                      ),
                      const Spacer(),
                      const Icon(Icons.people_alt_rounded, size: 14, color: AppTheme.textSecondary),
                      const SizedBox(width: 6),
                      Text(
                        "${studentsList.length} Öğrenci",
                        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Divider(height: 1),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          final sId = (lesson['id'] ?? lesson['Id'] as num).toInt();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => TeacherEtutAttendanceScreen(
                                sessionId: sId,
                                sessionName: '$subject - $topic',
                                timeSlot: "$startTime - $endTime",
                                classroom: classroom,
                              ),
                            ),
                          ).then((updated) {
                            if (updated == true) {
                              _loadWeekendLessons();
                            }
                          });
                        },
                        icon: const Icon(Icons.assignment_turned_in_rounded, size: 14),
                        label: const Text("Yoklama Al"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.accentBlue,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusSm)),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: AppTheme.primaryDark),
        title: const Text(
          "Hafta Sonu Etütlerim",
          style: TextStyle(color: AppTheme.primaryDark, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadWeekendLessons,
            tooltip: "Yenile",
          ),
        ],
      ),
      body: Column(
        children: [
          // Horizontal Day Selector
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            child: Row(
              children: [
                _buildDayTab(6, "Cumartesi"),
                const SizedBox(width: 12),
                _buildDayTab(7, "Pazar"),
              ],
            ),
          ),
          const Divider(height: 1),
          // List content
          Expanded(child: content),
        ],
      ),
    );
  }

  Widget _buildDayTab(int dayOfWeek, String dayName) {
    final isSelected = _selectedDayOfWeek == dayOfWeek;
    final dateLabel = _formatDayLabel(dayOfWeek);

    return Expanded(
      child: InkWell(
        onTap: () {
          if (_selectedDayOfWeek != dayOfWeek) {
            setState(() {
              _selectedDayOfWeek = dayOfWeek;
            });
            _loadWeekendLessons();
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.accentBlue : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(12),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppTheme.accentBlue.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    )
                  ]
                : null,
          ),
          child: Column(
            children: [
              Text(
                dayName,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppTheme.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                dateLabel,
                style: TextStyle(
                  color: isSelected ? Colors.white70 : AppTheme.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
