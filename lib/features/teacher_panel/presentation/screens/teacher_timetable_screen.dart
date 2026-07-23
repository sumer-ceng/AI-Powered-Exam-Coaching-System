import 'package:flutter/material.dart';
import '../../../../services/teacher_panel_service.dart';
import '../../../../models/panel_models.dart';
import '../../../../models/sis_models.dart';

class TeacherTimetableScreen extends StatefulWidget {
  final int? initialClassroomId;
  const TeacherTimetableScreen({super.key, this.initialClassroomId});

  @override
  State<TeacherTimetableScreen> createState() => _TeacherTimetableScreenState();
}

class _TeacherTimetableScreenState extends State<TeacherTimetableScreen> with SingleTickerProviderStateMixin {
  final TeacherPanelService _service = TeacherPanelService();

  List<Classroom> _classrooms = [];
  int? _selectedClassroomId;
  bool _isLoading = true;
  bool _loadingTimetable = false;
  bool _isSaving = false;

  late TabController _tabController;
  final List<String> _days = ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'];

  // Timetable slots storage
  List<TimetableSlotDto> _slots = [];

  // Default times for periods 1..10
  final List<Map<String, String>> _defaultPeriodTimes = [
    {'start': '09:00', 'end': '09:40'}, // Period 1
    {'start': '09:50', 'end': '10:30'}, // Period 2
    {'start': '10:40', 'end': '11:20'}, // Period 3
    {'start': '11:30', 'end': '12:10'}, // Period 4
    {'start': '12:20', 'end': '13:00'}, // Period 5
    {'start': '13:50', 'end': '14:30'}, // Period 6
    {'start': '14:40', 'end': '15:20'}, // Period 7
    {'start': '15:30', 'end': '16:10'}, // Period 8
    {'start': '16:20', 'end': '17:00'}, // Period 9
    {'start': '17:10', 'end': '17:50'}, // Period 10
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 7, vsync: this);
    _selectedClassroomId = widget.initialClassroomId;
    _loadClassrooms();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
          _loadTimetable(_selectedClassroomId!);
        } else if (_selectedClassroomId != null) {
          _loadTimetable(_selectedClassroomId!);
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

  Future<void> _loadTimetable(int classroomId) async {
    setState(() { _loadingTimetable = true; });
    try {
      final slots = await _service.getWeeklyTimetable(classroomId);
      if (!mounted) return;
      setState(() {
        _slots = slots;
        _loadingTimetable = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _slots = []; _loadingTimetable = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ders programı yüklenirken hata oluştu: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _addOrEditSlot(int dayOfWeek, int periodNumber) {
    // Find if slot already exists
    final existingIdx = _slots.indexWhere((s) => s.dayOfWeek == dayOfWeek && s.periodNumber == periodNumber);
    final existingSlot = existingIdx != -1 ? _slots[existingIdx] : null;

    final defaultTimes = _defaultPeriodTimes[periodNumber - 1];

    final subjectController = TextEditingController(text: existingSlot?.subjectName ?? '');
    final teacherController = TextEditingController(text: existingSlot?.teacherName ?? '');
    final locationController = TextEditingController(text: existingSlot?.roomOrLocation ?? '');
    final startTimeController = TextEditingController(text: existingSlot?.startTime ?? defaultTimes['start']);
    final endTimeController = TextEditingController(text: existingSlot?.endTime ?? defaultTimes['end']);

    final List<String> commonSubjects = ['Matematik', 'Fizik', 'Kimya', 'Biyoloji', 'Türkçe', 'Tarih', 'Coğrafya', 'İngilizce', 'Rehberlik', 'Beden Eğitimi'];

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
                  const Icon(Icons.school_rounded, color: Color(0xFF1E3A8A)),
                  const SizedBox(width: 8),
                  Text(
                    existingSlot == null ? 'Ders Ekle' : 'Dersi Düzenle',
                    style: const TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_days[dayOfWeek - 1]} günü, $periodNumber. Ders Saati',
                      style: const TextStyle(color: Color(0xFF64748B), fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),

                    // Subject Input with quick select dropdown
                    const Text('Ders Adı', style: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    DropdownButtonFormField<String>(
                      value: commonSubjects.contains(subjectController.text) ? subjectController.text : null,
                      hint: const Text('Hızlı seçin veya yazın...', style: TextStyle(fontSize: 13)),
                      dropdownColor: Colors.white,
                      style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFF1F5F9),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      items: commonSubjects.map((sub) {
                        return DropdownMenuItem(value: sub, child: Text(sub));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() {
                            subjectController.text = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: subjectController,
                      style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Ders Adı girin (Örn: Geometri)',
                        hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                        filled: true,
                        fillColor: const Color(0xFFF1F5F9),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Teacher Name
                    const Text('Öğretmen', style: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: teacherController,
                      style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Öğretmen adı...',
                        hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                        filled: true,
                        fillColor: const Color(0xFFF1F5F9),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Location
                    const Text('Sınıf / Laboratuvar', style: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: locationController,
                      style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Örn: 10-A, Fizik Labı...',
                        hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                        filled: true,
                        fillColor: const Color(0xFFF1F5F9),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Timing
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Başlangıç', style: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              TextFormField(
                                controller: startTimeController,
                                style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13),
                                decoration: InputDecoration(
                                  hintText: '09:00',
                                  filled: true,
                                  fillColor: const Color(0xFFF1F5F9),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Bitiş', style: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              TextFormField(
                                controller: endTimeController,
                                style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13),
                                decoration: InputDecoration(
                                  hintText: '09:40',
                                  filled: true,
                                  fillColor: const Color(0xFFF1F5F9),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                if (existingSlot != null)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _slots.removeAt(existingIdx);
                      });
                      Navigator.pop(ctx);
                    },
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                    child: const Text('Sil'),
                  ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('İptal', style: TextStyle(color: Color(0xFF64748B))),
                ),
                ElevatedButton(
                  onPressed: () {
                    final subj = subjectController.text.trim();
                    if (subj.isEmpty) return;

                    final updatedSlot = TimetableSlotDto(
                      id: existingSlot?.id,
                      dayOfWeek: dayOfWeek,
                      periodNumber: periodNumber,
                      subjectName: subj,
                      teacherName: teacherController.text.trim().isEmpty ? null : teacherController.text.trim(),
                      roomOrLocation: locationController.text.trim().isEmpty ? null : locationController.text.trim(),
                      startTime: startTimeController.text.trim(),
                      endTime: endTimeController.text.trim(),
                    );

                    setState(() {
                      if (existingIdx != -1) {
                        _slots[existingIdx] = updatedSlot;
                      } else {
                        _slots.add(updatedSlot);
                      }
                    });

                    Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A)),
                  child: const Text('Tamam', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _saveTimetable() async {
    if (_selectedClassroomId == null) return;
    setState(() { _isSaving = true; });
    try {
      final success = await _service.saveTimetable(_selectedClassroomId!, _slots);
      if (!mounted) return;
      setState(() { _isSaving = false; });

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ders programı başarıyla kaydedildi! 📅'), backgroundColor: Colors.green),
        );
        _loadTimetable(_selectedClassroomId!);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ders programı kaydedilemedi.'), backgroundColor: Colors.redAccent),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() { _isSaving = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.redAccent),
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

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Ders Programı Düzenle', style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 16)),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
        actions: [
          if (_selectedClassroomId != null && _slots.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton.icon(
                onPressed: _isSaving ? null : _saveTimetable,
                icon: _isSaving 
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF1E3A8A)))
                    : const Icon(Icons.save_rounded, color: Color(0xFF1E3A8A), size: 18),
                label: const Text('Kaydet', style: TextStyle(color: Color(0xFF1E3A8A), fontWeight: FontWeight.bold)),
              ),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Classroom chips selector
          if (_classrooms.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: SizedBox(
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
                            _loadTimetable(c.id);
                          }
                        },
                      ),
                    );
                  },
                ),
              ),
            ),

          // Day Selectors tab bar
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              labelColor: const Color(0xFF1E3A8A),
              unselectedLabelColor: const Color(0xFF64748B),
              indicatorColor: const Color(0xFF1E3A8A),
              indicatorWeight: 3,
              labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              tabs: _days.map((d) => Tab(text: d)).toList(),
            ),
          ),

          // Weekly Timetable Grid
          Expanded(
            child: _loadingTimetable
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF1E3A8A)))
                : TabBarView(
                    controller: _tabController,
                    children: List.generate(7, (dayIdx) {
                      final dayOfWeek = dayIdx + 1; // 1 to 7
                      return _buildDaySlotsList(dayOfWeek);
                    }),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDaySlotsList(int dayOfWeek) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 10,
      itemBuilder: (context, idx) {
        final periodNumber = idx + 1;
        final defaultTimes = _defaultPeriodTimes[idx];

        // Find slot for this day and period
        final slot = _slots.firstWhere(
          (s) => s.dayOfWeek == dayOfWeek && s.periodNumber == periodNumber,
          orElse: () => TimetableSlotDto(
            dayOfWeek: dayOfWeek,
            periodNumber: periodNumber,
            subjectName: '',
            startTime: defaultTimes['start']!,
            endTime: defaultTimes['end']!,
          ),
        );

        final bool isEmpty = slot.subjectName.isEmpty;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isEmpty ? const Color(0xFFE2E8F0) : const Color(0xFFBFDBFE),
              width: isEmpty ? 1 : 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.01),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: InkWell(
            onTap: () => _addOrEditSlot(dayOfWeek, periodNumber),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  // Period Circle
                  Container(
                    width: 38, height: 38,
                    decoration: BoxDecoration(
                      color: isEmpty ? const Color(0xFFF1F5F9) : const Color(0xFFEFF6FF),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '$periodNumber',
                        style: TextStyle(
                          color: isEmpty ? const Color(0xFF64748B) : const Color(0xFF1E3A8A),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Slot Info
                  Expanded(
                    child: isEmpty
                        ? Text(
                            'Boş Ders Saati (${slot.startTime} - ${slot.endTime})',
                            style: const TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 13,
                              fontStyle: FontStyle.italic,
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    slot.subjectName,
                                    style: const TextStyle(
                                      color: Color(0xFF0F172A),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '${slot.startTime} - ${slot.endTime}',
                                    style: const TextStyle(
                                      color: Color(0xFF1E3A8A),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  if (slot.teacherName != null && slot.teacherName!.isNotEmpty) ...[
                                    const Icon(Icons.person_outline, size: 12, color: Color(0xFF64748B)),
                                    const SizedBox(width: 4),
                                    Text(
                                      slot.teacherName!,
                                      style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                                    ),
                                    const SizedBox(width: 12),
                                  ],
                                  if (slot.roomOrLocation != null && slot.roomOrLocation!.isNotEmpty) ...[
                                    const Icon(Icons.place_outlined, size: 12, color: Color(0xFF64748B)),
                                    const SizedBox(width: 4),
                                    Text(
                                      slot.roomOrLocation!,
                                      style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    isEmpty ? Icons.add_circle_outline_rounded : Icons.edit_outlined,
                    color: isEmpty ? const Color(0xFF94A3B8) : const Color(0xFF1E3A8A),
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
