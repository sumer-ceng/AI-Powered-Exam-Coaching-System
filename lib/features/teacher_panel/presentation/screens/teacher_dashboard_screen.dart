import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/auth_provider.dart';
import '../../../../services/teacher_panel_service.dart';
import '../../../../models/panel_models.dart';
import '../../../../models/sis_models.dart';
import 'teacher_attendance_screen.dart';
import 'teacher_timetable_screen.dart';
import 'teacher_gradebook_screen.dart';

class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({super.key});

  @override
  State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen> {
  final TeacherPanelService _service = TeacherPanelService();
  
  Map<String, dynamic>? _dashboardData;
  List<Classroom> _classrooms = [];
  List<HomeworkResponse> _homeworks = [];
  List<AppointmentResponse> _appointments = [];
  List<DailyAgendaItemDto> _dailyAgenda = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final teacherId = auth.user?.teacherId ?? 1;
      final todayStr = "${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}";

      final results = await Future.wait([
        _service.getDashboard().catchError((_) => <String, dynamic>{}),
        _service.getHomeworks().catchError((_) => <HomeworkResponse>[]),
        _service.getAppointments().catchError((_) => <AppointmentResponse>[]),
        _service.getTeacherDailyAgenda(teacherId, todayStr).catchError((_) => <DailyAgendaItemDto>[]),
      ]);
      if (!mounted) return;
      setState(() {
        final dashboardMap = results[0] as Map<String, dynamic>;
        _dashboardData = dashboardMap;

        final rawClassrooms = dashboardMap['classrooms'] as List<dynamic>? ?? [];
        if (rawClassrooms.isNotEmpty) {
          _classrooms = rawClassrooms.map((item) => Classroom(
            id: item['classroomId'] ?? 0,
            name: item['name'] ?? '',
            studentCount: item['studentCount'] ?? 0,
          )).toList();
        } else {
          _classrooms = [];
        }

        _homeworks = results[1] as List<HomeworkResponse>;
        _appointments = results[2] as List<AppointmentResponse>;
        _dailyAgenda = results[3] as List<DailyAgendaItemDto>;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final String teacherName = _dashboardData?['teacherName'] ?? auth.user?.fullName ?? 'Öğretmen';

    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF1E3A8A)),
      );
    }

    if (_error != null) {
      return _buildErrorView();
    }

    final totalStudents = _dashboardData?['totalStudents'] ?? _classrooms.fold<int>(0, (sum, c) => sum + c.studentCount);
    final pendingAppointments = _dashboardData?['pendingAppointmentsCount'] ?? _appointments.where((a) => a.status == 'Pending').length;
    final activeHomeworks = _dashboardData?['activeHomeworkCount'] ?? _homeworks.where((h) => h.dueDate.isAfter(DateTime.now())).length;
    final completedHomeworkRate = (_dashboardData?['completedHomeworkRate'] ?? 0.0).toDouble();

    return RefreshIndicator(
      onRefresh: _loadDashboardData,
      color: Colors.indigoAccent,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===== Greeting Banner =====
            _buildGreetingBanner(teacherName, totalStudents, pendingAppointments),
            const SizedBox(height: 24),

            // ===== Stats Grid =====
            _buildSectionTitle(Icons.analytics_rounded, 'Genel Bakış'),
            const SizedBox(height: 12),
            _buildStatsGrid(totalStudents, activeHomeworks, pendingAppointments, completedHomeworkRate),
            const SizedBox(height: 24),

            // ===== Günlük Ajanda Timeline =====
            _buildSectionTitle(Icons.calendar_month_rounded, 'Bugünkü Birleşik Ajanda'),
            const SizedBox(height: 12),
            _buildDailyAgendaTimeline(),
            const SizedBox(height: 24),

            // ===== Recent Homeworks =====
            _buildSectionTitle(Icons.assignment_outlined, 'Son Ödevler'),
            const SizedBox(height: 12),
            _buildRecentHomeworks(),
            const SizedBox(height: 24),

            // ===== Pending Appointments =====
            _buildSectionTitle(Icons.calendar_today_rounded, 'Bekleyen Randevular'),
            const SizedBox(height: 12),
            _buildPendingAppointments(),
            const SizedBox(height: 24),

            // ===== Classrooms =====
            _buildSectionTitle(Icons.school_outlined, 'Sınıflarınız'),
            const SizedBox(height: 12),
            _buildClassroomCards(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off_rounded, color: Color(0xFF94A3B8), size: 64),
            const SizedBox(height: 16),
            const Text(
              'Veriler yüklenemedi',
              style: TextStyle(color: Color(0xFF0F172A), fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              _error ?? '',
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _loadDashboardData,
              icon: const Icon(Icons.refresh_rounded, color: Colors.white),
              label: const Text('Tekrar Dene', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGreetingBanner(String teacherName, int totalStudents, int pendingAppts) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4F46E5), Color(0xFF312E81)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.indigo.withOpacity(0.15), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Merhaba, $teacherName 👋',
            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            '${_classrooms.length} sınıf, $totalStudents öğrenci yönetiyorsunuz.',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _buildMiniBadge(Icons.people_alt_rounded, '${_classrooms.length} Sınıf'),
              const SizedBox(width: 8),
              if (pendingAppts > 0)
                _buildMiniBadge(Icons.pending_actions_rounded, '$pendingAppts Randevu Bekliyor'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniBadge(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF1E3A8A), size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(color: Color(0xFF0F172A), fontSize: 17, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildStatsGrid(int totalStudents, int activeHomeworks, int pendingAppts, double homeworkRate) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _buildStatCard('Sınıflar', '${_classrooms.length}', Icons.class_rounded, const Color(0xFF6366F1))),
            const SizedBox(width: 10),
            Expanded(child: _buildStatCard('Öğrenciler', '$totalStudents', Icons.people_rounded, const Color(0xFF0EA5E9))),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _buildStatCard('Aktif Ödev', '$activeHomeworks', Icons.assignment_rounded, const Color(0xFF10B981))),
            const SizedBox(width: 10),
            Expanded(child: _buildStatCard('Ödev Teslim', '%$homeworkRate', Icons.percent_rounded, Colors.orange)),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 10),
          Text(value, style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(color: Color(0xFF64748B), fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildRecentHomeworks() {
    if (_homeworks.isEmpty) {
      return _buildEmptyCard('Henüz ödev oluşturulmadı.', Icons.assignment_outlined);
    }
    final recentHomeworks = _homeworks.take(3).toList();
    return Column(
      children: recentHomeworks.map((hw) {
        final isOverdue = hw.dueDate.isBefore(DateTime.now());
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: (isOverdue ? Colors.red : const Color(0xFF1E3A8A)).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isOverdue ? Icons.warning_rounded : Icons.assignment_rounded,
                  color: isOverdue ? Colors.redAccent : const Color(0xFF1E3A8A),
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${hw.subject} - ${hw.topic}',
                      style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Son Teslim: ${hw.dueDate.day}.${hw.dueDate.month}.${hw.dueDate.year} | ${hw.classroomName ?? 'Bireysel'}',
                      style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPendingAppointments() {
    final pending = _appointments.where((a) => a.status == 'Pending').toList();
    if (pending.isEmpty) {
      return _buildEmptyCard('Bekleyen randevu yok.', Icons.event_available_rounded);
    }
    return Column(
      children: pending.take(3).map((appt) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.schedule_rounded, color: Colors.orange, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appt.studentName ?? 'Öğrenci #${appt.studentId}',
                      style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Talep: ${appt.requesterType} | ${appt.notes ?? 'Not yok'}',
                      style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () => _showScheduleDialog(appt),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A8A),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Onayla',
                  style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Future<void> _showScheduleDialog(AppointmentResponse appt) async {
    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
    TimeOfDay selectedStartTime = const TimeOfDay(hour: 14, minute: 0);
    TimeOfDay selectedEndTime = const TimeOfDay(hour: 15, minute: 0);
    final notesController = TextEditingController();
    final urlController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              title: const Row(
                children: [
                  Icon(Icons.event_available_rounded, color: Color(0xFF1E3A8A)),
                  const SizedBox(width: 10),
                  Text('Randevuyu Planla', style: TextStyle(color: Color(0xFF0F172A), fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Talep Eden: ${appt.studentName ?? 'Öğrenci'}',
                        style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 16),
                      
                      // Tarih Seçici
                      const Text('Randevu Tarihi', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 90)),
                          );
                          if (date != null) {
                            setDialogState(() => selectedDate = date);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${selectedDate.day}.${selectedDate.month}.${selectedDate.year}',
                                style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14),
                              ),
                              const Icon(Icons.calendar_today_rounded, color: Color(0xFF1E3A8A), size: 18),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Saat Aralığı
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Başlangıç', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                                const SizedBox(height: 6),
                                InkWell(
                                  onTap: () async {
                                    final time = await showTimePicker(
                                      context: context,
                                      initialTime: selectedStartTime,
                                    );
                                    if (time != null) {
                                      setDialogState(() => selectedStartTime = time);
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF1F5F9),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: const Color(0xFFE2E8F0)),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          selectedStartTime.format(context),
                                          style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14),
                                        ),
                                        const Icon(Icons.access_time_rounded, color: Color(0xFF1E3A8A), size: 18),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Bitiş', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                                const SizedBox(height: 6),
                                InkWell(
                                  onTap: () async {
                                    final time = await showTimePicker(
                                      context: context,
                                      initialTime: selectedEndTime,
                                    );
                                    if (time != null) {
                                      setDialogState(() => selectedEndTime = time);
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF1F5F9),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: const Color(0xFFE2E8F0)),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          selectedEndTime.format(context),
                                          style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14),
                                        ),
                                        const Icon(Icons.access_time_rounded, color: Color(0xFF1E3A8A), size: 18),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Toplantı URL
                      const Text('Toplantı Linki (İsteğe Bağlı)', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: urlController,
                        style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'https://zoom.us/j/...',
                          hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
                          filled: true,
                          fillColor: const Color(0xFFF1F5F9),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Öğretmen Notları
                      const Text('Randevu Notları', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: notesController,
                        maxLines: 3,
                        style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'Randevu ile ilgili not ekleyin...',
                          hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
                          filled: true,
                          fillColor: const Color(0xFFF1F5F9),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('İptal', style: TextStyle(color: Color(0xFF64748B))),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      final startHourStr = selectedStartTime.hour.toString().padLeft(2, '0');
                      final startMinStr = selectedStartTime.minute.toString().padLeft(2, '0');
                      final endHourStr = selectedEndTime.hour.toString().padLeft(2, '0');
                      final endMinStr = selectedEndTime.minute.toString().padLeft(2, '0');
                      
                      final startTimeFormatted = '$startHourStr:$startMinStr:00';
                      final endTimeFormatted = '$endHourStr:$endMinStr:00';

                      String? error;
                      try {
                        error = await _service.scheduleAppointment(
                          appointmentId: appt.id,
                          date: selectedDate,
                          startTime: startTimeFormatted,
                          endTime: endTimeFormatted,
                          teacherNotes: notesController.text.trim().isEmpty ? null : notesController.text.trim(),
                          meetingUrl: urlController.text.trim().isEmpty ? null : urlController.text.trim(),
                        );
                      } catch (e) {
                        error = e.toString();
                      }

                      if (context.mounted) {
                        Navigator.pop(context);
                        if (error == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Randevu başarıyla onaylandı ve planlandı.'),
                              backgroundColor: Colors.green,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                          _loadDashboardData();
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Randevu planlanırken hata oluştu: $error'),
                              backgroundColor: Colors.redAccent,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A)),
                  child: const Text('Onayla', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildClassroomCards() {
    if (_classrooms.isEmpty) {
      return _buildEmptyCard('Henüz sınıf oluşturulmadı.', Icons.class_outlined);
    }
    return Column(
      children: _classrooms.map((c) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: InkWell(
            onTap: () => _showClassroomActionSheet(c),
            borderRadius: BorderRadius.circular(15),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E3A8A).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.class_rounded, color: Color(0xFF1E3A8A), size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.name, style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 15)),
                        const SizedBox(height: 4),
                        Text(
                          '${c.studentCount} Öğrenci',
                          style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.more_vert_rounded, color: Color(0xFF94A3B8)),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildEmptyCard(String message, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF94A3B8), size: 32),
          const SizedBox(height: 8),
          Text(message, style: const TextStyle(color: Color(0xFF64748B), fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildDailyAgendaTimeline() {
    if (_dailyAgenda.isEmpty) {
      return _buildEmptyCard('Bugün için planlanmış bir ders veya etkinlik bulunmuyor.', Icons.calendar_today_rounded);
    }
    return Column(
      children: _dailyAgenda.map((item) {
        Color itemColor;
        IconData itemIcon;
        String typeLabel;

        switch (item.itemType) {
          case 'Lesson':
            itemColor = Colors.blue;
            itemIcon = Icons.school_rounded;
            typeLabel = 'Ders';
            break;
          case 'Appointment':
            itemColor = Colors.purple;
            itemIcon = Icons.people_alt_rounded;
            typeLabel = 'Görüşme';
            break;
          case 'Homework':
            itemColor = Colors.orange;
            itemIcon = Icons.assignment_rounded;
            typeLabel = 'Ödev';
            break;
          case 'StudySchedule':
            itemColor = Colors.green;
            itemIcon = Icons.menu_book_rounded;
            typeLabel = 'Etüt';
            break;
          default:
            itemColor = Colors.blueGrey;
            itemIcon = Icons.event_note_rounded;
            typeLabel = 'Ajanda';
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.01),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 6,
                  decoration: BoxDecoration(
                    color: itemColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      bottomLeft: Radius.circular(16),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: itemColor.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(itemIcon, color: itemColor, size: 18),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: itemColor.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      typeLabel,
                                      style: TextStyle(color: itemColor, fontSize: 10, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  Text(
                                    '${item.startTime} - ${item.endTime}',
                                    style: TextStyle(color: itemColor, fontWeight: FontWeight.bold, fontSize: 11),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                item.title,
                                style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              if (item.description.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  item.description,
                                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(Icons.person_outline_rounded, size: 12, color: Color(0xFF94A3B8)),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      item.relatedPersonName,
                                      style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (item.location != null && item.location!.isNotEmpty) ...[
                                    const SizedBox(width: 8),
                                    const Icon(Icons.place_outlined, size: 12, color: Color(0xFF94A3B8)),
                                    const SizedBox(width: 4),
                                    Text(
                                      item.location!,
                                      style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (item.isConflict) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.warning_amber_rounded, color: Colors.red, size: 12),
                                SizedBox(width: 4),
                                Text(
                                  'Saat Çakışması!',
                                  style: TextStyle(color: Colors.red, fontSize: 9, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  void _showClassroomActionSheet(Classroom c) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${c.name} - Sınıf Eylemleri',
                      style: const TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(ctx),
                    )
                  ],
                ),
                const Divider(),
                const SizedBox(height: 10),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFDCFCE7),
                    child: Icon(Icons.check_circle_outline_rounded, color: Colors.green),
                  ),
                  title: const Text('Yoklama Al', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('Günlük veya ders bazlı devamsızlık girin'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TeacherAttendanceScreen(initialClassroomId: c.id),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFEFF6FF),
                    child: Icon(Icons.calendar_month_rounded, color: Color(0xFF1E3A8A)),
                  ),
                  title: const Text('Ders Programı Düzenle', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('Haftalık ders saatleri ve konumlarını belirleyin'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TeacherTimetableScreen(initialClassroomId: c.id),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFFEE2E2),
                    child: Icon(Icons.edit_note_rounded, color: Colors.red),
                  ),
                  title: const Text('Not Defteri / Gradebook', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('Resmi sınav oluşturup not veya karne geri bildirimi girin'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TeacherGradebookScreen(initialClassroomId: c.id),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

}
