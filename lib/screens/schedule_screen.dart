import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'create_program_screen.dart';
import 'pomodoro_screen.dart';
import '../providers/auth_provider.dart';

import '../models/study_schedule_model.dart';
import '../services/study_program_service.dart';
import '../theme/app_theme.dart';
import '../models/subject_model.dart';
import '../services/subject_service.dart';
import '../providers/pomodoro_provider.dart';
import '../models/pomodoro_models.dart';

class ScheduleScreen extends StatefulWidget {
  final List<StudySchedule>? initialSchedule;

  const ScheduleScreen({
    super.key, 
    this.initialSchedule,
  });

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> with SingleTickerProviderStateMixin {
  List<StudySchedule> schedule = [];
  List<Subject> allSubjects = [];
  bool hasProgram = false;
  int selectedDayIndex = DateTime.now().weekday - 1;
  late AnimationController _animationController;
  final SubjectService _subjectService = SubjectService();

  final List<String> weekDays = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
  final List<String> weekDaysFull = ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animationController.forward();
    
    _loadSchedule();
    _loadSubjects();
  }

  Future<void> _loadSubjects() async {
    try {
      final subjects = await _subjectService.getSubjects();
      if (mounted) {
        setState(() {
          allSubjects = subjects;
        });
      }
    } catch (e) {
      print("Dersler yüklenirken hata: $e");
    }
  }

