import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../services/parent_panel_service.dart';
import '../models/parent_panel_models.dart';

class AppointmentScreen extends StatefulWidget {
  const AppointmentScreen({super.key});

  @override
  State<AppointmentScreen> createState() => _AppointmentScreenState();
}

class _AppointmentScreenState extends State<AppointmentScreen> {
  final ParentPanelService _service = ParentPanelService();
  String _selectedSubject = 'Tümü';
  List<String> _subjects = ['Tümü'];
  List<TeacherInfo> _teachers = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTeachers();
  }

  void _loadTeachers() async {
    try {
      final isParent = context.read<AuthProvider>().isParent;
      final teachers = await _service.getTeachers(forParent: isParent);
      setState(() {
        _teachers = teachers;
        final uniqueSubjects = teachers
            .map((t) => t.subject)
            .where((s) => s.isNotEmpty)
            .toSet()
            .toList();
        _subjects = ['Tümü', ...uniqueSubjects];
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredTeachers = _selectedSubject == 'Tümü'
        ? _teachers
        : _teachers.where((t) => t.subject == _selectedSubject).toList();

    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Etüt & Randevu',
          style: AppTheme.heading2.copyWith(color: AppTheme.textPrimary),
        ),
        centerTitle: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Filter Section
          if (!_isLoading && _error == null && _subjects.length > 1)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(AppTheme.spacingMd),
              child: Row(
                children: _subjects.map((subject) {
                  final isSelected = _selectedSubject == subject;
                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: FilterChip(
                      label: Text(subject),
                      selected: isSelected,
                      onSelected: (bool selected) {
                        setState(() {
                          _selectedSubject = subject;
                        });
                      },
                      backgroundColor: Colors.white,
                      selectedColor: AppTheme.accentBlue.withOpacity(0.2),
                      labelStyle: TextStyle(
                        color: isSelected ? AppTheme.accentBlue : AppTheme.textSecondary,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: isSelected ? AppTheme.accentBlue : Colors.transparent,
                        ),
                      ),
                      checkmarkColor: AppTheme.accentBlue,
                    ),
                  );
                }).toList(),
              ),
            ),

          // Teachers List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Öğretmenler yüklenirken hata oluştu:',
                                style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _error!,
                                textAlign: TextAlign.center,
                                style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () {
                                  setState(() {
                                    _isLoading = true;
                                    _error = null;
                                  });
                                  _loadTeachers();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.accentBlue,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Tekrar Dene'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : filteredTeachers.isEmpty
                        ? const Center(child: Text('Öğretmen bulunamadı.'))
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
                            itemCount: filteredTeachers.length,
                            itemBuilder: (context, index) {
                              final teacher = filteredTeachers[index];
                              return _buildTeacherCard(teacher);
                            },
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeacherCard(TeacherInfo teacher) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.softShadow,
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Avatar
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppTheme.accentBlue.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    teacher.name.isNotEmpty ? teacher.name[0] : 'Ö',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.accentBlue,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      teacher.name,
                      style: AppTheme.heading3.copyWith(fontSize: 18),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      teacher.subject,
                      style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, size: 16, color: Colors.amber),
                        const SizedBox(width: 4),
                        Text(
                          '${teacher.rating}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Availability Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: (teacher.isAvailable ? AppTheme.accentGreen : Colors.grey).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Text(
                      teacher.isAvailable ? 'Müsait' : 'Meşgul',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: teacher.isAvailable ? AppTheme.accentGreen : Colors.grey,
                      ),
                    ),
                    Text(
                      teacher.nextSlot,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: teacher.isAvailable ? AppTheme.accentGreen : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: !teacher.isAvailable ? null : () => _showBookingDialog(teacher),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text('Randevu Al'),
            ),
          ),
        ],
      ),
    );
  }

  void _showBookingDialog(TeacherInfo teacher) {
    final isParent = context.read<AuthProvider>().isParent;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _BookingSheet(
        teacher: teacher,
        isParent: isParent,
      ),
    );
  }
}

class _BookingSheet extends StatefulWidget {
  final TeacherInfo teacher;
  final bool isParent;

  const _BookingSheet({
    required this.teacher,
    required this.isParent,
  });

  @override
  State<_BookingSheet> createState() => _BookingSheetState();
}

class _BookingSheetState extends State<_BookingSheet> {
  int _selectedSlotIndex = -1;
  bool _isSubmitting = false;
  final ParentPanelService _service = ParentPanelService();
  final List<String> _slots = [
    'Bugün 14:00 - 14:30',
    'Bugün 14:45 - 15:15',
    'Bugün 15:30 - 16:00',
    'Yarın 09:00 - 09:30',
    'Yarın 10:00 - 10:30',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Randevu Oluştur',
                      style: AppTheme.heading2,
                    ),
                    Text(
                      '${widget.teacher.name} - ${widget.teacher.subject}',
                      style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
                color: AppTheme.textSecondary,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Müsait Saatler',
            style: AppTheme.heading3,
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              itemCount: _slots.length,
              itemBuilder: (context, index) {
                final isSelected = _selectedSlotIndex == index;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedSlotIndex = index;
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isSelected ? AppTheme.accentBlue.withOpacity(0.1) : Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? AppTheme.accentBlue : Colors.grey[200]!,
                        width: 2,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _slots[index],
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: isSelected ? AppTheme.accentBlue : AppTheme.textPrimary,
                          ),
                        ),
                        if (isSelected)
                          Icon(Icons.check_circle_rounded, color: AppTheme.accentBlue),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _selectedSlotIndex == -1 || _isSubmitting ? null : _confirmBooking,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentBlue,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey[300],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text(
                      'Randevuyu Onayla',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmBooking() async {
    setState(() => _isSubmitting = true);
    try {
      await _service.requestAppointment(
        forParent: widget.isParent,
        teacherId: widget.teacher.id,
        notes: _slots[_selectedSlotIndex],
      );

      if (!mounted) return;
      Navigator.pop(context);
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.accentGreen.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check_rounded, color: AppTheme.accentGreen, size: 40),
              ),
              const SizedBox(height: 16),
              Text('Randevu Oluşturuldu!', style: AppTheme.heading2),
              const SizedBox(height: 8),
              Text(
                '${widget.teacher.name} ile ${_slots[_selectedSlotIndex]} için randevunuz başarıyla alındı.',
                textAlign: TextAlign.center,
                style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tamam'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Randevu isteği başarısız: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
}
