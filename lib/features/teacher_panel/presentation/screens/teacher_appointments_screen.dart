import 'package:flutter/material.dart';
import '../../../../services/teacher_panel_service.dart';
import '../../../../models/panel_models.dart';

class TeacherAppointmentsScreen extends StatefulWidget {
  const TeacherAppointmentsScreen({super.key});

  @override
  State<TeacherAppointmentsScreen> createState() => _TeacherAppointmentsScreenState();
}

class _TeacherAppointmentsScreenState extends State<TeacherAppointmentsScreen> {
  final TeacherPanelService _service = TeacherPanelService();
  List<AppointmentResponse> _appointments = [];
  bool _isLoading = true;
  String _activeTab = 'Pending'; // 'Pending' or 'Scheduled'

  @override
  void initState() {
    super.initState();
    _loadAppointments();
  }

  Future<void> _loadAppointments() async {
    setState(() { _isLoading = true; });
    try {
      final list = await _service.getAppointments();
      if (!mounted) return;
      setState(() {
        _appointments = list;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        // Fallback mockup data if offline or error occurs
        _appointments = [
          AppointmentResponse(
            id: 1,
            teacherId: 1,
            studentId: 101,
            studentName: 'Ali Yılmaz',
            requesterType: 'Student',
            status: 'Pending',
            createdAt: DateTime.now().subtract(const Duration(days: 1)),
            notes: 'Haftalık deneme sınavı analizi hakkında görüşmek istiyorum.',
          ),
          AppointmentResponse(
            id: 2,
            teacherId: 1,
            studentId: 102,
            studentName: 'Ayşe Demir',
            requesterType: 'Parent',
            status: 'Pending',
            createdAt: DateTime.now().subtract(const Duration(hours: 4)),
            notes: 'Öğrencinin son günlerdeki motivasyon kaybını görüşmek istiyoruz.',
          ),
          AppointmentResponse(
            id: 3,
            teacherId: 1,
            studentId: 103,
            studentName: 'Mehmet Kaya',
            requesterType: 'Student',
            status: 'Approved',
            appointmentDate: DateTime.now().add(const Duration(days: 2)),
            createdAt: DateTime.now().subtract(const Duration(days: 3)),
            notes: 'Çalışma programımı güncellemek istiyorum.',
            teacherNotes: 'Matematik çalışma programı revize edilecek.',
          ),
        ];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _appointments.isEmpty) {
      return const Scaffold(
        backgroundColor: Color(0xFFF8FAFC),
        body: Center(child: CircularProgressIndicator(color: Color(0xFF1E3A8A))),
      );
    }

    final filtered = _appointments.where((a) {
      if (_activeTab == 'Pending') return a.status == 'Pending';
      return a.status == 'Approved' || a.status == 'Scheduled';
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Görüşmeler / Randevular', style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 16)),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
      ),
      body: RefreshIndicator(
        onRefresh: _loadAppointments,
        color: const Color(0xFF1E3A8A),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: _TabFilterHeader(
                activeTab: _activeTab,
                onTabChanged: (tab) => setState(() => _activeTab = tab),
              ),
            ),
            Expanded(
              child: _AppointmentsListView(
                appointments: filtered,
                onScheduled: _loadAppointments,
                service: _service,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabFilterHeader extends StatelessWidget {
  final String activeTab;
  final ValueChanged<String> onTabChanged;

  const _TabFilterHeader({
    required this.activeTab,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _TabChip(
          label: 'Bekleyen Talepler',
          isActive: activeTab == 'Pending',
          onTap: () => onTabChanged('Pending'),
        ),
        const SizedBox(width: 10),
        _TabChip(
          label: 'Planlanmış Görüşmeler',
          isActive: activeTab == 'Scheduled',
          onTap: () => onTabChanged('Scheduled'),
        ),
      ],
    );
  }
}

class _TabChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _TabChip({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: isActive ? const Color(0xFF1E3A8A) : const Color(0xFF64748B),
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
      selected: isActive,
      selectedColor: const Color(0xFFEFF6FF),
      backgroundColor: Colors.white,
      side: BorderSide(color: isActive ? const Color(0xFF1E3A8A) : const Color(0xFFE2E8F0)),
      onSelected: (_) => onTap(),
    );
  }
}

class _AppointmentsListView extends StatelessWidget {
  final List<AppointmentResponse> appointments;
  final VoidCallback onScheduled;
  final TeacherPanelService service;

  const _AppointmentsListView({
    required this.appointments,
    required this.onScheduled,
    required this.service,
  });

  @override
  Widget build(BuildContext context) {
    if (appointments.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_month_outlined, color: Color(0xFF94A3B8), size: 48),
            SizedBox(height: 12),
            Text('Kayıtlı randevu bulunamadı.', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: appointments.length,
      itemBuilder: (context, idx) {
        return _AppointmentCard(
          appt: appointments[idx],
          onScheduled: onScheduled,
          service: service,
        );
      },
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  final AppointmentResponse appt;
  final VoidCallback onScheduled;
  final TeacherPanelService service;

  const _AppointmentCard({
    required this.appt,
    required this.onScheduled,
    required this.service,
  });

  void _scheduleMeeting(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => _ScheduleMeetingDialog(
        appt: appt,
        onScheduled: onScheduled,
        service: service,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPending = appt.status == 'Pending';
    final dateStr = appt.appointmentDate != null
        ? '${appt.appointmentDate!.day}.${appt.appointmentDate!.month}.${appt.appointmentDate!.year}'
        : 'Tarih Belirlenmedi';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: (appt.requesterType == 'Parent' ? Colors.teal : const Color(0xFF1E3A8A)).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      appt.requesterType == 'Parent' ? Icons.family_restroom_rounded : Icons.person_rounded,
                      color: appt.requesterType == 'Parent' ? Colors.teal : const Color(0xFF1E3A8A),
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    appt.studentName ?? 'Öğrenci',
                    style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: (isPending ? Colors.orange : Colors.green).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isPending ? 'Onay Bekliyor' : 'Planlandı',
                  style: TextStyle(
                    color: isPending ? Colors.orange : Colors.green,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFFE2E8F0), height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.calendar_today_rounded, color: Color(0xFF64748B), size: 14),
              const SizedBox(width: 6),
              Text(dateStr, style: const TextStyle(color: Color(0xFF0F172A), fontSize: 12)),
            ],
          ),
          if (appt.notes != null && appt.notes!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Açıklama: "${appt.notes}"',
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 11, fontStyle: FontStyle.italic),
            ),
          ],
          if (appt.teacherNotes != null && appt.teacherNotes!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Görüşme Notu: ${appt.teacherNotes}',
              style: const TextStyle(color: Color(0xFF1E3A8A), fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ],
          if (isPending) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _scheduleMeeting(context),
                icon: const Icon(Icons.check_rounded, color: Colors.white, size: 16),
                label: const Text('Tarih Belirle & Onayla', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A8A),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ScheduleMeetingDialog extends StatefulWidget {
  final AppointmentResponse appt;
  final VoidCallback onScheduled;
  final TeacherPanelService service;

  const _ScheduleMeetingDialog({
    required this.appt,
    required this.onScheduled,
    required this.service,
  });

  @override
  State<_ScheduleMeetingDialog> createState() => _ScheduleMeetingDialogState();
}

class _ScheduleMeetingDialogState extends State<_ScheduleMeetingDialog> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  final _urlController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  TimeOfDay _startTime = const TimeOfDay(hour: 14, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 14, minute: 45);
  bool _isSaving = false;

  @override
  void dispose() {
    _notesController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickStartTime() async {
    final picked = await showTimePicker(context: context, initialTime: _startTime);
    if (picked != null) {
      setState(() => _startTime = picked);
    }
  }

  Future<void> _pickEndTime() async {
    final picked = await showTimePicker(context: context, initialTime: _endTime);
    if (picked != null) {
      setState(() => _endTime = picked);
    }
  }

  String _formatTime(TimeOfDay tod) {
    return '${tod.hour.toString().padLeft(2, '0')}:${tod.minute.toString().padLeft(2, '0')}:00';
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final error = await widget.service.scheduleAppointment(
      appointmentId: widget.appt.id,
      date: _selectedDate,
      startTime: _formatTime(_startTime),
      endTime: _formatTime(_endTime),
      teacherNotes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      meetingUrl: _urlController.text.trim().isEmpty ? null : _urlController.text.trim(),
    );

    if (mounted) {
      setState(() => _isSaving = false);
      if (error == null) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Görüşme başarıyla planlandı!'), backgroundColor: Colors.green),
        );
        widget.onScheduled();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Planlama hatası: $error'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Görüşmeyi Planla', style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 16)),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Görüşme Tarihi', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.date_range_rounded, color: Color(0xFF64748B), size: 16),
                  label: Text(
                    'Tarih: ${_selectedDate.day}.${_selectedDate.month}.${_selectedDate.year}',
                    style: const TextStyle(color: Color(0xFF0F172A), fontSize: 12),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                    backgroundColor: const Color(0xFFF1F5F9),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text('Saatler', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _pickStartTime,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFE2E8F0)),
                        backgroundColor: const Color(0xFFF1F5F9),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text('Başla: ${_startTime.format(context)}', style: const TextStyle(color: Color(0xFF0F172A), fontSize: 12)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _pickEndTime,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFE2E8F0)),
                        backgroundColor: const Color(0xFFF1F5F9),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text('Bitir: ${_endTime.format(context)}', style: const TextStyle(color: Color(0xFF0F172A), fontSize: 12)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text('Görüşme Açıklaması / Açık Not', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Görüşme ile ilgili özet notlar...',
                  hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                  filled: true,
                  fillColor: const Color(0xFFF1F5F9),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 14),
              const Text('Online Görüşme Bağlantısı (Opsiyonel)', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _urlController,
                style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Google Meet, Zoom vb. linki...',
                  hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                  filled: true,
                  fillColor: const Color(0xFFF1F5F9),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Vazgeç', style: TextStyle(color: Color(0xFF64748B))),
        ),
        ElevatedButton(
          onPressed: _isSaving ? null : _submit,
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A)),
          child: _isSaving
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : const Text('Planla', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
