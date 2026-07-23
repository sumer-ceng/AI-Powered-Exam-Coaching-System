import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/parent_provider.dart';
import '../../../../models/parent_panel_models.dart';
import 'parent_progress_chart.dart';

class AcademicProgressCard extends StatelessWidget {
  const AcademicProgressCard({super.key});

  @override
  Widget build(BuildContext context) {
    final parentProvider = context.watch<ParentProvider>();
    final dashboard = parentProvider.dashboard;

    if (dashboard == null) return const SizedBox.shrink();

    final tytExams = dashboard.trialExams.where((e) => e.examType.toUpperCase() == 'TYT').toList();
    final aytExams = dashboard.trialExams.where((e) => e.examType.toUpperCase() == 'AYT').toList();

    final tytPoints = tytExams.map((e) => e.totalScore).toList();
    final aytPoints = aytExams.map((e) => e.totalScore).toList();

    return Column(
      children: [
        // Chart card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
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
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Deneme Sınavı Netleri',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF475569)),
                  ),
                  Icon(Icons.trending_up_rounded, color: Color(0xFF10B981), size: 20),
                ],
              ),
              const SizedBox(height: 16),
              ParentProgressChart(
                tytPoints: tytPoints,
                aytPoints: aytPoints,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // TYT Trials
        if (tytExams.isNotEmpty) ...[
          _buildExamTypeSection(context, 'TYT Denemeleri', tytExams, const Color(0xFF7C3AED)),
          const SizedBox(height: 12),
        ],

        // AYT Trials
        if (aytExams.isNotEmpty) ...[
          _buildExamTypeSection(context, 'AYT Denemeleri', aytExams, const Color(0xFF1D4ED8)),
        ],

        if (tytExams.isEmpty && aytExams.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: const Center(
              child: Text(
                'Henüz deneme kaydedilmemiş.',
                style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildExamTypeSection(BuildContext context, String title, List<TrialExamProgress> exams, Color color) {
    final nets = exams.map((e) => e.totalScore).toList();
    final avgNet = nets.isEmpty ? 0.0 : nets.reduce((a, b) => a + b) / nets.length;
    final maxNet = nets.isEmpty ? 0.0 : nets.reduce((a, b) => a > b ? a : b);
    final minNet = nets.isEmpty ? 0.0 : nets.reduce((a, b) => a < b ? a : b);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: color.withOpacity(0.06),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Icon(Icons.assignment_rounded, color: color, size: 18),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: color),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${exams.length} deneme',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Row(
              children: [
                _buildMiniStat('Ortalama', _formatNet(avgNet), color),
                const SizedBox(width: 8),
                _buildMiniStat('En Yüksek', _formatNet(maxNet), const Color(0xFF10B981)),
                const SizedBox(width: 8),
                _buildMiniStat('En Düşük', _formatNet(minNet), const Color(0xFFF59E0B)),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          ...exams.asMap().entries.map((entry) {
            final idx = entry.key;
            final exam = entry.value;
            final isLast = idx == exams.length - 1;
            final prevNet = idx > 0 ? exams[idx - 1].totalScore : null;
            final change = prevNet != null ? exam.totalScore - prevNet : null;

            return Column(
              children: [
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _showExamDetail(context, exam, color),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                '${idx + 1}',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: color),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  exam.dateLabel.isNotEmpty ? exam.dateLabel : 'Deneme ${idx + 1}',
                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF1E293B)),
                                ),
                                if (change != null)
                                  Row(
                                    children: [
                                      Icon(
                                        change >= 0 ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                                        size: 12,
                                        color: change >= 0 ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                                      ),
                                      const SizedBox(width: 2),
                                      Text(
                                        '${change >= 0 ? '+' : ''}${_formatNet(change)} öncekinden',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: change >= 0 ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                if (exam.subjectScores.isNotEmpty)
                                  Text(
                                    'Ayrıntı için dokun →',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: color.withOpacity(0.6),
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: color.withOpacity(0.2)),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  _formatNet(exam.totalScore),
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: color),
                                ),
                                Text(
                                  'net',
                                  style: TextStyle(fontSize: 10, color: color.withOpacity(0.7), fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (!isLast) const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF1F5F9)),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.15)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: color),
            ),
            Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
          ],
        ),
      ),
    );
  }

  void _showExamDetail(BuildContext context, TrialExamProgress initialExam, Color color) {
    final detailFuture = context.read<ParentProvider>().getTrialExamDetail(initialExam.id);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, scrollController) => FutureBuilder<TrialExamProgress?>(
          future: detailFuture,
          builder: (context, snapshot) {
            final isLoading = snapshot.connectionState == ConnectionState.waiting;
            final exam = snapshot.data ?? initialExam;

            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 0),
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [color.withOpacity(0.85), color.withOpacity(0.6)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                exam.dateLabel.isNotEmpty ? exam.dateLabel : 'Deneme',
                                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.25),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                exam.examType,
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            _buildHeaderStat(label: 'Toplam Net', value: _formatNet(exam.totalScore), icon: Icons.analytics_rounded),
                            const SizedBox(width: 10),
                            if (exam.subjectScores.isNotEmpty) ...[
                              _buildHeaderStat(
                                label: 'Toplam Doğru',
                                value: exam.subjectScores.fold(0, (sum, s) => sum + s.correctAnswers).toString(),
                                icon: Icons.check_circle_outline_rounded,
                                color: const Color(0xFF86EFAC),
                              ),
                              const SizedBox(width: 10),
                              _buildHeaderStat(
                                label: 'Toplam Yanlış',
                                value: exam.subjectScores.fold(0, (sum, s) => sum + s.wrongAnswers).toString(),
                                icon: Icons.cancel_outlined,
                                color: const Color(0xFFFCA5A5),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (exam.subjectScores.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                      child: Row(
                        children: [
                          Icon(Icons.menu_book_rounded, size: 16, color: color),
                          const SizedBox(width: 6),
                          const Text(
                            'Ders Bazlı Sonuçlar',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1E293B)),
                          ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: isLoading
                        ? const Center(child: CircularProgressIndicator(color: Color(0xFF1E3A8A)))
                        : exam.subjectScores.isEmpty
                            ? Center(child: Text('Ders verisi bulunamadı', style: TextStyle(color: Colors.grey[500])))
                            : ListView.separated(
                                controller: scrollController,
                                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                                itemCount: exam.subjectScores.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 10),
                                itemBuilder: (context, i) {
                                  final subject = exam.subjectScores[i];
                                  return _buildSubjectScoreCard(subject, color);
                                },
                              ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeaderStat({required String label, required String value, required IconData icon, Color? color}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: color ?? Colors.white, size: 18),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
            Text(label, style: TextStyle(fontSize: 10, color: Colors.white.withOpacity(0.85)), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildSubjectScoreCard(SubjectScoreInfo subject, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(subject.subjectName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1E293B))),
                  const SizedBox(height: 2),
                  Text(subject.subjectShortName, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: color.withOpacity(0.3)),
                ),
                child: Text(_formatNet(subject.netScore), style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildSubjectStat('Doğru', subject.correctAnswers.toString(), const Color(0xFF10B981)),
              _buildSubjectStat('Yanlış', subject.wrongAnswers.toString(), const Color(0xFFEF4444)),
              _buildSubjectStat('Boş', subject.emptyAnswers.toString(), const Color(0xFF94A3B8)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
      ],
    );
  }

  String _formatNet(double net) {
    if (net == net.roundToDouble()) return net.toStringAsFixed(0);
    final s2 = net.toStringAsFixed(2);
    if (s2.endsWith('0')) return net.toStringAsFixed(1);
    return s2;
  }

}
