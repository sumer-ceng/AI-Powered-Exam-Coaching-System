import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show Platform;
import '../../../../theme/app_theme.dart';
import '../../../../services/notification_service.dart';

// --- MOCK MODELS ---
class MockStudent {
  final int id;
  final String name;
  final int examScore;
  final String level; // "Başlangıç", "Orta", "İleri"
  final String reason; // e.g., "Deneme #3 Matematik Düşük", "Veli Matematik Özel İstek"
  final bool isRecommended; // true: Recommended (Low score), false: Request

  const MockStudent({
    required this.id,
    required this.name,
    required this.examScore,
    required this.level,
    required this.reason,
    required this.isRecommended,
  });
}

class MockTeacher {
  final int id;
  final String name;
  final String subject;
  final double baseScheduledHours; // Already scheduled hours in other contexts

  const MockTeacher({
    required this.id,
    required this.name,
    required this.subject,
    required this.baseScheduledHours,
  });
}

class MockClassroom {
  final int id;
  final String name;

  const MockClassroom({
    required this.id,
    required this.name,
  });
}

class MockSession {
  final String id;
  String teacherId;
  String topic;
  String classroomId;
  String timeSlot; // key to slots
  bool isBlockSession; // true: 60 mins, false: 30 mins
  List<MockStudent> students;
  bool isClassStudy; // true: Sınıf Etüdü, false: Mini Grup

  MockSession({
    required this.id,
    required this.teacherId,
    required this.topic,
    required this.classroomId,
    required this.timeSlot,
    required this.isBlockSession,
    required this.students,
    required this.isClassStudy,
  });

  MockSession copyWith({
    String? id,
    String? teacherId,
    String? topic,
    String? classroomId,
    String? timeSlot,
    bool? isBlockSession,
    List<MockStudent>? students,
    bool? isClassStudy,
  }) {
    return MockSession(
      id: id ?? this.id,
      teacherId: teacherId ?? this.teacherId,
      topic: topic ?? this.topic,
      classroomId: classroomId ?? this.classroomId,
      timeSlot: timeSlot ?? this.timeSlot,
      isBlockSession: isBlockSession ?? this.isBlockSession,
      students: students ?? this.students,
      isClassStudy: isClassStudy ?? this.isClassStudy,
    );
  }
}

// --- MAIN WIDGET ---
class WeekendSchedulerScreen extends StatefulWidget {
  const WeekendSchedulerScreen({super.key});

  @override
  State<WeekendSchedulerScreen> createState() => _WeekendSchedulerScreenState();
}

class _WeekendSchedulerScreenState extends State<WeekendSchedulerScreen> with SingleTickerProviderStateMixin {
  // Check if Desktop/Web Platform
  bool get _isDesktopOrWeb {
    if (kIsWeb) return true;
    try {
      return Platform.isWindows || Platform.isMacOS || Platform.isLinux;
    } catch (_) {
      return false;
    }
  }

  // Simulator State
  bool _isOverrideMode = false;
  late TabController _tabController;

  // Student Selection state
  final Set<int> _selectedStudentIds = {};
  bool _isClassStudyToggle = false;

  // Mock Database
  final List<MockStudent> _students = [
    // Recommended due to low scores
    const MockStudent(id: 1, name: "Ali Yılmaz", examScore: 42, level: "Başlangıç", reason: "Deneme #3 Matematik Net: 4/40", isRecommended: true),
    const MockStudent(id: 2, name: "Ayşe Kaya", examScore: 48, level: "Başlangıç", reason: "Deneme #3 Geometri Net: 2/10", isRecommended: true),
    const MockStudent(id: 3, name: "Mehmet Demir", examScore: 50, level: "Başlangıç", reason: "Deneme #3 Fizik Net: 3/14", isRecommended: true),
    const MockStudent(id: 4, name: "Deniz Arslan", examScore: 53, level: "Başlangıç", reason: "Deneme #3 Kimya Net: 2/13", isRecommended: true),
    const MockStudent(id: 5, name: "Elif Bulut", examScore: 71, level: "Orta", reason: "Deneme #3 Türkçe Net: 22/40", isRecommended: true),
    // Requests
    const MockStudent(id: 6, name: "Fatma Şahin", examScore: 89, level: "İleri", reason: "Veli Kimya Takviye Talebi", isRecommended: false),
    const MockStudent(id: 7, name: "Can Öztürk", examScore: 92, level: "İleri", reason: "Öğrenci Fizik Soru Çözüm Talebi", isRecommended: false),
    const MockStudent(id: 8, name: "Zeynep Çelik", examScore: 84, level: "İleri", reason: "Veli Biyoloji Odak Grup Talebi", isRecommended: false),
    const MockStudent(id: 9, name: "Burak Koç", examScore: 65, level: "Orta", reason: "Öğrenci Matematik Problemleri Talebi", isRecommended: false),
    const MockStudent(id: 10, name: "Selin Öner", examScore: 68, level: "Orta", reason: "Veli Geometri Analitik Talebi", isRecommended: false),
  ];

