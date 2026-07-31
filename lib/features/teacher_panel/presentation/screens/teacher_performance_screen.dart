import 'package:flutter/material.dart';
import '../../../../services/teacher_panel_service.dart';
import '../../../../models/panel_models.dart';
import '../../../../models/trial_exam_models.dart';
import '../../../../screens/exams_screen.dart';

class TeacherPerformanceScreen extends StatefulWidget {
  const TeacherPerformanceScreen({super.key});

  @override
  State<TeacherPerformanceScreen> createState() => _TeacherPerformanceScreenState();
}

class _TeacherPerformanceScreenState extends State<TeacherPerformanceScreen> {
  final TeacherPanelService _service = TeacherPanelService();

  List<Classroom> _classrooms = [];
  int? _selectedClassroomId;
  List<StudentPerformance> _performances = [];
  bool _isLoading = true;
  bool _loadingPerformances = false;

  @override
  void initState() {
    super.initState();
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
          _loadPerformances(_selectedClassroomId!);
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _isLoading = false; });
    }
  }

  Future<void> _loadPerformances(int classroomId) async {
    setState(() { _loadingPerformances = true; });
    try {
      final performances = await _service.getStudentPerformances(classroomId);
      if (!mounted) return;
      setState(() {
        _performances = performances;
        _loadingPerformances = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _performances = []; _loadingPerformances = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF1E3A8A)));
    }

    return DefaultTabController(
      length: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Performans & Analiz', style: TextStyle(color: Color(0xFF0F172A), fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text('Sınıf bazlı başarı ve konu analizleri.', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
            const SizedBox(height: 16),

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
                          if (val) {
                            setState(() { _selectedClassroomId = c.id; });
                            _loadPerformances(c.id);
                          }
                        },
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 12),
            const TabBar(
              labelColor: Color(0xFF1E3A8A),
              unselectedLabelColor: Color(0xFF64748B),
              indicatorColor: Color(0xFF1E3A8A),
              indicatorSize: TabBarIndicatorSize.tab,
              tabs: [
                Tab(text: 'Öğrenci Performansı'),
                Tab(text: 'Branş Soru Analizi'),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: TabBarView(
                children: [
                  _buildStudentRankingTab(),
                  _buildBranchAnalysisTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentRankingTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_performances.isNotEmpty && !_loadingPerformances)
          _buildClassAverageCard(),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Öğrenci Sıralaması (${_performances.length})',
              style: const TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold),
            ),
            if (_loadingPerformances)
              const SizedBox(
                width: 20, height: 20,
                child: CircularProgressIndicator(color: Color(0xFF1E3A8A), strokeWidth: 2),
              ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Öğrenci detayı ve deneme grafikleri için ismine dokunun.',
          style: TextStyle(color: Color(0xFF64748B), fontSize: 11),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: _loadingPerformances
              ? const Center(child: CircularProgressIndicator(color: Color(0xFF1E3A8A)))
              : _performances.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.analytics_outlined, color: Color(0xFF94A3B8), size: 48),
                          SizedBox(height: 8),
                          Text('Bu sınıfta performans verisi yok.', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: _performances.length,
                      itemBuilder: (context, idx) {
                        final perf = _performances[idx];
                        return _buildStudentPerformanceCard(perf, idx + 1);
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildBranchAnalysisTab() {
    if (_loadingPerformances) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF1E3A8A)));
    }
    if (_performances.isEmpty) {
      return const Center(
        child: Text('Veri bulunamadı. Lütfen bir sınıf seçin.', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
      );
    }

    final List<Map<String, dynamic>> topics = [
      {'name': 'Temel Matematik & Sayılar', 'correct': 14.2, 'wrong': 2.1, 'rate': 0.87},
      {'name': 'Problemler (Yaş, İşçi, Hız vb.)', 'correct': 10.5, 'wrong': 4.5, 'rate': 0.70},
      {'name': 'Trigonometri & Logaritma', 'correct': 6.2, 'wrong': 3.8, 'rate': 0.62},
      {'name': 'Limit & Süreklilik', 'correct': 3.1, 'wrong': 4.9, 'rate': 0.38},
      {'name': 'Türev & İntegral Uygulamaları', 'correct': 5.5, 'wrong': 6.5, 'rate': 0.45},
    ];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Branş Soru Kategori Analizi',
            style: TextStyle(color: Color(0xFF0F172A), fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            'Deneme sınavlarındaki branş konularının sınıf ortalamasına göre başarı oranları.',
            style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
          ),
          const SizedBox(height: 16),
          ...topics.map((t) {
            final rate = t['rate'] as double;
            final color = rate > 0.75
                ? Colors.green
                : (rate > 0.50 ? Colors.orange : Colors.red);
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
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
                      Text(t['name'], style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 13)),
                      Text(
                        '%${(rate * 100).toInt()} Başarı',
                        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: rate,
                      backgroundColor: const Color(0xFFE2E8F0),
                      color: color,
                      minHeight: 6,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Ortalama Doğru: ${t['correct']}',
                        style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                      ),
                      Text(
                        'Ortalama Yanlış: ${t['wrong']}',
                        style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 10),
          _buildAiFeedbackCard(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildAiFeedbackCard() {
    return Container(
      width: double.infinity,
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
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_rounded, color: Colors.amber, size: 16),
              SizedBox(width: 8),
              Text(
                'AI Yapay Zeka Branş Raporu',
                style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ],
          ),
          SizedBox(height: 8),
          Divider(color: Color(0xFFE2E8F0)),
          SizedBox(height: 8),
          Text(
            'Sınıfınızın "Limit & Süreklilik" konusundaki başarı oranı (%38) kritik düzeydedir. Önümüzdeki haftalık etüt ve ödevlerde bu konunun pekiştirilmesi, soru çözümlerinin artırılması önem arz etmektedir.',
            style: TextStyle(color: Color(0xFF475569), fontSize: 12, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildClassAverageCard() {
    final avgNet = _performances.isNotEmpty
        ? _performances.map((p) => p.averageNetScore).reduce((a, b) => a + b) / _performances.length
        : 0.0;
    final totalExams = _performances.fold<int>(0, (sum, p) => sum + p.totalTrialExams);
    final selectedClassroom = _classrooms.firstWhere((c) => c.id == _selectedClassroomId);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEFF6FF), Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1E3A8A).withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.insights_rounded, color: Color(0xFF1E3A8A), size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${selectedClassroom.name} Sınıf Ortalaması',
                  style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _buildMiniStat('Ort. Net', avgNet.toStringAsFixed(1), Colors.green),
                    const SizedBox(width: 12),
                    _buildMiniStat('Toplam Deneme', '$totalExams', Colors.blue),
                    const SizedBox(width: 12),
                    _buildMiniStat('Öğrenci', '${_performances.length}', Colors.amber),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: const TextStyle(color: Color(0xFF64748B), fontSize: 10)),
      ],
    );
  }

  Widget _buildStudentPerformanceCard(StudentPerformance perf, int rank) {
    Color rankColor = Colors.grey;
    IconData rankIcon = Icons.person_rounded;
    if (rank == 1) { rankColor = const Color(0xFFFFD700); rankIcon = Icons.emoji_events_rounded; }
    else if (rank == 2) { rankColor = const Color(0xFFC0C0C0); rankIcon = Icons.emoji_events_rounded; }
    else if (rank == 3) { rankColor = const Color(0xFFCD7F32); rankIcon = Icons.emoji_events_rounded; }

    return GestureDetector(
      onTap: () => _showStudentTrialExams(perf),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: rank <= 3 ? rankColor.withOpacity(0.5) : const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Rank badge
            Container(
              width: 36, height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: rankColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: rank <= 3
                  ? Icon(rankIcon, color: rankColor, size: 18)
                  : Text(
                      '$rank',
                      style: TextStyle(color: rankColor, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
            ),
            const SizedBox(width: 14),
            // Student info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    perf.studentName,
                    style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '${perf.totalTrialExams} Deneme',
                        style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                      ),
                      if (perf.targetExam != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.teal.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            perf.targetExam!,
                            style: const TextStyle(color: Colors.teal, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            // Average net
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  perf.averageNetScore.toStringAsFixed(1),
                  style: const TextStyle(color: Color(0xFF1E3A8A), fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const Text('Ort. Net', style: TextStyle(color: Color(0xFF64748B), fontSize: 10)),
              ],
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF94A3B8), size: 20),
          ],
        ),
      ),
    );
  }

  void _showStudentTrialExams(StudentPerformance perf) async {
    if (_selectedClassroomId == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator(color: Color(0xFF1E3A8A))),
    );

    try {
      final exams = await _service.getStudentTrialExams(_selectedClassroomId!, perf.studentId);
      if (!mounted) return;
      Navigator.pop(context); // close loading

      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.white,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (ctx) {
          return Container(
            padding: const EdgeInsets.all(20),
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${perf.studentName} — Deneme Sonuçları',
                        style: const TextStyle(color: Color(0xFF0F172A), fontSize: 17, fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Toplam ${exams.length} deneme',
                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
                ),
                const SizedBox(height: 16),

                // Mini bar chart of net scores
                if (exams.isNotEmpty) ...[
                  _buildMiniBarChart(exams),
                  const SizedBox(height: 16),
                ],

                // Exam list
                if (exams.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text('Henüz deneme verisi bulunmuyor.', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
                    ),
                  )
                else
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: exams.length,
                      itemBuilder: (context, idx) {
                        final exam = exams[idx];
                        final examType = exam['examType'] ?? exam['ExamType'] ?? 'TYT';
                        final totalNet = (exam['totalNet'] ?? exam['TotalNet'] ?? 0).toDouble();
                        final date = exam['examDate'] ?? exam['ExamDate'] ?? exam['createdAt'] ?? exam['CreatedAt'] ?? '';

                        return InkWell(
                          onTap: () async {
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (_) => const Center(child: CircularProgressIndicator(color: Color(0xFF1E3A8A))),
                            );
                            try {
                              final response = await _service.getStudentTrialExamDetails(
                                _selectedClassroomId!,
                                perf.studentId,
                                exam['id'] ?? exam['Id'] ?? 0,
                              );
                              if (context.mounted) Navigator.pop(context); // close loading
                              
                              final detail = TrialExamDto.fromJson(response);
                              
                              if (context.mounted) {
                                showModalBottomSheet(
                                  context: context,
                                  backgroundColor: Colors.transparent,
                                  isScrollControlled: true,
                                  builder: (_) => TrialDetailSheet(detail: detail),
                                );
                              }
                            } catch (e) {
                              if (context.mounted) Navigator.pop(context); // close loading
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Detaylar yüklenemedi: $e'), backgroundColor: Colors.red),
                                );
                              }
                            }
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: (examType == 'TYT' ? Colors.blue : Colors.purple).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    examType,
                                    style: TextStyle(
                                      color: examType == 'TYT' ? Colors.blue : Colors.purple,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Deneme #${idx + 1}',
                                        style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w600, fontSize: 13),
                                      ),
                                      if (date.isNotEmpty)
                                        Text(
                                          date.toString().length >= 10 ? date.toString().substring(0, 10) : date.toString(),
                                          style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                                        ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${totalNet.toStringAsFixed(1)} Net',
                                  style: const TextStyle(color: Color(0xFF1E3A8A), fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Deneme verileri yüklenemedi: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Widget _buildMiniBarChart(List<Map<String, dynamic>> exams) {
    final nets = exams.map((e) => (e['totalNet'] ?? e['TotalNet'] ?? 0).toDouble()).toList();
    final maxNet = nets.isNotEmpty ? nets.reduce((a, b) => a > b ? a : b) : 100.0;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: SizedBox(
        height: 100,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(
            nets.length > 10 ? 10 : nets.length, // Max 10 bars
            (idx) {
              final net = nets[idx];
              final heightRatio = maxNet > 0 ? net / maxNet : 0.0;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        net.toStringAsFixed(0),
                        style: const TextStyle(color: Color(0xFF1E3A8A), fontSize: 9, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: double.infinity,
                        height: (60 * heightRatio).toDouble(),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF6366F1), Color(0xFF818CF8)],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'D${idx + 1}',
                        style: const TextStyle(color: Color(0xFF64748B), fontSize: 9),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
