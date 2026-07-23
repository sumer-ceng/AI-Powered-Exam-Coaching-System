import 'package:flutter/material.dart';
import '../../../../services/teacher_panel_service.dart';
import '../../../../models/panel_models.dart';
import '../../../../services/b2b_service.dart';
import '../../../../theme/app_theme.dart';
import 'package:provider/provider.dart';
import '../../../../providers/auth_provider.dart';
import 'teacher_attendance_screen.dart';
import 'teacher_announcements_screen.dart';
import 'teacher_timetable_screen.dart';
import 'teacher_gradebook_screen.dart';

class TeacherClassroomsScreen extends StatefulWidget {
  const TeacherClassroomsScreen({super.key});

  @override
  State<TeacherClassroomsScreen> createState() => _TeacherClassroomsScreenState();
}

class _TeacherClassroomsScreenState extends State<TeacherClassroomsScreen> {
  final TeacherPanelService _service = TeacherPanelService();

  List<Classroom> _classrooms = [];
  bool _isLoading = true;
  String? _error;
  int? _selectedClassroomId;
  List<StudentPerformance> _classStudents = [];
  bool _loadingStudents = false;

  @override
  void initState() {
    super.initState();
    _loadClassrooms();
  }

  Future<void> _loadClassrooms() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final classrooms = await _service.getClassrooms();
      if (!mounted) return;
      setState(() {
        _classrooms = classrooms;
        _isLoading = false;
        if (_classrooms.isNotEmpty && _selectedClassroomId == null) {
          _selectedClassroomId = _classrooms.first.id;
          _loadStudents(_selectedClassroomId!);
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _isLoading = false; });
    }
  }

  Future<void> _loadStudents(int classroomId) async {
    setState(() { _loadingStudents = true; });
    try {
      final students = await _service.getStudentPerformances(classroomId);
      if (!mounted) return;
      setState(() {
        _classStudents = students;
        _loadingStudents = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _classStudents = []; _loadingStudents = false; });
    }
  }

  void _selectClassroom(int classroomId) {
    setState(() { _selectedClassroomId = classroomId; });
    _loadStudents(classroomId);
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final isTeacherOnly = auth.isTeacher && !auth.isSuperAdmin;

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF1E3A8A)));
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off_rounded, color: Color(0xFF94A3B8), size: 64),
            const SizedBox(height: 16),
            Text(_error!, style: const TextStyle(color: Color(0xFF64748B), fontSize: 12), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadClassrooms,
              icon: const Icon(Icons.refresh, color: Colors.white),
              label: const Text('Tekrar Dene', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A)),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadClassrooms,
      color: Colors.indigoAccent,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sınıf Yönetimi',
                      style: TextStyle(color: Color(0xFF0F172A), fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Sınıflarınızı ve öğrencilerinizi yönetin.',
                      style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                    ),
                  ],
                ),
                if (!isTeacherOnly)
                  FloatingActionButton.small(
                    heroTag: 'add_classroom',
                    backgroundColor: const Color(0xFF1E3A8A),
                    onPressed: () => _showCreateClassroomDialog(),
                    child: const Icon(Icons.add_rounded, color: Colors.white),
                  ),
              ],
            ),
            const SizedBox(height: 20),

            // Classroom Chips
            if (_classrooms.isNotEmpty) ...[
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
                          '${c.name} (${c.studentCount})',
                          style: TextStyle(
                            color: isSelected ? const Color(0xFF1E3A8A) : const Color(0xFF64748B),
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: const Color(0xFFEFF6FF),
                        backgroundColor: Colors.white,
                        side: BorderSide(color: isSelected ? const Color(0xFF1E3A8A) : const Color(0xFFE2E8F0)),
                        onSelected: (val) {
                          if (val) _selectClassroom(c.id);
                        },
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Add Student to Class
            if (_selectedClassroomId != null && !isTeacherOnly) ...[
              _buildAddStudentSection(),
              const SizedBox(height: 20),
            ],

            // Yoklama & Duyurular Hızlı Eylemleri
            if (_selectedClassroomId != null) ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TeacherAttendanceScreen(
                              initialClassroomId: _selectedClassroomId,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.check_circle_outline_rounded, color: Color(0xFF1E3A8A)),
                      label: const Text('Yoklama Al', style: TextStyle(color: Color(0xFF1E3A8A), fontWeight: FontWeight.bold)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF1E3A8A)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TeacherAnnouncementsScreen(
                              initialClassroomId: _selectedClassroomId,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.campaign_outlined, color: Color(0xFF1E3A8A)),
                      label: const Text('Duyuru Gönder', style: TextStyle(color: Color(0xFF1E3A8A), fontWeight: FontWeight.bold)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF1E3A8A)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TeacherTimetableScreen(
                              initialClassroomId: _selectedClassroomId,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.calendar_month_outlined, color: Color(0xFF1E3A8A)),
                      label: const Text('Ders Programı', style: TextStyle(color: Color(0xFF1E3A8A), fontWeight: FontWeight.bold)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF1E3A8A)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TeacherGradebookScreen(
                              initialClassroomId: _selectedClassroomId,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.edit_note_rounded, color: Color(0xFF1E3A8A)),
                      label: const Text('Karne & Sınav', style: TextStyle(color: Color(0xFF1E3A8A), fontWeight: FontWeight.bold)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF1E3A8A)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],

            // Students List
            if (_selectedClassroomId != null) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Öğrenci Listesi (${_classStudents.length})',
                    style: const TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  if (_loadingStudents)
                    const SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(color: Color(0xFF1E3A8A), strokeWidth: 2),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              _buildStudentList(),
            ],

            if (_classrooms.isEmpty)
              _buildEmptyState(),
          ],
        ),
      ),
    );
  }

  Widget _buildAddStudentSection() {
    final studentIdController = TextEditingController();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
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
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: studentIdController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Color(0xFF0F172A)),
                  decoration: InputDecoration(
                    hintText: 'Mevcut Öğrenci ID giriniz...',
                    hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                    prefixIcon: const Icon(Icons.person_add_rounded, color: Color(0xFF64748B), size: 20),
                    filled: true,
                    fillColor: const Color(0xFFF1F5F9),
                    contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: () async {
                  final idText = studentIdController.text.trim();
                  if (idText.isEmpty) return;
                  final studentId = int.tryParse(idText);
                  if (studentId == null) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Geçerli bir öğrenci ID girin.'), backgroundColor: Colors.red),
                    );
                    return;
                  }
                  try {
                    final success = await _service.addStudentToClassroom(_selectedClassroomId!, studentId);
                    if (!mounted) return;
                    if (success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Öğrenci başarıyla eklendi!'), backgroundColor: Colors.green),
                      );
                      studentIdController.clear();
                      _loadClassrooms();
                      _loadStudents(_selectedClassroomId!);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Öğrenci eklenemedi.'), backgroundColor: Colors.red),
                      );
                    }
                  } catch (e) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A8A),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Ekle', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFFE2E8F0), height: 1),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: () => _showCreateStudentDialog(),
              icon: const Icon(Icons.person_add_alt_1_rounded, color: Color(0xFF1E3A8A), size: 18),
              label: const Text(
                'Yeni Öğrenci ve Veli Hesabı Kaydet',
                style: TextStyle(color: Color(0xFF1E3A8A), fontWeight: FontWeight.bold, fontSize: 13),
              ),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                backgroundColor: const Color(0xFFEFF6FF),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCreateStudentDialog() {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final surnameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();

    final parentEmailCtrl = TextEditingController();
    final parentNameCtrl = TextEditingController();
    final parentSurnameCtrl = TextEditingController();
    final parentPassCtrl = TextEditingController();

    bool hasParent = false;
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('Yeni Öğrenci ve Veli Kaydı', style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold)),
              content: SizedBox(
                width: 400,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Öğrenci Bilgileri', style: TextStyle(color: Color(0xFF1E3A8A), fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: nameCtrl,
                          style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13),
                          decoration: _modalInputDecoration('Adı', Icons.person_outline),
                          validator: (v) => v == null || v.trim().isEmpty ? 'Boş bırakılamaz' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: surnameCtrl,
                          style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13),
                          decoration: _modalInputDecoration('Soyadı', Icons.person_outline),
                          validator: (v) => v == null || v.trim().isEmpty ? 'Boş bırakılamaz' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13),
                          decoration: _modalInputDecoration('E-posta', Icons.email_outlined),
                          validator: (v) => v == null || v.trim().isEmpty ? 'Boş bırakılamaz' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: passCtrl,
                          style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13),
                          decoration: _modalInputDecoration('Şifre', Icons.lock_outline),
                          validator: (v) => v == null || v.length < 6 ? 'En az 6 karakter' : null,
                        ),
                        const SizedBox(height: 20),
                        
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Veli Hesabı da Oluştur', style: TextStyle(color: Color(0xFF475569), fontSize: 13)),
                            Switch(
                              value: hasParent,
                              activeColor: const Color(0xFF1E3A8A),
                              onChanged: (val) {
                                setModalState(() {
                                  hasParent = val;
                                });
                              },
                            ),
                          ],
                        ),
                        
                        if (hasParent) ...[
                          const SizedBox(height: 12),
                          const Text('Veli Bilgileri', style: TextStyle(color: Color(0xFF1E3A8A), fontWeight: FontWeight.bold, fontSize: 13)),
                          const SizedBox(height: 10),
                          TextFormField(
                            controller: parentNameCtrl,
                            style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13),
                            decoration: _modalInputDecoration('Veli Adı', Icons.person_outline),
                            validator: (v) => hasParent && (v == null || v.trim().isEmpty) ? 'Boş bırakılamaz' : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: parentSurnameCtrl,
                            style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13),
                            decoration: _modalInputDecoration('Veli Soyadı', Icons.person_outline),
                            validator: (v) => hasParent && (v == null || v.trim().isEmpty) ? 'Boş bırakılamaz' : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: parentEmailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13),
                            decoration: _modalInputDecoration('Veli E-posta', Icons.email_outlined),
                            validator: (v) => hasParent && (v == null || v.trim().isEmpty) ? 'Boş bırakılamaz' : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: parentPassCtrl,
                            style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13),
                            decoration: _modalInputDecoration('Veli Şifre', Icons.lock_outline),
                            validator: (v) => hasParent && (v == null || v.length < 6) ? 'En az 6 karakter' : null,
                          ),
                        ]
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.pop(context),
                  child: const Text('İptal', style: TextStyle(color: Color(0xFF64748B))),
                ),
                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;
                          
                          setModalState(() {
                            isSaving = true;
                          });

                          final b2b = B2BService();
                          final res = await b2b.createStudent(
                            name: nameCtrl.text.trim(),
                            surname: surnameCtrl.text.trim(),
                            email: emailCtrl.text.trim(),
                            password: passCtrl.text,
                            parentName: hasParent ? parentNameCtrl.text.trim() : null,
                            parentSurname: hasParent ? parentSurnameCtrl.text.trim() : null,
                            parentEmail: hasParent ? parentEmailCtrl.text.trim() : null,
                            parentPassword: hasParent ? parentPassCtrl.text : null,
                          );

                          if (res['success'] == true) {
                            final newStudentId = res['studentId'] as int;
                            final addRes = await _service.addStudentToClassroom(_selectedClassroomId!, newStudentId);
                            
                            if (mounted) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(addRes 
                                      ? 'Öğrenci oluşturuldu ve sınıfa eklendi!' 
                                      : 'Öğrenci oluşturuldu ancak sınıfa eklenemedi.'),
                                  backgroundColor: addRes ? AppTheme.success : AppTheme.error,
                                ),
                              );
                              _loadClassrooms();
                              _loadStudents(_selectedClassroomId!);
                            }
                          } else {
                            setModalState(() {
                              isSaving = false;
                            });
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(res['message'] ?? 'Kayıt başarısız.'),
                                  backgroundColor: AppTheme.error,
                                ),
                              );
                            }
                          }
                        },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A)),
                  child: isSaving
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Kaydet ve Sınıfa Ekle', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  InputDecoration _modalInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
      prefixIcon: Icon(icon, color: const Color(0xFF94A3B8), size: 18),
      filled: true,
      fillColor: const Color(0xFFF1F5F9),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
    );
  }

  Widget _buildStudentList() {
    if (_loadingStudents) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(30),
          child: CircularProgressIndicator(color: Color(0xFF1E3A8A)),
        ),
      );
    }

    if (_classStudents.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Column(
          children: [
            Icon(Icons.person_off_rounded, color: Color(0xFF94A3B8), size: 40),
            SizedBox(height: 8),
            Text('Bu sınıfta henüz öğrenci yok.', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
          ],
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _classStudents.length,
      itemBuilder: (context, idx) {
        final student = _classStudents[idx];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFFEFF6FF),
                radius: 22,
                child: Text(
                  student.studentName.isNotEmpty ? student.studentName[0].toUpperCase() : '?',
                  style: const TextStyle(color: Color(0xFF1E3A8A), fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.studentName,
                      style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${student.totalTrialExams} Deneme | Ort: ${student.averageNetScore.toStringAsFixed(1)} Net',
                      style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                    ),
                  ],
                ),
              ),
              // Remove student
              IconButton(
                icon: const Icon(Icons.person_remove_rounded, color: Colors.redAccent, size: 20),
                onPressed: () => _showRemoveStudentDialog(student),
                tooltip: 'Öğrenciyi Çıkar',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          const Icon(Icons.class_outlined, color: Color(0xFF94A3B8), size: 64),
          const SizedBox(height: 16),
          const Text(
            'Henüz sınıf oluşturmadınız',
            style: TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'İlk sınıfınızı oluşturmak için + butonuna tıklayın.',
            style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => _showCreateClassroomDialog(),
            icon: const Icon(Icons.add_rounded, color: Colors.white),
            label: const Text('Sınıf Oluştur', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A)),
          ),
        ],
      ),
    );
  }

  void _showCreateClassroomDialog() {
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Yeni Sınıf Oluştur', style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold)),
        content: TextField(
          controller: nameController,
          autofocus: true,
          style: const TextStyle(color: Color(0xFF0F172A)),
          decoration: InputDecoration(
            hintText: 'Sınıf Adı (Örn: 12-A)',
            hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
            filled: true,
            fillColor: const Color(0xFFF1F5F9),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Vazgeç', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = nameController.text.trim();
              if (name.isEmpty) return;
              Navigator.pop(ctx);
              try {
                await _service.createClassroom(CreateClassroomRequest(name: name));
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Sınıf başarıyla oluşturuldu!'), backgroundColor: Colors.green),
                );
                _loadClassrooms();
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A)),
            child: const Text('Oluştur', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showRemoveStudentDialog(StudentPerformance student) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Öğrenci Çıkar', style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold)),
        content: Text(
          '${student.studentName} adlı öğrenciyi bu sınıftan çıkarmak istediğinize emin misiniz?',
          style: const TextStyle(color: Color(0xFF475569)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Vazgeç', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                final success = await _service.removeStudentFromClassroom(
                  _selectedClassroomId!,
                  student.studentId,
                );
                if (!mounted) return;
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Öğrenci sınıftan çıkarıldı.'), backgroundColor: Colors.green),
                  );
                  _loadClassrooms();
                  _loadStudents(_selectedClassroomId!);
                }
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Çıkar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