  Future<void> _loadSchedule() async {
    try {
      if (widget.initialSchedule != null && widget.initialSchedule!.isNotEmpty) {
        if (mounted) {
          setState(() {
            schedule = widget.initialSchedule!;
            hasProgram = true;
            isLoading = false;
          });
        }
        return;
      }

      final service = StudyProgramService();
      final data = await service.getActiveSchedule();
      
      if (mounted) {
        setState(() {
          schedule = data;
          hasProgram = data.isNotEmpty;
          isLoading = false;
        });
      }
    } catch (e) {
      print("ScheduleScreen load error: $e");
      if (mounted) {
        setState(() {
          isLoading = false;
          hasProgram = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (!hasProgram) {
      return _buildNoProgramScreen(context);
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          _buildModernHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Haftalık takvim
                  _buildWeekCalendar(),
                  const SizedBox(height: 20),
                  
                  // İstatistik kartları
                  _buildStatsRow(),
                  const SizedBox(height: 24),
                  
                  // Bugünün programı
                  _buildTodayScheduleSection(),
                  const SizedBox(height: 24),
                  
                  // Hızlı eylemler
                  _buildQuickActions(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernHeader() {
    final now = DateTime.now();
    final dayName = weekDaysFull[selectedDayIndex];
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 48, 20, 24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1CB0F6), Color(0xFF2196F3)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1CB0F6).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dayName,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${now.day} ${_getMonthName(now.month)} ${now.year}',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withOpacity(0.9),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // Circular progress
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 70,
                    height: 70,
                    child: CircularProgressIndicator(
                      value: 0.6,
                      strokeWidth: 6,
                      backgroundColor: Colors.white.withOpacity(0.3),
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  Column(
                    children: [
                      const Text(
                        '60%',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Tamamlandı',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeekCalendar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(7, (index) {
          final isSelected = index == selectedDayIndex;
          final isToday = index == DateTime.now().weekday - 1;
          
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedDayIndex = index;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 2),
                height: 64,
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? const LinearGradient(
                          colors: [Color(0xFF1CB0F6), Color(0xFF2196F3)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  color: isSelected ? null : (isToday ? const Color(0xFF1CB0F6).withOpacity(0.1) : Colors.transparent),
                  borderRadius: BorderRadius.circular(16),
                  border: isToday && !isSelected
                      ? Border.all(color: const Color(0xFF1CB0F6), width: 2)
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      weekDays[index],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? Colors.white : (isToday ? const Color(0xFF1CB0F6) : Colors.grey),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${index + 13}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : (isToday ? const Color(0xFF1CB0F6) : Colors.black),
                      ),
                    ),
                    if (isToday)
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.white : const Color(0xFF1CB0F6),
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.assignment_turned_in_rounded,
            label: 'Tamamlanan',
            value: '3/5',
            color: const Color(0xFF58CC02),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            icon: Icons.access_time_rounded,
            label: 'Toplam Süre',
            value: '180 dk',
            color: const Color(0xFFFF9600),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            icon: Icons.local_fire_department_rounded,
            label: 'Streak',
            value: '7 gün',
            color: const Color(0xFFFF6B35),
          ),
        ),
      ],
    );
  }

  Widget _buildTodayScheduleSection() {
    // Selected day index is 0-6 (Mon-Sun)
    // StudySchedule dayOfWeek might differ, let's assume 0=Mon or check backend
    // Backend: 0=Pazar means Sunday? 
    // Wait, backend DTO says: 0=Pazar, 1=Pazartesi.
    // Flutter DateTime.weekday: 1=Mon, 7=Sun.
    // My selectedDayIndex initialization: DateTime.now().weekday - 1 (0=Mon, 6=Sun)
    
    // We need to map selectedDayIndex (0=Mon) to backend DayOfWeek.
    // If Backend 0=Sun, 1=Mon...
    // then BackendDay = (selectedDayIndex + 1) % 7
    
    final backendDay = (selectedDayIndex + 1) % 7;
    final dailyLessons = schedule.where((s) => s.dayOfWeek == backendDay).toList();
    dailyLessons.sort((a, b) => a.startTime.compareTo(b.startTime));

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final isStudent = !auth.isParent && !auth.isTeacher && !auth.isSuperAdmin;

    final List<Map<String, dynamic>> weekendEtuts = [];
    if (isStudent) {
      if (selectedDayIndex == 5) { // Cumartesi
        weekendEtuts.add({
          'time': '09:00 - 09:30',
          'title': 'Hafta Sonu Etüdü',
          'subtitle': 'Trigonometri Giriş • Sınıf 101\nÖğretmen: Ahmet Yılmaz',
          'duration': '30 dk',
          'color': const Color(0xFF7C3AED),
          'icon': Icons.school_rounded,
        });
      } else if (selectedDayIndex == 6) { // Pazar
        weekendEtuts.add({
          'time': '11:00 - 11:30',
          'title': 'Hafta Sonu Etüdü',
          'subtitle': 'Logaritma Özellikleri • Sınıf 102\nÖğretmen: Ahmet Yılmaz',
          'duration': '30 dk',
          'color': const Color(0xFF7C3AED),
          'icon': Icons.school_rounded,
        });
      }
    }

    final bool noLessons = dailyLessons.isEmpty && weekendEtuts.isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Günün Programı',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0A2342),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF1CB0F6).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${dailyLessons.length + weekendEtuts.length} görev',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1CB0F6),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (noLessons)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: const Center(
              child: Text(
                'Bu gün için planlanmış ders yok.',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          )
        else
          ...dailyLessons.asMap().entries.map((entry) {
            final index = entry.key;
            final lesson = entry.value;
            final color = _hexToColor(lesson.subjectColorHex ?? '#2196F3');
            return Column(
              children: [
                _ModernLessonCard(
                  time: lesson.startTime,
                  title: lesson.subjectName,
                  subtitle: lesson.topic ?? lesson.subjectShortName,
                  duration: '${lesson.durationMinutes} dk',
                  isCompleted: false, // TODO: Add functionality to mark as complete
                  isNext: index == 0,
                  color: color,
                  icon: _getSubjectIcon(lesson.subjectName),
                  onTap: () async {
                    final pomodoroProvider =
                        Provider.of<PomodoroProvider>(context, listen: false);

                    // If there's already an active/paused session, just resume it
                    if (pomodoroProvider.hasActiveOrPausedSession) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const PomodoroScreen(),
                        ),
                      );
                      return;
                    }

                    final session = await pomodoroProvider.startPomodoro(
                      StartPomodoroRequest(
                        subjectId: lesson.subjectId,
                        scheduleId: lesson.id,
                        plannedDurationMinutes: lesson.durationMinutes,
                        sessionType: 'STUDY',
                        notes: lesson.topic,
                      ),
                    );

                    if (!mounted) return;
                    if (session == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            pomodoroProvider.error ?? 'Pomodoro başlatılamadı',
                          ),
                          backgroundColor: AppTheme.error,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                          ),
                        ),
                      );
                      return;
                    }

                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PomodoroScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
              ],
            );
          }),
          ...weekendEtuts.map((etut) {
            return Column(
              children: [
                _ModernLessonCard(
                  time: etut['time'],
                  title: etut['title'],
                  subtitle: etut['subtitle'],
                  duration: etut['duration'],
                  isCompleted: false,
                  isNext: false,
                  color: etut['color'],
                  icon: etut['icon'],
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text(etut['title']),
                        content: Text("${etut['subtitle']}\nSüre: ${etut['duration']}"),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Kapat")),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
              ],
            );
          }),
      ],
    );
  }

  Color _hexToColor(String hex) {
    hex = hex.replaceAll('#', '');
    if (hex.length == 6) {
      hex = 'FF$hex';
    }
    return Color(int.parse(hex, radix: 16));
  }

  IconData _getSubjectIcon(String subject) {
    switch (subject) {
      case 'Matematik': return Icons.calculate_rounded;
      case 'Türkçe': return Icons.menu_book_rounded;
      case 'Fizik': return Icons.science_rounded;
      case 'Kimya': return Icons.biotech_rounded;
      case 'Biyoloji': return Icons.nature_rounded;
      case 'Tarih': return Icons.museum_rounded;
      case 'Coğrafya': return Icons.public_rounded;
      case 'Felsefe': return Icons.psychology_rounded;
      case 'İngilizce': return Icons.language_rounded;
      case 'Edebiyat': return Icons.auto_stories_rounded;
      default: return Icons.book_rounded;
    }
  }

  Widget _buildQuickActions() {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF58CC02), Color(0xFF4CAF50)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF58CC02).withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: () => _showAddLessonDialog(context),
        icon: const Icon(Icons.add_rounded, size: 24),
        label: const Text(
          'Seçili Güne Yeni Ders Ekle',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  void _showAddLessonDialog(BuildContext context) {
    if (allSubjects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dersler yükleniyor, lütfen bekleyin...')),
      );
      return;
    }

    Subject? selectedSubject;
    String? topic;
    TimeOfDay selectedTime = TimeOfDay(hour: DateTime.now().hour, minute: 0);
    int selectedDuration = 25; // default pomodoro
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Yeni Ders Ekle',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0A2342),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<Subject>(
                      decoration: InputDecoration(
                        labelText: 'Ders Seçimi',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      value: selectedSubject,
                      items: allSubjects.map((s) => DropdownMenuItem(
                        value: s,
                        child: Text(s.name),
                      )).toList(),
                      onChanged: (val) => setModalState(() => selectedSubject = val),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      decoration: InputDecoration(
                        labelText: 'Konu (İsteğe Bağlı)',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: const Icon(Icons.topic_rounded),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      onChanged: (val) => topic = val,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              final time = await showTimePicker(
                                context: context,
                                initialTime: selectedTime,
                              );
                              if (time != null) {
                                setModalState(() => selectedTime = time);
                              }
                            },
                            child: InputDecorator(
                              decoration: InputDecoration(
                                labelText: 'Başlangıç Saati',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                prefixIcon: const Icon(Icons.access_time_rounded),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              ),
                              child: Text(
                                '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}',
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            decoration: InputDecoration(
                              labelText: 'Süre',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                            value: selectedDuration,
                            items: const [
                              DropdownMenuItem(value: 25, child: Text('25 Dakika')),
                              DropdownMenuItem(value: 40, child: Text('40 Dakika')),
                              DropdownMenuItem(value: 60, child: Text('60 Dakika')),
                              DropdownMenuItem(value: 90, child: Text('90 Dakika')),
                            ],
                            onChanged: (val) => setModalState(() => selectedDuration = val ?? 25),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1CB0F6),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: isSaving ? null : () async {
                        if (selectedSubject == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Lütfen bir ders seçin')),
                          );
                          return;
                        }

                        setModalState(() => isSaving = true);

                        final backendDay = (selectedDayIndex + 1) % 7;
                        
                        final endDateTime = DateTime(2020, 1, 1, selectedTime.hour, selectedTime.minute)
                            .add(Duration(minutes: selectedDuration));
                            
                        final startTimeStr = '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}';
                        final endTimeStr = '${endDateTime.hour.toString().padLeft(2, '0')}:${endDateTime.minute.toString().padLeft(2, '0')}';

                        final request = CreateScheduleRequest(
                          subjectId: selectedSubject!.id,
                          dayOfWeek: backendDay,
                          startTime: startTimeStr,
                          endTime: endTimeStr,
                          topic: topic,
                        );

                        // Save lesson via pomodoro provider
                        final provider = Provider.of<PomodoroProvider>(context, listen: false);
                        final result = await provider.createSchedule(request);
                        
                        setModalState(() => isSaving = false);

                        if (result != null) {
                          if (context.mounted) {
                            Navigator.pop(context);
                            _loadSchedule(); // Refresh the list
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Ders başarıyla eklendi!')),
                            );
                          }
                        } else {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(provider.error ?? 'Ders eklenirken hata oluştu!')),
                            );
                          }
                        }
                      },
                      child: isSaving
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : const Text(
                              'Kaydet',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildNoProgramScreen(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final isStudent = !auth.isTeacher && !auth.isSuperAdmin;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 60),
              // İkon ve başlık
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1CB0F6), Color(0xFF2196F3)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1CB0F6).withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.calendar_month_rounded,
                  size: 64,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Henüz Bir Programın Yok',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0A2342),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                isStudent 
                    ? 'Rehber hocanız sizin için henüz bir çalışma programı hazırlamadı. Programınız atandığında burada görebileceksiniz.'
                    : 'Başarıya giden yolda sana özel bir çalışma programı oluşturalım. AI destekli koçunla birlikte kişiselleştirilmiş ders programını hazırla!',
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),

              if (!isStudent)
                Container(
                  width: double.infinity,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF58CC02), Color(0xFF4CAF50)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF58CC02).withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const CreateProgramScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_circle_outline_rounded,
                          size: 28,
                          color: Colors.white,
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Program Oluştur',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 32),
              
              // Özellikler listesi
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _FeatureItem(
                      icon: Icons.schedule_rounded,
                      title: 'Kişisel Zaman Planlama',
                      subtitle: 'Haftalık saatlerini belirle',
                      color: const Color(0xFF1CB0F6),
                    ),
                    const SizedBox(height: 20),
                    _FeatureItem(
                      icon: Icons.book_rounded,
                      title: 'Ders Seçimi',
                      subtitle: 'Çalışacağın dersleri seç',
                      color: const Color(0xFFFF9600),
                    ),
                    const SizedBox(height: 20),
                    _FeatureItem(
                      icon: Icons.topic_rounded,
                      title: 'Konu Odaklı',
                      subtitle: 'Her dersin konularını belirle',
                      color: const Color(0xFFCE82FF),
                    ),
                    const SizedBox(height: 20),
                    _FeatureItem(
                      icon: Icons.psychology_rounded,
                      title: 'AI Destekli',
                      subtitle: 'Yapay zeka ile optimize edilmiş program',
                      color: const Color(0xFF58CC02),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  String _getMonthName(int month) {
    const months = ['Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', 
                    'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'];
    return months[month - 1];
  }
}

