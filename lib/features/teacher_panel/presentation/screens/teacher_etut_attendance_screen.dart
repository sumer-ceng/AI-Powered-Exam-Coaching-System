import 'package:flutter/material.dart';
import '../../../../services/teacher_panel_service.dart';
import '../../../../theme/app_theme.dart';

class TeacherEtutAttendanceScreen extends StatefulWidget {
  final int sessionId;
  final String sessionName;
  final String timeSlot;
  final String classroom;

  const TeacherEtutAttendanceScreen({
    super.key,
    required this.sessionId,
    required this.sessionName,
    required this.timeSlot,
    required this.classroom,
  });

  @override
  State<TeacherEtutAttendanceScreen> createState() => _TeacherEtutAttendanceScreenState();
}

class _TeacherEtutAttendanceScreenState extends State<TeacherEtutAttendanceScreen> {
  final TeacherPanelService _service = TeacherPanelService();
  List<Map<String, dynamic>> _students = [];
  bool _isLoading = true;
  bool _isSubmitting = false;

  // Local state map: studentId -> status string ('Present', 'Absent', 'Late')
  final Map<int, String> _attendanceMap = {};

  @override
  void initState() {
    super.initState();
    _loadAttendanceList();
  }

  Future<void> _loadAttendanceList() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final list = await _service.getEtutSessionAttendance(widget.sessionId);
      if (mounted) {
        setState(() {
          _students = list;
          for (var item in _students) {
            final sId = (item['student_id'] ?? item['studentId'] as num).toInt();
            final statusStr = item['status']?.toString() ?? 'Present';
            _attendanceMap[sId] = statusStr;
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Yoklama listesi yüklenemedi: $e'), backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  Future<void> _submitAttendance() async {
    setState(() {
      _isSubmitting = true;
    });

    // Prepare list matching EtutStudentAttendanceDto on backend
    final List<Map<String, dynamic>> payload = _students.map((item) {
      final sId = (item['student_id'] ?? item['studentId'] as num).toInt();
      final name = item['student_name'] ?? item['studentName'] ?? '';
      final surname = item['student_surname'] ?? item['studentSurname'] ?? '';
      final status = _attendanceMap[sId] ?? 'Present';

      return {
        'student_id': sId,
        'student_name': name,
        'student_surname': surname,
        'status': status,
      };
    }).toList();

    try {
      final success = await _service.submitEtutSessionAttendance(widget.sessionId, payload);
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });

        if (success) {
          final presentCount = _attendanceMap.values.where((v) => v == 'Present').length;
          final absentCount = _attendanceMap.values.where((v) => v == 'Absent').length;
          final lateCount = _attendanceMap.values.where((v) => v == 'Late').length;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Etüt yoklaması başarıyla kaydedildi! ✅ $presentCount Geldi, ❌ $absentCount Yok, ⏰ $lateCount Geç'),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
          Navigator.pop(context, true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Yoklama kaydedilirken hata oluştu.'), backgroundColor: Colors.redAccent),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  void _setStatus(int studentId, String status) {
    setState(() {
      _attendanceMap[studentId] = status;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Etüt Yoklaması Al',
          style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 16),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.accentBlue))
          : Column(
              children: [
                // Session details header card
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              widget.sessionName,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.primaryDark),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.accentPurple.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              widget.classroom,
                              style: const TextStyle(color: AppTheme.accentPurple, fontWeight: FontWeight.bold, fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(Icons.access_time_rounded, size: 14, color: AppTheme.textSecondary),
                          const SizedBox(width: 6),
                          Text(
                            widget.timeSlot,
                            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                          ),
                          const Spacer(),
                          const Icon(Icons.people_alt_rounded, size: 14, color: AppTheme.textSecondary),
                          const SizedBox(width: 6),
                          Text(
                            "${_students.length} Öğrenci",
                            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Attendance Summary Badges
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _buildSummaryBadge('Geldi', _attendanceMap.values.where((v) => v == 'Present').length, Colors.green),
                      const SizedBox(width: 6),
                      _buildSummaryBadge('Yok', _attendanceMap.values.where((v) => v == 'Absent').length, Colors.red),
                      const SizedBox(width: 6),
                      _buildSummaryBadge('Geç', _attendanceMap.values.where((v) => v == 'Late').length, Colors.orange),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // Student list
                Expanded(
                  child: _students.isEmpty
                      ? const Center(
                          child: Text(
                            'Bu etüt seansına atanmış öğrenci bulunmamaktadır.',
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        )
                      : Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: ListView.separated(
                            itemCount: _students.length,
                            separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFF1F5F9)),
                            itemBuilder: (context, idx) {
                              final item = _students[idx];
                              final sId = (item['student_id'] ?? item['studentId'] as num).toInt();
                              final name = item['student_name'] ?? item['studentName'] ?? '';
                              final surname = item['student_surname'] ?? item['studentSurname'] ?? '';
                              final fullName = '$name $surname';
                              final status = _attendanceMap[sId] ?? 'Present';

                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 6),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: AppTheme.accentBlue.withOpacity(0.1),
                                      radius: 18,
                                      child: Text(
                                        fullName.trim().isNotEmpty ? fullName[0].toUpperCase() : 'Ö',
                                        style: const TextStyle(color: AppTheme.accentBlue, fontWeight: FontWeight.bold, fontSize: 13),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            fullName,
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.primaryDark),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Öğrenci ID: $sId',
                                            style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Present, Absent, Late selector buttons
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        _buildStatusButton(sId, 'Present', 'Geldi', Colors.green),
                                        const SizedBox(width: 4),
                                        _buildStatusButton(sId, 'Absent', 'Yok', Colors.red),
                                        const SizedBox(width: 4),
                                        _buildStatusButton(sId, 'Late', 'Geç', Colors.orange),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                ),
                const SizedBox(height: 16),
                // Submit Button
                if (_students.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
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
                          backgroundColor: AppTheme.accentBlue,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ),
              ],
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
