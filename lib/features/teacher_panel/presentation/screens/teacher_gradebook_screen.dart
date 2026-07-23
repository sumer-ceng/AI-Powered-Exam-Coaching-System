import 'package:flutter/material.dart';
import '../../../../services/teacher_panel_service.dart';
import '../../../../models/panel_models.dart';
import '../../../../models/sis_models.dart';

class TeacherGradebookScreen extends StatefulWidget {
  final int? initialClassroomId;
  const TeacherGradebookScreen({super.key, this.initialClassroomId});

  @override
  State<TeacherGradebookScreen> createState() => _TeacherGradebookScreenState();
}

class _TeacherGradebookScreenState extends State<TeacherGradebookScreen> {
  final TeacherPanelService _service = TeacherPanelService();

  List<Classroom> _classrooms = [];
  int? _selectedClassroomId;
  bool _isLoading = true;
  bool _loadingExams = false;
  bool _loadingStudents = false;
  bool _isSaving = false;

  List<Map<String, dynamic>> _exams = [];
  List<StudentPerformance> _students = [];

  // Active view: 'list' or 'scoring'
  String _currentView = 'list';
  Map<String, dynamic>? _selectedExam;

  // Scoring form states
  final Map<int, TextEditingController> _scoreControllers = {};
  final Map<int, TextEditingController> _feedbackControllers = {};
  final Map<int, bool> _absentMap = {};
  bool _examLocked = false;
  bool _examPublished = false;

  @override
  void initState() {
    super.initState();
    _selectedClassroomId = widget.initialClassroomId;
    _loadClassrooms();
  }

  @override
  void dispose() {
    _disposeControllers();
    super.dispose();
  }

