import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../theme/app_theme.dart';
import '../../../../models/remedial_lesson.dart';
import '../../../../services/teacher_panel_service.dart';
import '../../../../providers/auth_provider.dart';
import 'teacher_attendance_screen.dart';

class TeacherWeekendLessonsScreen extends StatefulWidget {
  const TeacherWeekendLessonsScreen({super.key});

  @override
  State<TeacherWeekendLessonsScreen> createState() => _TeacherWeekendLessonsScreenState();
}

class _TeacherWeekendLessonsScreenState extends State<TeacherWeekendLessonsScreen> {
  final TeacherPanelService _teacherPanelService = TeacherPanelService();
  List<RemedialLesson> _myLessons = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadWeekendLessons();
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

      // 1) Sınıfları çek
      final classrooms = await _teacherPanelService.getClassrooms();
      List<RemedialLesson> lessons = [];

      // 2) Her sınıfın haftalık ders programını çek
      for (var c in classrooms) {
        final slots = await _teacherPanelService.getWeeklyTimetable(c.id);

        // 3) Bu hocaya ait olan ve Cumartesi(6) ya da Pazar(7) gününe denk gelen dersleri filtrele
        final weekendSlots = slots.where((s) =>
            s.teacherId == teacherId && (s.dayOfWeek == 6 || s.dayOfWeek == 7));

        for (var slot in weekendSlots) {
          lessons.add(RemedialLesson(
            id: "${slot.dayOfWeek}_${slot.periodNumber}",
            teacherId: teacherId.toString(),
            teacherName: slot.teacherName ?? auth.user?.fullName ?? 'Öğretmen',
            topic: slot.subjectName,
            classroomId: c.id.toString(),
            classroomName: c.name,
            timeSlot: "${slot.dayOfWeek == 6 ? 'Cumartesi' : 'Pazar'} ${slot.startTime} - ${slot.endTime}",
            isBlockSession: false,
            isClassStudy: true,
            students: List.generate(c.studentCount, (i) => RemedialStudent(id: i, name: '', examScore: 0, level: '')),
            attendance: {},
          ));
        }
      }

      if (mounted) {
        setState(() {
          _myLessons = lessons;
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

  DateTime _getDateForDayOfWeek(int targetDayOfWeek) {
    final now = DateTime.now();
    final currentDayOfWeek = now.weekday;
    final difference = targetDayOfWeek - currentDayOfWeek;
    return now.add(Duration(days: difference));
  }

  @override
  Widget build(BuildContext context) {
    Widget content;

    if (_isLoading) {
      content = const Center(
        child: CircularProgressIndicator(),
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
      content = const Center(
        child: Text("Hafta sonu için planlanmış etüt bulunmamaktadır.", style: TextStyle(color: AppTheme.textSecondary)),
      );
    } else {
      content = ListView.builder(
        itemCount: _myLessons.length,
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          final lesson = _myLessons[index];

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
                            lesson.classroomName,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.accentPurple),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    lesson.topic,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.primaryDark),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.access_time_rounded, size: 14, color: AppTheme.textSecondary),
                      const SizedBox(width: 6),
                      Text(
                        lesson.timeSlot,
                        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                      ),
                      const Spacer(),
                      const Icon(Icons.people_alt_rounded, size: 14, color: AppTheme.textSecondary),
                      const SizedBox(width: 6),
                      Text(
                        "${lesson.students.length} Öğrenci",
                        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Divider(height: 1),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Sınıf Etüdü",
                        style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: AppTheme.textMuted),
                      ),
                      ElevatedButton.icon(
                        onPressed: () {
                          final parts = lesson.id.split('_');
                          final dayOfWeek = int.tryParse(parts[0]) ?? 6;
                          final period = int.tryParse(parts[1]) ?? 1;
                          final date = _getDateForDayOfWeek(dayOfWeek);

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => TeacherAttendanceScreen(
                                initialClassroomId: int.tryParse(lesson.classroomId),
                                initialDate: date,
                                initialPeriod: period,
                              ),
                            ),
                          ).then((_) => _loadWeekendLessons());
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
      body: content,
    );
  }
}