// Modern İstatistik Kartı
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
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
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// Modern Ders Kartı
class _ModernLessonCard extends StatelessWidget {
  final String time;
  final String title;
  final String subtitle;
  final String duration;
  final bool isCompleted;
  final bool isNext;
  final Color color;
  final IconData icon;
  final VoidCallback? onTap;

  const _ModernLessonCard({
    required this.time,
    required this.title,
    required this.subtitle,
    required this.duration,
    required this.isCompleted,
    this.isNext = false,
    required this.color,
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
          borderRadius: BorderRadius.circular(20),
          border: isNext ? Border.all(color: color, width: 2) : null,
          boxShadow: [
            BoxShadow(
              color: isNext ? color.withOpacity(0.2) : Colors.black.withOpacity(0.05),
              blurRadius: isNext ? 15 : 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            // Sol timeline indicator
            Column(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: isCompleted
                        ? LinearGradient(
                            colors: [color, color.withOpacity(0.7)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : null,
                    color: isCompleted ? null : color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(
                        isCompleted ? Icons.check_rounded : icon,
                        color: isCompleted ? Colors.white : color,
                        size: 28,
                      ),
                      if (isNext)
                        Positioned(
                          top: 4,
                          right: 4,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFFFF6B35),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            // İçerik
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.access_time_rounded, size: 12, color: color),
                            const SizedBox(width: 4),
                            Text(
                              time,
                              style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.grey.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          duration,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: isCompleted ? Colors.grey : Colors.black,
                      decoration: isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: isCompleted ? Colors.grey : Colors.grey[600],
                      fontSize: 14,
                      decoration: isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ],
              ),
            ),
            // Sağ taraf
            if (isCompleted)
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF58CC02).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF58CC02),
                  size: 24,
                ),
              )
            else if (isNext)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withOpacity(0.8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Şimdi',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            else
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.grey[400],
                size: 16,
              ),
          ],
        ),
      ),
    );
  }
}

// Özellik öğesi widget'ı
class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _FeatureItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            icon,
            size: 24,
            color: color,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0A2342),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