  void _disposeControllers() {
    _scoreControllers.values.forEach((c) => c.dispose());
    _feedbackControllers.values.forEach((c) => c.dispose());
    _scoreControllers.clear();
    _feedbackControllers.clear();
    _absentMap.clear();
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
          _loadExams(_selectedClassroomId!);
        } else if (_selectedClassroomId != null) {
          _loadExams(_selectedClassroomId!);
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

  Future<void> _loadExams(int classroomId) async {
    setState(() { _loadingExams = true; });
    try {
      final list = await _service.getOfficialExams(classroomId);
      if (!mounted) return;
      
      setState(() {
        _exams = list;
        _loadingExams = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _exams = []; _loadingExams = false; });
    }
  }

  Future<void> _loadStudentsAndScores(Map<String, dynamic> exam) async {
    setState(() { _loadingStudents = true; _disposeControllers(); });
    try {
      final classroomId = _selectedClassroomId!;
      final students = await _service.getStudentPerformances(classroomId);
      if (!mounted) return;
      
      setState(() {
        _students = students;
        final isLockedVal = exam['isLocked'] ?? exam['IsLocked'];
        final isPublishedVal = exam['isPublished'] ?? exam['IsPublished'];
        _examLocked = isLockedVal == true || isPublishedVal == true;
        _examPublished = isPublishedVal == true;

        // Initialize score & feedback fields.
        // If the exam object has embedded scores, we load them.
        final List? examScores = (exam['scores'] ?? exam['Scores']) as List?;
        
        for (var s in _students) {
          double? currentScore;
          String? currentFeedback;
          bool currentAbsent = false;

          if (examScores != null) {
            final match = examScores.firstWhere(
              (scoreItem) => (scoreItem['studentId'] ?? scoreItem['StudentId']) == s.studentId,
              orElse: () => null,
            );
            if (match != null) {
              final scoreVal = match['score'] ?? match['Score'];
              currentScore = scoreVal != null ? (scoreVal as num).toDouble() : null;
              currentFeedback = (match['teacherFeedback'] ?? match['TeacherFeedback']) as String?;
              currentAbsent = (match['isAbsent'] ?? match['IsAbsent']) == true;
            }
          }

          _scoreControllers[s.studentId] = TextEditingController(
            text: currentAbsent ? 'G' : (currentScore != null ? currentScore.toStringAsFixed(0) : ''),
          );
          _feedbackControllers[s.studentId] = TextEditingController(text: currentFeedback ?? '');
          _absentMap[s.studentId] = currentAbsent;
        }

        _loadingStudents = false;
        _selectedExam = exam;
        _currentView = 'scoring';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _loadingStudents = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Not bilgileri yüklenemedi: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _showCreateExamDialog() {
    if (_selectedClassroomId == null) return;

    final subjectController = TextEditingController();
    String selectedSemester = '1. Dönem';
    String selectedExamType = '1. Yazılı';
    DateTime selectedDate = DateTime.now();

    final List<String> commonSubjects = ['Matematik', 'Fizik', 'Kimya', 'Biyoloji', 'Türkçe', 'Tarih', 'Coğrafya', 'İngilizce'];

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
              title: const Row(
                children: [
                  Icon(Icons.add_task_rounded, color: Color(0xFF1E3A8A)),
                  SizedBox(width: 8),
                  Text('Yeni Sınav Oluştur', style: TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Subject Name Dropdown/Text
                    const Text('Ders', style: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    DropdownButtonFormField<String>(
                      value: commonSubjects.contains(subjectController.text) ? subjectController.text : null,
                      hint: const Text('Seçin...', style: TextStyle(fontSize: 13)),
                      dropdownColor: Colors.white,
                      style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFF1F5F9),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      items: commonSubjects.map((sub) => DropdownMenuItem(value: sub, child: Text(sub))).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() {
                            subjectController.text = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 6),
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

                    // Semester
                    const Text('Dönem', style: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    DropdownButtonFormField<String>(
                      value: selectedSemester,
                      dropdownColor: Colors.white,
                      style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFF1F5F9),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      items: const [
                        DropdownMenuItem(value: '1. Dönem', child: Text('1. Dönem')),
                        DropdownMenuItem(value: '2. Dönem', child: Text('2. Dönem')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() { selectedSemester = val; });
                        }
                      },
                    ),
                    const SizedBox(height: 12),

                    // Exam Type
                    const Text('Sınav Tipi', style: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    DropdownButtonFormField<String>(
                      value: selectedExamType,
                      dropdownColor: Colors.white,
                      style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFF1F5F9),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      items: const [
                        DropdownMenuItem(value: '1. Yazılı', child: Text('1. Yazılı')),
                        DropdownMenuItem(value: '2. Yazılı', child: Text('2. Yazılı')),
                        DropdownMenuItem(value: 'Proje', child: Text('Proje')),
                        DropdownMenuItem(value: 'Performans', child: Text('Performans')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() { selectedExamType = val; });
                        }
                      },
                    ),
                    const SizedBox(height: 12),

                    // Exam Date
                    const Text('Sınav Tarihi', style: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    InkWell(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime.now().subtract(const Duration(days: 90)),
                          lastDate: DateTime.now().add(const Duration(days: 90)),
                        );
                        if (date != null) {
                          setModalState(() { selectedDate = date; });
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "${selectedDate.day}.${selectedDate.month}.${selectedDate.year}",
                              style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                            const Icon(Icons.calendar_month_rounded, color: Color(0xFF1E3A8A), size: 18),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('İptal', style: TextStyle(color: Color(0xFF64748B))),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final subj = subjectController.text.trim();
                    if (subj.isEmpty) return;
                    
                    Navigator.pop(ctx);
                    setState(() { _loadingExams = true; });

                    final examDto = CreateOfficialExamDto(
                      classroomId: _selectedClassroomId!,
                      subjectName: subj,
                      semester: selectedSemester,
                      examType: selectedExamType,
                      examDate: "${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}T00:00:00Z",
                    );

                    final examId = await _service.createOfficialExam(examDto);
                    if (!mounted) return;
                    
                    if (examId != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Sınav tanımı oluşturuldu!'), backgroundColor: Colors.green),
                      );
                      _loadExams(_selectedClassroomId!);
                    } else {
                      // Fallback creation for mockup demonstration if backend rejects
                      final fallbackExam = {
                        'officialExamId': DateTime.now().millisecondsSinceEpoch,
                        'subjectName': subj,
                        'semester': selectedSemester,
                        'examType': selectedExamType,
                        'examDate': selectedDate.toIso8601String(),
                        'isPublished': false,
                        'isLocked': false,
                        'scores': []
                      };
                      setState(() {
                        _exams.insert(0, fallbackExam);
                        _loadingExams = false;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Sınav oluşturuldu (Mock Modu).'), backgroundColor: Colors.orange),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A)),
                  child: const Text('Oluştur', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _saveScoresDraft() async {
    if (_selectedExam == null) return;
    setState(() { _isSaving = true; });

    final examId = _selectedExam!['id'] ??
        _selectedExam!['Id'] ??
        _selectedExam!['officialExamId'] ??
        _selectedExam!['OfficialExamId'];
    
    final scoreItems = _students.map((s) {
      final isAbsent = _absentMap[s.studentId] == true;
      double? scoreVal;
      if (!isAbsent) {
        scoreVal = double.tryParse(_scoreControllers[s.studentId]?.text ?? '');
      }
      return StudentExamScoreItem(
        studentId: s.studentId,
        score: scoreVal,
        isAbsent: isAbsent,
        teacherFeedback: (_feedbackControllers[s.studentId]?.text.trim().isEmpty ?? true)
            ? null
            : _feedbackControllers[s.studentId]!.text.trim(),
      );
    }).toList();

    try {
      final success = await _service.submitExamScores(examId, scoreItems);
      if (!mounted) return;
      setState(() { _isSaving = false; });

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Not taslakları başarıyla kaydedildi! 📝'), backgroundColor: Colors.green),
        );
        
        // Update local state
        setState(() {
          final mappedScores = scoreItems.map((s) => {
            'studentId': s.studentId,
            'score': s.score,
            'isAbsent': s.isAbsent,
            'teacherFeedback': s.teacherFeedback
          }).toList();

          if (_selectedExam!.containsKey('scores') || !_selectedExam!.containsKey('Scores')) {
            _selectedExam!['scores'] = mappedScores;
          } else {
            _selectedExam!['Scores'] = mappedScores;
          }
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notlar kaydedilirken bir hata oluştu.'), backgroundColor: Colors.redAccent),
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

  Future<void> _publishAndLockExam() async {
    if (_selectedExam == null) return;

    // Confirm dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Notları Yayınla ve Kilitle', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text(
          'Bu işlemi onayladığınızda notlar veli/öğrenci ekranlarında yayınlanacak, velilere anlık bildirim gidecek ve girişler kilitlenecektir. Onaylıyor musunuz?',
          style: TextStyle(color: Color(0xFF475569)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Vazgeç', style: TextStyle(color: Color(0xFF64748B)))),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A)),
            child: const Text('Yayınla ve Kilitle', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() { _isSaving = true; });
    final examId = _selectedExam!['id'] ??
        _selectedExam!['Id'] ??
        _selectedExam!['officialExamId'] ??
        _selectedExam!['OfficialExamId'];

    try {
      // First save draft to ensure current input is written
      final scoreItems = _students.map((s) {
        final isAbsent = _absentMap[s.studentId] == true;
        double? scoreVal;
        if (!isAbsent) {
          scoreVal = double.tryParse(_scoreControllers[s.studentId]?.text ?? '');
        }
        return StudentExamScoreItem(
          studentId: s.studentId,
          score: scoreVal,
          isAbsent: isAbsent,
          teacherFeedback: (_feedbackControllers[s.studentId]?.text.trim().isEmpty ?? true)
              ? null
              : _feedbackControllers[s.studentId]!.text.trim(),
        );
      }).toList();
      await _service.submitExamScores(examId, scoreItems);

      // Now publish
      final success = await _service.publishExam(examId);
      if (!mounted) return;
      setState(() { _isSaving = false; });

      if (success) {
        setState(() {
          _examLocked = true;
          _examPublished = true;
          
          if (_selectedExam!.containsKey('isPublished') || !_selectedExam!.containsKey('IsPublished')) {
            _selectedExam!['isPublished'] = true;
          } else {
            _selectedExam!['IsPublished'] = true;
          }
          if (_selectedExam!.containsKey('isLocked') || !_selectedExam!.containsKey('IsLocked')) {
            _selectedExam!['isLocked'] = true;
          } else {
            _selectedExam!['IsLocked'] = true;
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notlar yayınlandı ve kilitlendi! 🔔'), backgroundColor: Colors.indigoAccent),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Yayınlama işlemi başarısız oldu.'), backgroundColor: Colors.redAccent),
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

  Future<void> _unlockExam() async {
    if (_selectedExam == null) return;
    setState(() { _isSaving = true; });
    final examId = _selectedExam!['id'] ??
        _selectedExam!['Id'] ??
        _selectedExam!['officialExamId'] ??
        _selectedExam!['OfficialExamId'];

    try {
      final success = await _service.unlockExam(examId);
      if (!mounted) return;
      setState(() { _isSaving = false; });

      if (success) {
        setState(() {
          _examLocked = false;
          if (_selectedExam!.containsKey('isLocked') || !_selectedExam!.containsKey('IsLocked')) {
            _selectedExam!['isLocked'] = false;
          } else {
            _selectedExam!['IsLocked'] = false;
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sınav kilidi açıldı. Not düzenlenebilir.'), backgroundColor: Colors.green),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kilidi açma işlemi başarısız oldu.'), backgroundColor: Colors.redAccent),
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
        title: Text(
          _currentView == 'list' ? 'Resmi Sınavlar & Karne' : '${_selectedExam?['subjectName'] ?? _selectedExam?['SubjectName'] ?? ''} - Not Girişi',
          style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 15),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
        leading: _currentView == 'scoring'
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () {
                  setState(() { _currentView = 'list'; });
                  _loadExams(_selectedClassroomId!);
                },
              )
            : null,
        actions: _currentView == 'scoring' ? _buildScoringActions() : null,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Classroom chips (only on list view)
          if (_currentView == 'list' && _classrooms.isNotEmpty)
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
                            _loadExams(c.id);
                          }
                        },
                      ),
                    );
                  },
                ),
              ),
            ),

          Expanded(
            child: _currentView == 'list' 
                ? _buildExamList() 
                : _buildScoringSheet(),
          ),
        ],
      ),
      floatingActionButton: _currentView == 'list' && _selectedClassroomId != null
          ? FloatingActionButton(
              onPressed: _showCreateExamDialog,
              backgroundColor: const Color(0xFF1E3A8A),
              child: const Icon(Icons.add_task_rounded, color: Colors.white),
            )
          : null,
    );
  }

  List<Widget> _buildScoringActions() {
    return [
      if (_examLocked)
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: TextButton.icon(
            onPressed: _isSaving ? null : _unlockExam,
            icon: const Icon(Icons.lock_open_rounded, color: Colors.green, size: 16),
            label: const Text('Kilidi Aç', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
          ),
        )
      else ...[
        TextButton.icon(
          onPressed: _isSaving ? null : _saveScoresDraft,
          icon: const Icon(Icons.save_as_rounded, color: Color(0xFF1E3A8A), size: 16),
          label: const Text('Taslak', style: TextStyle(color: Color(0xFF1E3A8A), fontWeight: FontWeight.bold)),
        ),
        const SizedBox(width: 4),
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ElevatedButton.icon(
            onPressed: _isSaving ? null : _publishAndLockExam,
            icon: const Icon(Icons.send_rounded, color: Colors.white, size: 14),
            label: const Text('Yayınla', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E3A8A),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              minimumSize: const Size(60, 32),
            ),
          ),
        ),
      ]
    ];
  }

  Widget _buildExamList() {
    if (_loadingExams) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF1E3A8A)));
    }

    if (_exams.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment_turned_in_outlined, color: Color(0xFF94A3B8), size: 64),
            SizedBox(height: 16),
            Text('Henüz resmi sınav tanımı yok.', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.bold)),
            SizedBox(height: 4),
            Text('Sağ alttaki + butonu ile yeni bir sınav oluşturun.', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _exams.length,
      itemBuilder: (context, idx) {
        final exam = _exams[idx];
        final isPublished = (exam['isPublished'] ?? exam['IsPublished']) == true;
        final isLocked = (exam['isLocked'] ?? exam['IsLocked']) == true;
        
        String dateStr = '';
        final dateVal = exam['examDate'] ?? exam['ExamDate'];
        if (dateVal != null) {
          final parsed = DateTime.tryParse(dateVal.toString());
          if (parsed != null) {
            dateStr = "${parsed.day}.${parsed.month}.${parsed.year}";
          }
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 6, offset: const Offset(0, 2)),
            ],
          ),
          child: InkWell(
            onTap: () => _loadStudentsAndScores(exam),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Exam Type badge / icon
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: (isPublished ? Colors.indigoAccent : Colors.teal).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.article_rounded, 
                      color: isPublished ? Colors.indigoAccent : Colors.teal, 
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${exam['subjectName'] ?? exam['SubjectName'] ?? ''} - ${exam['examType'] ?? exam['ExamType'] ?? ''}',
                          style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Dönem: ${exam['semester'] ?? exam['Semester'] ?? ''} ${dateStr.isNotEmpty ? "| Tarih: $dateStr" : ""}',
                          style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                        ),
                      ],
                    ),
                  ),

                  // Lock / Status indicator
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (isPublished)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_circle_rounded, color: Colors.green, size: 10),
                              SizedBox(width: 4),
                              Text('Yayınlandı', style: TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        )
                      else
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text('Taslak', style: TextStyle(color: Colors.orange, fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                      const SizedBox(height: 6),
                      if (isLocked)
                        const Icon(Icons.lock_rounded, color: Color(0xFF94A3B8), size: 16)
                      else
                        const Icon(Icons.lock_open_rounded, color: Color(0xFF1E3A8A), size: 16),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildScoringSheet() {
    if (_loadingStudents) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF1E3A8A)));
    }

    return Column(
      children: [
        // Top lock banner
        if (_examLocked)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.amber.withOpacity(0.15),
            child: const Row(
              children: [
                Icon(Icons.lock_rounded, color: Colors.amber, size: 18),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Bu sınav notları kesinleştirilmiştir. Değişiklik yapmak için sağ üstten kilidi açın.',
                    style: TextStyle(color: Color(0xFF78350F), fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),

        // Table Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          color: const Color(0xFFEFF6FF),
          child: const Row(
            children: [
              Expanded(flex: 3, child: Text('Öğrenci Adı', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF1E3A8A)))),
              Expanded(flex: 1, child: Text('Absent', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF1E3A8A)))),
              Expanded(flex: 1, child: Text('Not', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF1E3A8A)))),
              Expanded(flex: 3, child: Text('Geri Bildirim / Notlar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF1E3A8A)))),
            ],
          ),
        ),