  final List<MockTeacher> _teachers = [
    const MockTeacher(id: 101, name: "Ahmet Yılmaz", subject: "Matematik", baseScheduledHours: 5.5),
    const MockTeacher(id: 102, name: "Seda Kaya", subject: "Fizik", baseScheduledHours: 2.0),
    const MockTeacher(id: 103, name: "Murat Demir", subject: "Kimya", baseScheduledHours: 4.5),
    const MockTeacher(id: 104, name: "Elif Şahin", subject: "Biyoloji", baseScheduledHours: 1.0),
  ];

  final List<MockClassroom> _classrooms = [
    const MockClassroom(id: 201, name: "Sınıf 101"),
    const MockClassroom(id: 202, name: "Sınıf 102"),
    const MockClassroom(id: 203, name: "Sınıf 103"),
  ];

  final List<String> _timeSlots = [
    "Cts 09:00 - 09:30",
    "Cts 09:40 - 10:10",
    "Cts 10:20 - 10:50",
    "Cts 11:00 - 11:30",
    "Cts 11:40 - 12:10",
    "Paz 09:00 - 09:30",
    "Paz 09:40 - 10:10",
    "Paz 10:20 - 10:50",
    "Paz 11:00 - 11:30",
    "Paz 11:40 - 12:10",
  ];

  // Active sessions (Draft schedule created by AI and Guidance Counselor)
  late List<MockSession> _sessions;

  // Conflict state
  final Map<String, String> _hardConflicts = {};
  final Map<String, String> _softWarnings = {};
  bool _hasHardConflict = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    _sessions = [
      MockSession(
        id: "s1",
        teacherId: "101",
        topic: "Trigonometri Giriş",
        classroomId: "201",
        timeSlot: "Cts 09:00 - 09:30",
        isBlockSession: false,
        isClassStudy: false,
        students: [
          _students[0],
          _students[1],
        ],
      ),
      MockSession(
        id: "s2",
        teacherId: "102",
        topic: "Optik Kırılma",
        classroomId: "202",
        timeSlot: "Cts 09:40 - 10:10",
        isBlockSession: true,
        isClassStudy: true,
        students: [
          _students[2],
          _students[6],
        ],
      ),
    ];

