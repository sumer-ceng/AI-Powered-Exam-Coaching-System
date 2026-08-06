import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/auth_provider.dart';
import '../../../../services/teacher_panel_service.dart';
import '../../../../models/panel_models.dart';
import '../../../../models/sis_models.dart';

class TeacherAttendanceScreen extends StatefulWidget {
  final int? initialClassroomId;
  final DateTime? initialDate;
  final int? initialPeriod;
  const TeacherAttendanceScreen({
    super.key,
    this.initialClassroomId,
    this.initialDate,
    this.initialPeriod,
  });

  @override
  State<TeacherAttendanceScreen> createState() => _TeacherAttendanceScreenState();
}

class _TeacherAttendanceScreenState extends State<TeacherAttendanceScreen> {
  final TeacherPanelService _service = TeacherPanelService();

  List<Classroom> _classrooms = [];
  int? _selectedClassroomId;
  List<AttendanceRecordDto> _students = [];
  bool _isLoading = true;
  bool _loadingStudents = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  // Parameters
  DateTime _selectedDate = DateTime.now();
  int _selectedPeriod = 0; // 0 = Tam Gün Yoklaması, 1..10 = Ders Saati Yoklaması

  // Attendance state: studentId -> status ("Present", "Absent", "Late", "Excused")
  final Map<int, String> _attendanceMap = {};
  final Map<int, String> _excuseReasonMap = {};
  final Map<int, String> _notesMap = {};

  @override
  void initState() {
    super.initState();
    _selectedClassroomId = widget.initialClassroomId;
    if (widget.initialDate != null) {
      _selectedDate = widget.initialDate!;
    }
    if (widget.initialPeriod != null) {
      _selectedPeriod = widget.initialPeriod!;
    }
    _loadClassrooms();
  }