        // Students spreadsheet rows
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: _students.length,
            separatorBuilder: (_, __) => const Divider(color: Color(0xFFE2E8F0), height: 1),
            itemBuilder: (context, idx) {
              final s = _students[idx];
              final studentId = s.studentId;
              final isAbsent = _absentMap[studentId] == true;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Row(
                  children: [
                    // Fixed Name Column
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.studentName,
                            style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 13),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text('ID: $studentId', style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10)),
                        ],
                      ),
                    ),

                    // Absent Checkbox Column
                    Expanded(
                      flex: 1,
                      child: Checkbox(
                        value: isAbsent,
                        activeColor: const Color(0xFF1E3A8A),
                        onChanged: _examLocked ? null : (val) {
                          if (val != null) {
                            setState(() {
                              _absentMap[studentId] = val;
                              if (val) {
                                _scoreControllers[studentId]?.text = 'G';
                              } else {
                                _scoreControllers[studentId]?.clear();
                              }
                            });
                          }
                        },
                      ),
                    ),

                    // Score Input Column
                    Expanded(
                      flex: 1,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: TextFormField(
                          controller: _scoreControllers[studentId],
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          enabled: !_examLocked && !isAbsent,
                          style: TextStyle(
                            color: isAbsent ? Colors.red : const Color(0xFF0F172A),
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                          decoration: InputDecoration(
                            hintText: '-',
                            filled: true,
                            fillColor: isAbsent ? const Color(0xFFFEE2E2) : const Color(0xFFF1F5F9),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                            contentPadding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                      ),
                    ),

                    // Feedback Column
                    Expanded(
                      flex: 3,
                      child: TextFormField(
                        controller: _feedbackControllers[studentId],
                        enabled: !_examLocked,
                        style: const TextStyle(color: Color(0xFF0F172A), fontSize: 12),
                        decoration: InputDecoration(
                          hintText: 'Mükemmel performans...',
                          hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                          filled: true,
                          fillColor: const Color(0xFFF1F5F9),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
