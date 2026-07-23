import 'package:flutter/material.dart';
import '../models/sis_models.dart';
import '../services/student_panel_service.dart';
import '../services/parent_panel_service.dart';
import '../theme/app_theme.dart';

class OfficialExamsScreen extends StatefulWidget {
  final int studentId;
  final bool isParent;
  final String? studentName;

  const OfficialExamsScreen({
    super.key,
    required this.studentId,
    required this.isParent,
    this.studentName,
  });

  @override
  State<OfficialExamsScreen> createState() => _OfficialExamsScreenState();
}

class _OfficialExamsScreenState extends State<OfficialExamsScreen> {
  final StudentPanelService _studentService = StudentPanelService();
  final ParentPanelService _parentService = ParentPanelService();

  bool _isLoading = true;
  String? _error;
  StudentGradebookSummaryDto? _summary;
  String _selectedSemester = '1. Dönem';

  @override
  void initState() {
    super.initState();
    _loadGradebookSummary();
  }

  Future<void> _loadGradebookSummary() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final summary = widget.isParent
          ? await _parentService.getStudentGradebookSummary(widget.studentId, semester: _selectedSemester)
          : await _studentService.getGradebookSummary(widget.studentId, semester: _selectedSemester);

      if (mounted) {
        setState(() {
          _summary = summary;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceAll('Exception:', '').trim();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final titleText = widget.isParent 
        ? '${widget.studentName ?? "Öğrenci"} — Okul Notları'
        : 'Okul Sınav Notlarım';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          titleText,
          style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 16),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
        actions: [
          _buildSemesterSelector(),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF1E3A8A)))
          : _error != null
              ? _buildErrorView()
              : _summary == null || _summary!.subjectSummaries.isEmpty
                  ? _buildEmptyState()
                  : _buildContentView(),
    );
  }

  Widget _buildSemesterSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedSemester,
          dropdownColor: Colors.white,
          style: const TextStyle(color: Color(0xFF1E3A8A), fontWeight: FontWeight.bold, fontSize: 13),
          icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF1E3A8A)),
          items: const [
            DropdownMenuItem(value: '1. Dönem', child: Text('1. Dönem')),
            DropdownMenuItem(value: '2. Dönem', child: Text('2. Dönem')),
          ],
          onChanged: (val) {
            if (val != null && val != _selectedSemester) {
              setState(() {
                _selectedSemester = val;
              });
              _loadGradebookSummary();
            }
          },
        ),
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 48),
            const SizedBox(height: 16),
            Text(
              'Notlar yüklenirken bir hata oluştu:\n$_error',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadGradebookSummary,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A)),
              child: const Text('Tekrar Dene', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: Color(0xFFEFF6FF),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.assignment_turned_in_outlined, color: Color(0xFF1E3A8A), size: 36),
            ),
            const SizedBox(height: 16),
            const Text(
              'Henüz Not Girişi Yok',
              style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              '$_selectedSemester için öğretmenler tarafından girilmiş herhangi bir sınav notu bulunmuyor.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContentView() {
    final gpa = _summary!.overallSemesterGpa;
    final isGpaValid = gpa > 0;

    return CustomScrollView(
      slivers: [
        // GPA / Summary Header Card
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: const Color(0xFF1E3A8A).withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.studentName ?? _summary!.studentName,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$_selectedSemester Okul Başarı Durumu',
                          style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 12),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            isGpaValid ? 'Ağırlıklı Ortalama Hesaplanmıştır' : 'Notlar girildikçe ortalama yansıyacaktır',
                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  // GPA Circle
                  Container(
                    width: 76,
                    height: 76,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            isGpaValid ? gpa.toStringAsFixed(1) : '-',
                            style: const TextStyle(
                              color: Color(0xFF1E3A8A),
                              fontWeight: FontWeight.w900,
                              fontSize: 22,
                            ),
                          ),
                          const Text(
                            'ORT.',
                            style: TextStyle(
                              color: Color(0xFF64748B),
                              fontWeight: FontWeight.bold,
                              fontSize: 9,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Subjects List
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final subject = _summary!.subjectSummaries[index];
                return _buildSubjectCard(subject);
              },
              childCount: _summary!.subjectSummaries.length,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubjectCard(SubjectGradeSummaryDto subject) {
    final avg = subject.subjectAverage;
    final hasAverage = avg > 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header of Subject Card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              border: Border(bottom: const BorderSide(color: Color(0xFFE2E8F0))),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.book_rounded, color: Color(0xFF3B82F6), size: 16),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          subject.subjectName,
                          style: const TextStyle(
                            color: Color(0xFF0F172A),
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: hasAverage ? const Color(0xFFDCFCE7) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    hasAverage ? 'Ders Ort: ${avg.toStringAsFixed(1)}' : 'Ort. Yok',
                    style: TextStyle(
                      color: hasAverage ? const Color(0xFF15803D) : const Color(0xFF64748B),
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Exams List inside subject
          if (subject.exams.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: Text(
                  'Bu ders için girilmiş sınav notu yok.',
                  style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12, fontStyle: FontStyle.italic),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: subject.exams.length,
              separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFF1F5F9)),
              itemBuilder: (context, idx) {
                final exam = subject.exams[idx];
                return _buildExamRow(exam);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildExamRow(OfficialExamResultDto exam) {
    String dateStr = '';
    if (exam.examDate != null) {
      final parsed = DateTime.tryParse(exam.examDate!);
      if (parsed != null) {
        dateStr = '${parsed.day}.${parsed.month}.${parsed.year}';
      }
    }

    final isAbsent = exam.isAbsent;
    final score = exam.score;
    final maxScore = exam.maxScore;
    final hasScore = score != null;

    return Padding(
      padding: const EdgeInsets.all(16),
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
                      exam.examType,
                      style: const TextStyle(
                        color: Color(0xFF334155),
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (dateStr.isNotEmpty) ...[
                          Text(
                            'Tarih: $dateStr',
                            style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                          ),
                          const SizedBox(width: 8),
                          Container(width: 4, height: 4, decoration: const BoxDecoration(color: Color(0xFFCBD5E1), shape: BoxShape.circle)),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          'Etki: %${(exam.weight * 100).toInt()}',
                          style: const TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Exam Score Box
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isAbsent
                      ? const Color(0xFFFEE2E2)
                      : hasScore
                          ? const Color(0xFFEFF6FF)
                          : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isAbsent
                        ? const Color(0xFFFECACA)
                        : hasScore
                            ? const Color(0xFFBFDBFE)
                            : const Color(0xFFE2E8F0),
                  ),
                ),
                child: Text(
                  isAbsent
                      ? 'G (Girmedi)'
                      : hasScore
                          ? '${score.toStringAsFixed(0)} / $maxScore'
                          : '-',
                  style: TextStyle(
                    color: isAbsent
                        ? const Color(0xFFDC2626)
                        : hasScore
                            ? const Color(0xFF1E3A8A)
                            : const Color(0xFF64748B),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          if (exam.teacherFeedback != null && exam.teacherFeedback!.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFF1F5F9)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.comment_rounded, color: Color(0xFF94A3B8), size: 14),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Öğretmen Görüşü: "${exam.teacherFeedback}"',
                      style: const TextStyle(
                        color: Color(0xFF475569),
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