  Future<void> _loadClassrooms() async {
    setState(() { _isLoading = true; });
    try {
      final classrooms = await _service.getClassrooms();
      if (!mounted) return;
      setState(() {
        _classrooms = classrooms;
        _isLoading = false;
        if (_classrooms.isNotEmpty && _selectedClassroomId == null) {
          _selectedClassroomId = _classrooms.first.id;
          _loadStudents(_selectedClassroomId!);
        } else if (_selectedClassroomId != null) {
          _loadStudents(_selectedClassroomId!);
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _isLoading = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sınıflar yüklenemedi: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _loadStudents(int classroomId) async {
    setState(() {
      _loadingStudents = true;
      _errorMessage = null;
      _students = [];
    });
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final isTeacher = auth.isTeacher;
      final teacherId = auth.user?.teacherId;

      if (isTeacher && teacherId != null) {
        final slots = await _service.getWeeklyTimetable(classroomId);
        final weekday = _selectedDate.weekday;
        
        bool hasLesson = false;
        if (_selectedPeriod > 0) {
          hasLesson = slots.any((s) => 
            s.dayOfWeek == weekday && 
            s.periodNumber == _selectedPeriod && 
            s.teacherId == teacherId
          );
        } else {
          hasLesson = slots.any((s) => 
            s.dayOfWeek == weekday && 
            s.teacherId == teacherId
          );
        }

        if (!hasLesson) {
          if (!mounted) return;
          setState(() {
            _students = [];
            _loadingStudents = false;
            _errorMessage = _selectedPeriod > 0
                ? "Bu ders saatinde bu sınıfta atanmış bir dersiniz bulunmamaktadır. Yoklama alamazsınız."
                : "Bugün bu sınıfta atanmış herhangi bir dersiniz bulunmamaktadır. Yoklama alamazsınız.";
          });
          return;
        }
      }

      final isoDateStr = "${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}T00:00:00Z";
      final attendanceRecords = await _service.getClassroomAttendance(classroomId, isoDateStr, _selectedPeriod);
      
      if (!mounted) return;
      setState(() {
        _students = attendanceRecords;
        _loadingStudents = false;
        _errorMessage = null;
        
        _attendanceMap.clear();
        _excuseReasonMap.clear();
        _notesMap.clear();

        for (var r in _students) {
          _attendanceMap[r.studentId] = r.status;
          if (r.isExcused) {
            _excuseReasonMap[r.studentId] = r.excusedReason ?? 'Okul İzni';
          }
          if (r.note != null && r.note!.isNotEmpty) {
            _notesMap[r.studentId] = r.note!;
          }
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _students = [];
        _loadingStudents = false;
        _errorMessage = 'Öğrenciler yüklenemedi: $e';
      });
    }
  }

  void _setStatus(int studentId, String status) {
    setState(() {
      _attendanceMap[studentId] = status;
      // Reset excuse reason if not excused
      if (status != 'Excused') {
        _excuseReasonMap.remove(studentId);
      } else {
        // If set to excused, default reason if empty
        _excuseReasonMap[studentId] = _excuseReasonMap[studentId] ?? 'Okul İzni';
      }
    });
  }

  void _showExcuseDetailsDialog(int studentId, String studentName) {
    final reasonController = TextEditingController(text: _excuseReasonMap[studentId] ?? '');
    final noteController = TextEditingController(text: _notesMap[studentId] ?? '');
    bool isExcused = _attendanceMap[studentId] == 'Excused';

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              title: Row(
                children: [
                  const Icon(Icons.edit_note_rounded, color: Color(0xFF1E3A8A)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '$studentName - Detay',
                      style: const TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Mazeretli mi switch
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Mazeretli / İzinli mi?',
                          style: TextStyle(color: Color(0xFF475569), fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                        Switch(
                          value: isExcused,
                          activeColor: const Color(0xFF1E3A8A),
                          onChanged: (val) {
                            setModalState(() {
                              isExcused = val;
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    
                    if (isExcused) ...[
                      const Text('Mazeret Sebebi', style: TextStyle(color: Color(0xFF64748B), fontSize: 12, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: ['Sağlık Raporu', 'Okul İzni', 'Revir', 'Veli İzinli', 'Diğer'].contains(reasonController.text) 
                            ? reasonController.text 
                            : 'Okul İzni',
                        dropdownColor: Colors.white,
                        style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: const Color(0xFFF1F5F9),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'Sağlık Raporu', child: Text('Sağlık Raporu')),
                          DropdownMenuItem(value: 'Okul İzni', child: Text('Okul İzni')),
                          DropdownMenuItem(value: 'Revir', child: Text('Revir')),
                          DropdownMenuItem(value: 'Veli İzinli', child: Text('Veli İzinli')),
                          DropdownMenuItem(value: 'Diğer', child: Text('Diğer')),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            reasonController.text = val;
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                    ],

                    const Text('Öğretmen Notu', style: TextStyle(color: Color(0xFF64748B), fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: noteController,
                      maxLines: 3,
                      style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Yoklama ile ilgili eklemek istediğiniz not...',
                        hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                        filled: true,
                        fillColor: const Color(0xFFF1F5F9),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Vazgeç', style: TextStyle(color: Color(0xFF64748B))),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      if (isExcused) {
                        _attendanceMap[studentId] = 'Excused';
                        _excuseReasonMap[studentId] = reasonController.text;
                      } else {
                        // If it was Excused and user disabled it, reset to Present (or leave if it was another status)
                        if (_attendanceMap[studentId] == 'Excused') {
                          _attendanceMap[studentId] = 'Present';
                        }
                        _excuseReasonMap.remove(studentId);
                      }
                      
                      if (noteController.text.trim().isNotEmpty) {
                        _notesMap[studentId] = noteController.text.trim();
                      } else {
                        _notesMap.remove(studentId);
                      }
                    });
                    Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A)),
                  child: const Text('Kaydet', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _submitAttendance() async {
    if (_selectedClassroomId == null) return;
    
    setState(() { _isSubmitting = true; });

    final isoDateStr = "${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}T00:00:00Z";

    final studentItems = _students.map((s) {
      final status = _attendanceMap[s.studentId] ?? 'Present';
      return TakeAttendanceStudentItem(
        studentId: s.studentId,
        status: status,
        isExcused: status == 'Excused',
        excusedReason: status == 'Excused' ? (_excuseReasonMap[s.studentId] ?? 'Okul İzni') : null,
        note: _notesMap[s.studentId],
      );
    }).toList();

    final request = TakeAttendanceRequestDto(
      classroomId: _selectedClassroomId!,
      date: isoDateStr,
      periodNumber: _selectedPeriod,
      students: studentItems,
    );

    try {
      final success = await _service.takeAttendance(request);
      if (!mounted) return;
      setState(() { _isSubmitting = false; });
      
      if (success) {
        final geldi = _students.where((s) => _attendanceMap[s.studentId] == 'Present').length;
        final gelmedi = _students.where((s) => _attendanceMap[s.studentId] == 'Absent').length;
        final gec = _students.where((s) => _attendanceMap[s.studentId] == 'Late').length;
        final izinli = _students.where((s) => _attendanceMap[s.studentId] == 'Excused').length;
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Yoklama başarıyla kaydedildi! ✅ $geldi Geldi, ❌ $gelmedi Gelmedi, ⏰ $gec Geç, 🔵 $izinli İzinli'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Yoklama kaydedilirken bir hata oluştu.'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() { _isSubmitting = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Hata: $e'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF8FAFC),
        body: Center(child: CircularProgressIndicator(color: Color(0xFF1E3A8A))),
      );
    }

    final dateLabel = "${_selectedDate.day.toString().padLeft(2, '0')}.${_selectedDate.month.toString().padLeft(2, '0')}.${_selectedDate.year}";

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Yoklama İşlemleri', style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 16)),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Classroom chips
            if (_classrooms.isNotEmpty)
              SizedBox(
                height: 42,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _classrooms.length,
                  itemBuilder: (context, idx) {
                    final c = _classrooms[idx];
                    final isSelected = c.id == _selectedClassroomId;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(
                          c.name,
                          style: TextStyle(
                            color: isSelected ? const Color(0xFF1E3A8A) : const Color(0xFF64748B),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: const Color(0xFFEFF6FF),
                        backgroundColor: Colors.white,
                        side: BorderSide(color: isSelected ? const Color(0xFF1E3A8A) : const Color(0xFFE2E8F0)),
                        onSelected: (val) {
                          if (val) {
                            setState(() { _selectedClassroomId = c.id; });
                            _loadStudents(c.id);
                          }
                        },
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 16),

            // Date & Period selectors
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  // Date Picker
                  Expanded(
                    child: InkWell(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime.now().subtract(const Duration(days: 30)),
                          lastDate: DateTime.now().add(const Duration(days: 7)),
                        );
                        if (date != null) {
                          setState(() { _selectedDate = date; });
                          if (_selectedClassroomId != null) {
                            _loadStudents(_selectedClassroomId!);
                          }
                        }
                      },
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_month_rounded, color: Color(0xFF1E3A8A), size: 20),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Yoklama Tarihi', style: TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 2),
                              Text(dateLabel, style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(height: 30, width: 1, color: const Color(0xFFE2E8F0)),
                  const SizedBox(width: 12),
                  // Period Selector
                  Expanded(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButtonFormField<int>(
                        value: _selectedPeriod,
                        dropdownColor: Colors.white,
                        style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13, fontWeight: FontWeight.bold),
                        decoration: const InputDecoration(
                          contentPadding: EdgeInsets.zero,
                          labelText: 'Ders Periyodu',
                          labelStyle: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.bold),
                          border: InputBorder.none,
                        ),
                        items: List.generate(11, (index) {
                          return DropdownMenuItem(
                            value: index,
                            child: Text(
                              index == 0 ? 'Tam Gün Yoklaması' : '$index. Ders Saati',
                              style: const TextStyle(fontSize: 13),
                            ),
                          );
                        }),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() { _selectedPeriod = val; });
                            if (_selectedClassroomId != null) {
                              _loadStudents(_selectedClassroomId!);
                            }
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Summary badge
            if (_students.isNotEmpty)
              _buildAttendanceSummary(),
            const SizedBox(height: 12),

            // Student Attendance List
            Expanded(
              child: _loadingStudents
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF1E3A8A)))
                  : _errorMessage != null
                      ? Center(
                          child: Container(
                            margin: const EdgeInsets.all(16),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF2F2),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFFCA5A5)),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.info_outline_rounded, color: Color(0xFFDC2626), size: 48),
                                const SizedBox(height: 12),
                                Text(
                                  _errorMessage!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Color(0xFF991B1B),
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : _students.isEmpty
                          ? const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.person_off_rounded, color: Color(0xFF94A3B8), size: 48),
                                  SizedBox(height: 8),
                                  Text('Bu sınıfta öğrenci yok.', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
                                ],
                              ),
                            )
                          : Container(
                              padding: const EdgeInsets.all(12),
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
                              child: ListView.separated(
                                itemCount: _students.length,
                                separatorBuilder: (_, __) => const Divider(color: Color(0xFFE2E8F0), height: 1),
                                itemBuilder: (context, idx) {
                                  final s = _students[idx];
                                  final status = _attendanceMap[s.studentId] ?? 'Present';
                                  final hasNote = _notesMap.containsKey(s.studentId) || _excuseReasonMap.containsKey(s.studentId);
                                  final fullName = "${s.studentName} ${s.studentSurname}".trim();

                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 4),
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          backgroundColor: const Color(0xFFEFF6FF),
                                          radius: 20,
                                          child: Text(
                                            fullName.isNotEmpty ? fullName[0].toUpperCase() : '?',
                                            style: const TextStyle(color: Color(0xFF1E3A8A), fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                fullName,
                                                style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 14),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                'Öğrenci ID: ${s.studentId}',
                                                style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                                              ),
                                            ],
                                          ),
                                        ),
                                        // Attendance Quick buttons: Present (P), Absent (A), Late (L)
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            _buildStatusButton(s.studentId, 'Present', 'Geldi', Colors.green),
                                            const SizedBox(width: 4),
                                            _buildStatusButton(s.studentId, 'Absent', 'Yok', Colors.red),
                                            const SizedBox(width: 4),
                                            _buildStatusButton(s.studentId, 'Late', 'Geç', Colors.orange),
                                          ],
                                        ),
                                        const SizedBox(width: 6),
                                        // Custom Note / Excuse Button
                                        IconButton(
                                          icon: Icon(
                                            hasNote ? Icons.note_rounded : Icons.note_add_outlined, 
                                            color: status == 'Excused' 
                                                ? Colors.blueAccent 
                                                : hasNote ? Colors.teal : const Color(0xFF94A3B8),
                                            size: 20,
                                          ),
                                          onPressed: () => _showExcuseDetailsDialog(s.studentId, fullName),
                                          tooltip: 'Mazeret veya Not Ekle',
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
            ),
            const SizedBox(height: 16),

            // Submit button
            if (_students.isNotEmpty && _errorMessage == null)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _submitAttendance,
                  icon: _isSubmitting 
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.cloud_upload_rounded, color: Colors.white),
                  label: Text(
                    _isSubmitting ? 'Kaydediliyor...' : 'Yoklamayı Tamamla & Bildir',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E3A8A),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusButton(int studentId, String statusKey, String label, Color color) {
    final isSelected = _attendanceMap[studentId] == statusKey;
    return InkWell(
      onTap: () => _setStatus(studentId, statusKey),
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? color : color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isSelected ? color : color.withOpacity(0.2), width: 1.5),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : color,
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
        ),
      ),
    );
  }

  Widget _buildAttendanceSummary() {
    final geldi = _attendanceMap.values.where((v) => v == 'Present').length;
    final gelmedi = _attendanceMap.values.where((v) => v == 'Absent').length;
    final gec = _attendanceMap.values.where((v) => v == 'Late').length;
    final izinli = _attendanceMap.values.where((v) => v == 'Excused').length;

    return Row(
      children: [
        _buildSummaryBadge('Geldi', geldi, Colors.green),
        const SizedBox(width: 6),
        _buildSummaryBadge('Gelmedi', gelmedi, Colors.red),
        const SizedBox(width: 6),
        _buildSummaryBadge('Geç', gec, Colors.orange),
        const SizedBox(width: 6),
        _buildSummaryBadge('İzinli', izinli, Colors.blue),
      ],
    );
  }

  Widget _buildSummaryBadge(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6, height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text('$label: $count', style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