    _recalculateConflicts();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // --- CONFLICT & VERIFICATION ENGINE (Rule 1: Double Booking checking for Teacher, Students, Classroom) ---
  void _recalculateConflicts() {
    _hardConflicts.clear();
    _softWarnings.clear();
    _hasHardConflict = false;

    // Helper map of slots occupied by each session (including block hour expansion)
    Map<String, List<String>> sessionSlots = {};
    for (var session in _sessions) {
      List<String> occupied = [session.timeSlot];
      if (session.isBlockSession) {
        int idx = _timeSlots.indexOf(session.timeSlot);
        if (idx != -1 && idx + 1 < _timeSlots.length) {
          String currentDay = session.timeSlot.substring(0, 3);
          String nextSlot = _timeSlots[idx + 1];
          String nextDay = nextSlot.substring(0, 3);
          if (currentDay == nextDay) {
            occupied.add(nextSlot);
          }
        }
      }
      sessionSlots[session.id] = occupied;
    }

    // 1. HARD DOUBLE-BOOKING CHECK
    for (int i = 0; i < _sessions.length; i++) {
      var s1 = _sessions[i];
      var slots1 = sessionSlots[s1.id] ?? [];

      for (int j = i + 1; j < _sessions.length; j++) {
        var s2 = _sessions[j];
        var slots2 = sessionSlots[s2.id] ?? [];

        // Check if sessions overlap in time
        bool overlap = slots1.any((slot) => slots2.contains(slot));
        if (overlap) {
          // A. Classroom Double-Booked
          if (s1.classroomId == s2.classroomId) {
            String error = "Sınıf çakışması: ${_getClassroomName(s1.classroomId)} aynı saatte iki kez rezerve edildi.";
            _hardConflicts[s1.id] = error;
            _hardConflicts[s2.id] = error;
            _hasHardConflict = true;
          }

          // B. Teacher Double-Booked
          if (s1.teacherId == s2.teacherId) {
            String error = "Öğretmen çakışması: ${_getTeacherName(s1.teacherId)} aynı saatte iki etüte atandı.";
            _hardConflicts[s1.id] = error;
            _hardConflicts[s2.id] = error;
            _hasHardConflict = true;
          }

          // C. Student Double-Booked
          List<int> overlappingStudentIds = [];
          for (var st1 in s1.students) {
            if (s2.students.any((st2) => st2.id == st1.id)) {
              overlappingStudentIds.add(st1.id);
            }
          }
          if (overlappingStudentIds.isNotEmpty) {
            String studentNames = overlappingStudentIds.map((id) => _students.firstWhere((s) => s.id == id).name).join(", ");
            String error = "Öğrenci çakışması: ($studentNames) aynı saatte iki farklı etüte yerleştirildi.";
            _hardConflicts[s1.id] = error;
            _hardConflicts[s2.id] = error;
            _hasHardConflict = true;
          }
        }
      }
    }

    // 2. SOFT WEEKEND HOUR LIMITS (exceeding 6 hours) & LEVEL MISMATCH
    Map<String, double> teacherHours = {};
    for (var teacher in _teachers) {
      teacherHours[teacher.id.toString()] = teacher.baseScheduledHours;
    }
    for (var session in _sessions) {
      double added = session.isBlockSession ? 1.0 : 0.5;
      teacherHours[session.teacherId] = (teacherHours[session.teacherId] ?? 0.0) + added;
    }

    for (var session in _sessions) {
      List<String> warnings = [];

      // A. Teacher duty limit > 6 hours
      double totalHrs = teacherHours[session.teacherId] ?? 0.0;
      if (totalHrs > 6.0) {
        warnings.add("Öğretmen Hafta Sonu Limitini Aştı (Toplam: $totalHrs saat, Limit: 6 saat)");
      }

      // B. Academic Level Mismatch
      if (session.students.length > 1) {
        int minScore = 100;
        int maxScore = 0;
        for (var st in session.students) {
          if (st.examScore < minScore) minScore = st.examScore;
          if (st.examScore > maxScore) maxScore = st.examScore;
        }
        if ((maxScore - minScore) > 30) {
          warnings.add("Akademik Seviye Uyuşmazlığı (En düşük net/puan: $minScore, En yüksek: $maxScore)");
        }
      }

      if (warnings.isNotEmpty) {
        _softWarnings[session.id] = warnings.join("\n");
      }
    }
  }

  String _getTeacherName(String id) {
    var t = _teachers.firstWhere((element) => element.id.toString() == id, orElse: () => _teachers[0]);
    return t.name;
  }

  String _getClassroomName(String id) {
    var c = _classrooms.firstWhere((element) => element.id.toString() == id, orElse: () => _classrooms[0]);
    return c.name;
  }

  // --- SAVE DRAFT & MOCK PUSH NOTIFICATIONS (Rule 3: Student Notification) ---
  void _saveDraftSchedule() {
    if (_hasHardConflict) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text("Kayıt Başarısız", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          content: const Text("Programda çözülmemiş çakışmalar mevcuttur. Lütfen kırmızı çerçeveli çakışmaları düzeltin."),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Kapat")),
          ],
        ),
      );
      return;
    }

    // Trigger mock notification service call
    final notificationService = NotificationService();
    for (var session in _sessions) {
      notificationService.sendMockEtutNotification(
        subject: session.topic,
        timeSlot: session.timeSlot,
      );
    }

    // Success and trigger notification simulation
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusLg)),
        title: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: AppTheme.success, size: 28),
            SizedBox(width: 12),
            Text("Program Kaydedildi", style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Hafta sonu etüt planı başarıyla kaydedildi."),
            SizedBox(height: 12),
            Text(
              "Bildirim Tetiklendi:\nÖğrencilere anlık bildirim gönderildi:\n\"Yeni bir etüt tanımlandı! [Ders Adı] - [Saat]\"",
              style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentBlue, foregroundColor: Colors.white),
            child: const Text("Kapat"),
          ),
        ],
      ),
    );
  }

  // --- ACTIONS ---
  void _createNewSessionDialog() {
    if (_selectedStudentIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Lütfen önce etüte eklenecek öğrencileri seçiniz."),
          backgroundColor: AppTheme.warning,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    List<MockStudent> selectedStudents = _students.where((s) => _selectedStudentIds.contains(s.id)).toList();
    
    // Dialog state
    String selectedTeacherId = _teachers[0].id.toString();
    String selectedClassroomId = _classrooms[0].id.toString();
    String selectedSlot = _timeSlots[0];
    String topicText = "";
    bool isBlock = false;
    String difficultyLevel = "Orta";

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusLg)),
              title: Row(
                children: [
                  const Icon(Icons.add_task_rounded, color: AppTheme.accentBlue),
                  const SizedBox(width: 10),
                  Text(
                    _isClassStudyToggle ? "Sınıf Etüdü Oluştur" : "Mini Grup Etüdü Oluştur",
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.primaryDark),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Seçilen Öğrenciler", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textSecondary)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: selectedStudents.map((s) {
                        return Chip(
                          label: Text("${s.name} (${s.examScore})"),
                          backgroundColor: AppTheme.surfaceLight,
                          labelStyle: const TextStyle(fontSize: 12, color: AppTheme.primaryDark),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusXs)),
                          padding: EdgeInsets.zero,
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    const Text("Konu Zorluğu", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textSecondary)),
                    const SizedBox(height: 6),
                    Row(
                      children: ["Başlangıç", "Orta", "Zor"].map((lvl) {
                        bool isSelected = difficultyLevel == lvl;
                        return Expanded(
                          child: InkWell(
                            onTap: () {
                              setDialogState(() {
                                difficultyLevel = lvl;
                                if (lvl == "Zor") {
                                  isBlock = true;
                                } else if (lvl == "Başlangıç") {
                                  isBlock = false;
                                }
                              });
                            },
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected ? AppTheme.accentBlue.withOpacity(0.12) : AppTheme.surfaceLight,
                                border: Border.all(color: isSelected ? AppTheme.accentBlue : Colors.grey.shade200, width: 1.5),
                                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                lvl,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  color: isSelected ? AppTheme.accentBlue : AppTheme.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    const Text("Ders Süresi", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textSecondary)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => setDialogState(() => isBlock = false),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: !isBlock ? AppTheme.accentPurple.withOpacity(0.1) : AppTheme.surfaceLight,
                                border: Border.all(color: !isBlock ? AppTheme.accentPurple : Colors.grey.shade200),
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(AppTheme.radiusSm),
                                  bottomLeft: Radius.circular(AppTheme.radiusSm),
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                "Tek Oturum (30 Dk)",
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: !isBlock ? FontWeight.bold : FontWeight.normal,
                                  color: !isBlock ? AppTheme.accentPurple : AppTheme.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: () => setDialogState(() => isBlock = true),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: isBlock ? AppTheme.accentPurple.withOpacity(0.1) : AppTheme.surfaceLight,
                                border: Border.all(color: isBlock ? AppTheme.accentPurple : Colors.grey.shade200),
                                borderRadius: const BorderRadius.only(
                                  topRight: Radius.circular(AppTheme.radiusSm),
                                  bottomRight: Radius.circular(AppTheme.radiusSm),
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                "Blok Oturum (60 Dk)",
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isBlock ? FontWeight.bold : FontWeight.normal,
                                  color: isBlock ? AppTheme.accentPurple : AppTheme.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    const Text("Etüt Konusu", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textSecondary)),
                    const SizedBox(height: 6),
                    TextField(
                      decoration: InputDecoration(
                        hintText: "Örn: Polinomlar Soru Çözümü",
                        hintStyle: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
                        filled: true,
                        fillColor: AppTheme.surfaceLight,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppTheme.radiusSm), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                      onChanged: (val) => topicText = val,
                    ),
                    const SizedBox(height: 16),

                    // Teacher Selector (Desktop Hub: Guidance counselor can assign ANY teacher)
                    const Text("Öğretmen Seçimi", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textSecondary)),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(color: AppTheme.surfaceLight, borderRadius: BorderRadius.circular(AppTheme.radiusSm)),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedTeacherId,
                          isExpanded: true,
                          style: const TextStyle(fontSize: 13, color: AppTheme.primaryDark),
                          items: _teachers.map((t) {
                            return DropdownMenuItem<String>(
                              value: t.id.toString(),
                              child: Text("${t.name} (${t.subject})"),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setDialogState(() => selectedTeacherId = val);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    const Text("Derslik Seçimi", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textSecondary)),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(color: AppTheme.surfaceLight, borderRadius: BorderRadius.circular(AppTheme.radiusSm)),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedClassroomId,
                          isExpanded: true,
                          style: const TextStyle(fontSize: 13, color: AppTheme.primaryDark),
                          items: _classrooms.map((c) {
                            return DropdownMenuItem<String>(
                              value: c.id.toString(),
                              child: Text(c.name),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setDialogState(() => selectedClassroomId = val);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    const Text("Zaman Dilimi", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textSecondary)),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(color: AppTheme.surfaceLight, borderRadius: BorderRadius.circular(AppTheme.radiusSm)),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedSlot,
                          isExpanded: true,
                          style: const TextStyle(fontSize: 13, color: AppTheme.primaryDark),
                          items: _timeSlots.map((slot) {
                            return DropdownMenuItem<String>(
                              value: slot,
                              child: Text(slot),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setDialogState(() => selectedSlot = val);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("İptal", style: TextStyle(color: AppTheme.textSecondary)),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (topicText.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Lütfen etüt konusu girin.")),
                      );
                      return;
                    }

                    setState(() {
                      _sessions.add(MockSession(
                        id: "s_new_${DateTime.now().millisecondsSinceEpoch}",
                        teacherId: selectedTeacherId,
                        topic: topicText,
                        classroomId: selectedClassroomId,
                        timeSlot: selectedSlot,
                        isBlockSession: isBlock,
                        students: selectedStudents,
                        isClassStudy: _isClassStudyToggle,
                      ));
                      _selectedStudentIds.clear();
                      _recalculateConflicts();
                    });

                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusSm)),
                  ),
                  child: const Text("Etüt Ekle"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Platform checking (Rule 1: central scheduling runs ONLY on Desktop/Web)
    if (!_isDesktopOrWeb) {
      return Scaffold(
        backgroundColor: AppTheme.surfaceLight,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: const Text("Masaüstü Özel Arayüz", style: TextStyle(color: AppTheme.primaryDark, fontWeight: FontWeight.bold)),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.desktop_windows_rounded, size: 64, color: AppTheme.textMuted),
                const SizedBox(height: 16),
                const Text(
                  "Hafta Sonu Etüt Planlayıcı",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryDark),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Bu planlama ve çakışma kontrol paneli yalnızca Masaüstü Web sürümünde Rehberlik öğretmenleri için kullanılabilir.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentBlue, foregroundColor: Colors.white),
                  child: const Text("Geri Dön"),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Wide Screen Grid Layout Integration (Rule 3C: optimized side-by-side grid)
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isWideScreen = screenWidth > 900;

    Widget bodyContent = isWideScreen
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left Panel: Student Selection
              Expanded(
                flex: 3,
                child: Card(
                  margin: const EdgeInsets.all(12),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    side: BorderSide(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    children: [
                      _buildSelectionHeader(),
                      const Divider(height: 1),
                      _buildTabsRow(),
                      Expanded(
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            _buildStudentList(_students.where((s) => s.isRecommended).toList()),
                            _buildStudentList(_students.where((s) => !s.isRecommended).toList()),
                          ],
                        ),
                      ),
                      _buildSelectionFooter(),
                    ],
                  ),
                ),
              ),
              // Right Panel: Draft sessions grid
              Expanded(
                flex: 5,
                child: Column(
                  children: [
                    _buildAlertsSummary(),
                    Expanded(child: _buildSessionsTimelineGrid()),
                    _buildSaveFooter(),
                  ],
                ),
              ),
            ],
          )
        : Column(
            children: [
              _buildSelectionHeader(),
              _buildTabsRow(),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildStudentList(_students.where((s) => s.isRecommended).toList()),
                    _buildStudentList(_students.where((s) => !s.isRecommended).toList()),
                  ],
                ),
              ),
              _buildSelectionFooter(),
            ],
          );

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: AppTheme.primaryDark),
        title: const Row(
          children: [
            Icon(Icons.desktop_windows_rounded, color: AppTheme.accentBlue),
            SizedBox(width: 10),
            Text(
              "Rehberlik Etüt Planlama Merkezi (Desktop)",
              style: TextStyle(color: AppTheme.primaryDark, fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
        actions: [
          // Phase Mode simulation toggle
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: _isOverrideMode ? AppTheme.accentPurple.withOpacity(0.12) : AppTheme.accentCyan.withOpacity(0.12),
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                border: Border.all(color: _isOverrideMode ? AppTheme.accentPurple : AppTheme.accentCyan, width: 1),
              ),
              child: InkWell(
                onTap: () {
                  setState(() {
                    _isOverrideMode = !_isOverrideMode;
                    _recalculateConflicts();
                  });
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _isOverrideMode ? Icons.admin_panel_settings_rounded : Icons.edit_calendar_rounded,
                      color: _isOverrideMode ? AppTheme.accentPurple : AppTheme.accentCyan,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _isOverrideMode ? "Yönetici Modu" : "Veri Toplama",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _isOverrideMode ? AppTheme.accentPurple : AppTheme.accentCyan,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.swap_horiz_rounded, size: 14, color: Colors.grey),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
      body: Column(
        children: [
          _buildTimelineBanner(),
          Expanded(child: bodyContent),
        ],
      ),
    );
  }

  // --- SUB-WIDGETS ---
  Widget _buildTimelineBanner() {
    final bool isWednesdayLocked = _isOverrideMode;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isWednesdayLocked ? const Color(0xFFFFF7ED) : const Color(0xFFEFF6FF),
        border: Border(
          bottom: BorderSide(
            color: isWednesdayLocked ? const Color(0xFFFFEDD5) : const Color(0xFFDBEAFE),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isWednesdayLocked ? Icons.lock_clock_rounded : Icons.pending_actions_rounded,
            color: isWednesdayLocked ? AppTheme.accentOrange : AppTheme.accentBlue,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isWednesdayLocked
                      ? "Veri Girişi Kilitlendi (Çarşamba Akşamı Sınırı)"
                      : "Veri Toplama Aşaması Açık",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: isWednesdayLocked ? const Color(0xFFC2410C) : const Color(0xFF1E40AF),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isWednesdayLocked
                      ? "Müdür ve Rehberlik etüt geçersiz kılma modundadır. Tüm dersler üzerinde değişiklik yapabilir, çakışmaları kontrol edebilirsiniz."
                      : "Sistem, sınav sonuçları düşük öğrencileri etüt için önerir. Çarşamba akşamına kadar veri toplama devam eder.",
                  style: TextStyle(
                    fontSize: 11,
                    color: isWednesdayLocked ? const Color(0xFFEA580C).withOpacity(0.8) : const Color(0xFF2563EB).withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectionHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "${_selectedStudentIds.length} Öğrenci Seçildi",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.primaryDark),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    _buildGroupToggleOption("Mini Grup (Max 4)", !_isClassStudyToggle),
                    _buildGroupToggleOption("Sınıf Etüdü", _isClassStudyToggle),
                  ],
                ),
              ),
            ],
          ),
          if (!_isClassStudyToggle && _selectedStudentIds.length > 4) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.amber.shade200),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: AppTheme.warning, size: 16),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Dikkat: Mini gruplar en fazla 3-4 kişi olmalıdır. Daha fazla öğrenci için Sınıf Etüdü seçeneğini kullanabilirsiniz.",
                      style: TextStyle(fontSize: 11, color: Colors.amber, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGroupToggleOption(String label, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _isClassStudyToggle = label == "Sınıf Etüdü";
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  )
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? AppTheme.accentBlue : AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildTabsRow() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        indicatorColor: AppTheme.accentBlue,
        labelColor: AppTheme.accentBlue,
        unselectedLabelColor: AppTheme.textSecondary,
        labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        tabs: const [
          Tab(text: "Sistem Önerileri"),
          Tab(text: "Talepler"),
        ],
      ),
    );
  }

  Widget _buildStudentList(List<MockStudent> list) {
    return ListView.builder(
      itemCount: list.length,
      padding: const EdgeInsets.all(12),
      itemBuilder: (context, index) {
        final student = list[index];
        final isSelected = _selectedStudentIds.contains(student.id);

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4),
          elevation: 0,
          color: isSelected ? AppTheme.accentBlue.withOpacity(0.04) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            side: BorderSide(
              color: isSelected ? AppTheme.accentBlue.withOpacity(0.5) : Colors.grey.shade100,
              width: 1,
            ),
          ),
          child: CheckboxListTile(
            value: isSelected,
            activeColor: AppTheme.accentBlue,
            onChanged: (val) {
              setState(() {
                if (val == true) {
                  _selectedStudentIds.add(student.id);
                } else {
                  _selectedStudentIds.remove(student.id);
                }
              });
            },
            title: Row(
              children: [
                Text(
                  student.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.primaryDark),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: student.examScore < 60 ? Colors.red.shade50 : Colors.green.shade50,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    "Puan: ${student.examScore}",
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: student.examScore < 60 ? Colors.red.shade700 : Colors.green.shade700,
                    ),
                  ),
                ),
              ],
            ),
            subtitle: Text(
              student.reason,
              style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSelectionFooter() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: Text(
              _selectedStudentIds.isEmpty
                  ? "Seçim yapın"
                  : "${_selectedStudentIds.length} öğrenci seçildi.",
              style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.bold),
            ),
          ),
          ElevatedButton(
            onPressed: _selectedStudentIds.isEmpty ? null : _createNewSessionDialog,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusSm)),
            ),
            child: const Text("Etüt Ekle", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertsSummary() {
    if (_hasHardConflict) {
      return Container(
        color: Colors.red.shade50,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        margin: const EdgeInsets.all(12),
        child: const Row(
          children: [
            Icon(Icons.error_outline_rounded, color: Colors.red, size: 20),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                "Sistemde Çakışma Tespit Edildi: Kırmızı çerçeveli kartları düzenleyin. Çakışma varken kayıt yapılamaz.",
                style: TextStyle(color: Colors.red, fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      );
    } else if (_softWarnings.isNotEmpty) {
      return Container(
        color: Colors.amber.shade50,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        margin: const EdgeInsets.all(12),
        child: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: AppTheme.warning, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                "Uyarı: ${_softWarnings.length} etütte uyarı mevcut (seviye uyuşmazlığı veya öğretmen süre sınırı aşımı).",
                style: TextStyle(color: Colors.amber.shade900, fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildSessionsTimelineGrid() {
    return ListView.builder(
      itemCount: _timeSlots.length,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      itemBuilder: (context, index) {
        final slot = _timeSlots[index];
        final slotSessions = _sessions.where((s) => s.timeSlot == slot).toList();
        final bool isSundayStart = index > 0 && _timeSlots[index].startsWith("Paz") && _timeSlots[index - 1].startsWith("Cts");

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (index == 0) ...[
              _buildDayHeader("CUMARTESİ PLANLAMA"),
              const SizedBox(height: 6),
            ] else if (isSundayStart) ...[
              const SizedBox(height: 20),
              _buildDayHeader("PAZAR PLANLAMA"),
              const SizedBox(height: 6),
            ],

            Padding(
              padding: const EdgeInsets.only(left: 4, top: 12, bottom: 6),
              child: Row(
                children: [
                  const Icon(Icons.access_time_rounded, size: 14, color: AppTheme.textSecondary),
                  const SizedBox(width: 6),
                  Text(
                    slot.substring(4),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.primaryLight),
                  ),
                  const Spacer(),
                  const Text("10 dk Mola", style: TextStyle(fontSize: 10, fontStyle: FontStyle.italic, color: AppTheme.textMuted)),
                ],
              ),
            ),

            if (slotSessions.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.5),
                  border: Border.all(color: Colors.grey.shade200),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
                alignment: Alignment.center,
                child: const Text("Planlı etüt yok", style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
              )
            else
              ...slotSessions.map((session) => _buildOverrideCard(session)),
          ],
        );
      },
    );
  }

  Widget _buildDayHeader(String label) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.primaryDark,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1.1),
      ),
    );
  }

  Widget _buildOverrideCard(MockSession session) {
    final hasHard = _hardConflicts.containsKey(session.id);
    final hasSoft = _softWarnings.containsKey(session.id);

    Color borderCol = Colors.grey.shade200;
    Color bgCol = Colors.white;

    if (hasHard) {
      borderCol = Colors.red.shade400;
      bgCol = Colors.red.shade50.withOpacity(0.3);
    } else if (hasSoft) {
      borderCol = Colors.amber.shade400;
      bgCol = Colors.amber.shade50.withOpacity(0.2);
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      elevation: 0,
      color: bgCol,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        side: BorderSide(color: borderCol, width: hasHard || hasSoft ? 2.0 : 1.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: session.isClassStudy ? AppTheme.accentPurple.withOpacity(0.12) : AppTheme.accentCyan.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    session.isClassStudy ? "Sınıf Etüdü" : "Mini Grup",
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: session.isClassStudy ? AppTheme.accentPurple : AppTheme.accentCyan,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: session.isBlockSession ? Colors.indigo.shade50 : Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    session.isBlockSession ? "60 dk (Blok)" : "30 dk (Tek)",
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: session.isBlockSession ? Colors.indigo : Colors.blue,
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 18),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () {
                    setState(() {
                      _sessions.removeWhere((s) => s.id == session.id);
                      _recalculateConflicts();
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(session.topic, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.primaryDark)),
            const SizedBox(height: 10),

            Row(
              children: [
                // Teacher selector
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Öğretmen", style: TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: AppTheme.surfaceLight, borderRadius: BorderRadius.circular(6)),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: session.teacherId,
                            isDense: true,
                            style: const TextStyle(fontSize: 12, color: AppTheme.primaryDark),
                            items: _teachers.map((t) {
                              return DropdownMenuItem<String>(
                                value: t.id.toString(),
                                child: Text(t.name),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  session.teacherId = val;
                                  _recalculateConflicts();
                                });
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Classroom selector
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Derslik", style: TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: AppTheme.surfaceLight, borderRadius: BorderRadius.circular(6)),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: session.classroomId,
                            isDense: true,
                            style: const TextStyle(fontSize: 12, color: AppTheme.primaryDark),
                            items: _classrooms.map((c) {
                              return DropdownMenuItem<String>(
                                value: c.id.toString(),
                                child: Text(c.name),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  session.classroomId = val;
                                  _recalculateConflicts();
                                });
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Time slot selector
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Saat Dilimi", style: TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: AppTheme.surfaceLight, borderRadius: BorderRadius.circular(6)),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: session.timeSlot,
                            isDense: true,
                            style: const TextStyle(fontSize: 12, color: AppTheme.primaryDark),
                            items: _timeSlots.map((ts) {
                              return DropdownMenuItem<String>(
                                value: ts,
                                child: Text(ts.substring(4)),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  session.timeSlot = val;
                                  _recalculateConflicts();
                                });
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            const Text("Katılacak Öğrenciler", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppTheme.textSecondary)),
            const SizedBox(height: 4),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: AppTheme.surfaceLight, borderRadius: BorderRadius.circular(6)),
              child: Wrap(
                spacing: 6,
                runSpacing: 4,
                children: session.students.map((student) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.grey.shade200),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      "${student.name} (Puan: ${student.examScore})",
                      style: const TextStyle(fontSize: 10, color: AppTheme.primaryDark, fontWeight: FontWeight.w500),
                    ),
                  );
                }).toList(),
              ),
            ),

            if (hasHard) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.red.shade200)),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline_rounded, color: Colors.red, size: 16),
                    const SizedBox(width: 8),
                    Expanded(child: Text(_hardConflicts[session.id]!, style: const TextStyle(color: Colors.red, fontSize: 11, fontWeight: FontWeight.bold))),
                  ],
                ),
              ),
            ] else if (hasSoft) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.amber.shade200)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: AppTheme.warning, size: 16),
                    const SizedBox(width: 8),
                    Expanded(child: Text(_softWarnings[session.id]!, style: TextStyle(color: Colors.amber.shade900, fontSize: 11, fontWeight: FontWeight.w500))),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSaveFooter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("${_sessions.length} Toplam Etüt", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.primaryDark)),
                  Text(
                    _hasHardConflict
                        ? "Çakışma Giderilmelidir"
                        : (_softWarnings.isNotEmpty ? "Seviye/Limit Uyarıları Var" : "Tüm Etütler Kararlı"),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: _hasHardConflict ? Colors.red : (_softWarnings.isNotEmpty ? AppTheme.accentOrange : Colors.green),
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: _hasHardConflict ? null : _saveDraftSchedule,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentBlue,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey.shade200,
                disabledForegroundColor: Colors.grey.shade400,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusSm)),
                elevation: 0,
              ),
              child: const Text("Planı Kaydet ve Yayınla", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
