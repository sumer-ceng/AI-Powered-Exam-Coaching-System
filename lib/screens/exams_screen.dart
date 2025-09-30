import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/trial_provider.dart';
import '../models/trial_result.dart';
import 'add_trial_screen.dart';

class ExamsScreen extends StatefulWidget {
  const ExamsScreen({super.key});

  @override
  State<ExamsScreen> createState() => _ExamsScreenState();
}

class _ExamsScreenState extends State<ExamsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    
    // Load trials and add sample data if needed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<TrialProvider>(context, listen: false);
      provider.loadTrials().then((_) => provider.addSampleData());
    });
  }
  
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          // Header with stats
          _buildHeader(),
          
          // Tab bar
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              labelColor: const Color(0xFFCE82FF),
              unselectedLabelColor: Colors.grey,
              indicatorColor: const Color(0xFFCE82FF),
              tabs: const [
                Tab(icon: Icon(Icons.list), text: 'Denemeler'),
                Tab(icon: Icon(Icons.trending_up), text: 'Grafik'),
                Tab(icon: Icon(Icons.analytics), text: 'Analiz'),
              ],
            ),
          ),
          
          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTrialsTab(),
                _buildChartsTab(),
                _buildAnalysisTab(),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddTrialScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Yeni Deneme'),
        backgroundColor: const Color(0xFF58CC02),
        foregroundColor: Colors.white,
      ),
    );
  }
  
  Widget _buildHeader() {
    return Consumer<TrialProvider>(
      builder: (context, provider, child) {
        final trials = provider.sortedTrials;
        final averageScores = provider.getAverageScores();
        final totalProgress = provider.getTotalProgress();
        
        int improvement = 0;
        if (totalProgress.length >= 2) {
          final recent = totalProgress.last.value;
          final previous = totalProgress[totalProgress.length - 2].value;
          improvement = recent - previous;
        }
        
        double avgTotal = 0;
        if (averageScores.isNotEmpty) {
          avgTotal = averageScores.values.reduce((a, b) => a + b);
        }
        
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 48, 16, 20),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFCE82FF), Color(0xFF9C27B0)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Deneme Analizi',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                trials.isEmpty 
                  ? 'Henüz deneme eklenmemiş'
                  : '${trials.length} deneme • Ortalama ${avgTotal.toStringAsFixed(1)} net',
                style: const TextStyle(fontSize: 16, color: Colors.white70),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _StatCard(
                    icon: Icons.trending_up, 
                    label: 'Son Değişim', 
                    value: improvement > 0 ? '+$improvement' : '$improvement'
                  )),
                  const SizedBox(width: 12),
                  Expanded(child: _StatCard(
                    icon: Icons.quiz, 
                    label: 'Toplam Deneme', 
                    value: '${trials.length}'
                  )),
                  const SizedBox(width: 12),
                  Expanded(child: _StatCard(
                    icon: Icons.emoji_events, 
                    label: 'En Yüksek', 
                    value: trials.isEmpty ? '0' : '${trials.map((t) => t.totalScore).reduce((a, b) => a > b ? a : b)}'
                  )),
                ],
              ),
              const SizedBox(height: 16),
              _buildFilterChips(provider),
            ],
          ),
        );
      },
    );
  }
  
  Widget _buildFilterChips(TrialProvider provider) {
    return Row(
      children: [
        FilterChip(
          label: const Text('TYT'),
          selected: provider.selectedTrialType == 'TYT',
          onSelected: (selected) {
            provider.setSelectedTrialType(selected ? 'TYT' : null);
          },
          backgroundColor: Colors.white.withOpacity(0.2),
          selectedColor: Colors.white.withOpacity(0.3),
          labelStyle: const TextStyle(color: Colors.white),
        ),
        const SizedBox(width: 8),
        FilterChip(
          label: const Text('AYT'),
          selected: provider.selectedTrialType == 'AYT',
          onSelected: (selected) {
            provider.setSelectedTrialType(selected ? 'AYT' : null);
          },
          backgroundColor: Colors.white.withOpacity(0.2),
          selectedColor: Colors.white.withOpacity(0.3),
          labelStyle: const TextStyle(color: Colors.white),
        ),
      ],
    );
  }
  
  Widget _buildTrialsTab() {
    return Consumer<TrialProvider>(
      builder: (context, provider, child) {
        final trials = provider.sortedTrials;
        
        if (trials.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.quiz_outlined,
                  size: 64,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'Henüz deneme eklenmemiş',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'İlk denemenizi eklemek için + butonuna tıklayın',
                  style: TextStyle(
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          );
        }
        
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: trials.length,
          itemBuilder: (context, index) {
            final trial = trials[index];
            final previousTrial = index < trials.length - 1 ? trials[index + 1] : null;
            final isImproved = previousTrial != null && trial.totalScore > previousTrial.totalScore;
            
            return _ExamCard(
              trial: trial,
              isImproved: isImproved,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AddTrialScreen(existingTrial: trial),
                  ),
                );
              },
              onDelete: () => _deleteTrial(context, trial),
            );
          },
        );
      },
    );
  }
  
  Widget _buildChartsTab() {
    return Consumer<TrialProvider>(
      builder: (context, provider, child) {
        final trials = provider.sortedTrials;
        
        if (trials.isEmpty) {
          return const Center(
            child: Text(
              'Grafik görüntülemek için en az 1 deneme ekleyin',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }
        
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildTotalProgressChart(provider),
              const SizedBox(height: 20),
              _buildSubjectComparisonChart(provider),
              const SizedBox(height: 20),
              _buildSubjectProgressCharts(provider),
            ],
          ),
        );
      },
    );
  }
  
  Widget _buildAnalysisTab() {
    return Consumer<TrialProvider>(
      builder: (context, provider, child) {
        final trials = provider.sortedTrials;
        final averages = provider.getAverageScores();
        
        if (trials.isEmpty) {
          return const Center(
            child: Text(
              'Analiz görüntülemek için en az 1 deneme ekleyin',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }
        
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAverageScoresCard(averages),
              const SizedBox(height: 16),
              _buildProgressAnalysisCard(trials),
              const SizedBox(height: 16),
              _buildRecommendationsCard(averages),
            ],
          ),
        );
      },
    );
  }
  
  Widget _buildTotalProgressChart(TrialProvider provider) {
    final data = provider.getTotalProgress();
    if (data.length < 2) return const SizedBox();
    
    return Container(
      height: 300,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Toplam Net Gelişimi',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: true),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= data.length) return const Text('');
                        final date = data[index].key;
                        return Text('${date.day}/${date.month}');
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) => Text(value.toInt().toString()),
                    ),
                  ),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: true),
                lineBarsData: [
                  LineChartBarData(
                    spots: data.asMap().entries.map((entry) {
                      return FlSpot(entry.key.toDouble(), entry.value.value.toDouble());
                    }).toList(),
                    isCurved: true,
                    color: const Color(0xFF58CC02),
                    barWidth: 3,
                    dotData: const FlDotData(show: true),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSubjectComparisonChart(TrialProvider provider) {
    final averages = provider.getAverageScores();
    if (averages.isEmpty) return const SizedBox();
    
    final subjects = provider.selectedTrialType == 'TYT' 
        ? Subject.tytSubjects 
        : Subject.aytSubjects;
    
    return Container(
      height: 250,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ders Bazında Ortalama Performans',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: subjects.where((subject) => averages.containsKey(subject.name)).map((subject) {
                final avg = averages[subject.name]!;
                final percentage = avg / subject.maxQuestions;
                return _BarChartItem(
                  height: percentage,
                  label: subject.shortName,
                  value: avg.toStringAsFixed(1),
                  color: subject.color,
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSubjectProgressCharts(TrialProvider provider) {
    final subjects = provider.selectedTrialType == 'TYT' 
        ? Subject.tytSubjects 
        : Subject.aytSubjects;
    
    return Column(
      children: subjects.map((subject) {
        final data = provider.getSubjectProgress(subject.name);
        if (data.length < 2) return const SizedBox();
        
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          height: 200,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${subject.name} Gelişimi',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: LineChart(
                  LineChartData(
                    gridData: const FlGridData(show: false),
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            if (index < 0 || index >= data.length) return const Text('');
                            final date = data[index].key;
                            return Text('${date.day}/${date.month}', style: const TextStyle(fontSize: 10));
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) => Text(value.toInt().toString(), style: const TextStyle(fontSize: 10)),
                        ),
                      ),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: data.asMap().entries.map((entry) {
                          return FlSpot(entry.key.toDouble(), entry.value.value.toDouble());
                        }).toList(),
                        isCurved: true,
                        color: subject.color,
                        barWidth: 2,
                        dotData: const FlDotData(show: true),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
  
  Widget _buildAverageScoresCard(Map<String, double> averages) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ortalama Netler',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ...averages.entries.map((entry) => 
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(entry.key, style: const TextStyle(fontSize: 16)),
                  Text(
                    '${entry.value.toStringAsFixed(1)} net',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ).toList(),
        ],
      ),
    );
  }
  
  Widget _buildProgressAnalysisCard(List<TrialResult> trials) {
    final firstTrial = trials.last;
    final lastTrial = trials.first;
    final improvement = lastTrial.totalScore - firstTrial.totalScore;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Gelişim Analizi',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(
                improvement >= 0 ? Icons.trending_up : Icons.trending_down,
                color: improvement >= 0 ? const Color(0xFF58CC02) : Colors.red,
                size: 32,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${improvement >= 0 ? '+' : ''}$improvement net',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: improvement >= 0 ? const Color(0xFF58CC02) : Colors.red,
                      ),
                    ),
                    Text(
                      'İlk denemeye göre toplam değişim',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            improvement >= 0 
              ? 'Tebrikler! İlk denemenize göre ${improvement} net artış gösterdiniz.'
              : 'Son denemenizde ${improvement.abs()} net azalma var. Çalışma planınızı gözden geçirin.',
            style: const TextStyle(fontSize: 14),
          ),
        ],
      ),
    );
  }
  
  Widget _buildRecommendationsCard(Map<String, double> averages) {
    if (averages.isEmpty) return const SizedBox();
    
    final sortedSubjects = averages.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    
    final weakestSubject = sortedSubjects.first;
    final strongestSubject = sortedSubjects.last;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Öneriler',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning_amber, color: Colors.orange),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Gelişim Alanı',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${weakestSubject.key} dersine daha fazla odaklanın (Ort: ${weakestSubject.value.toStringAsFixed(1)})',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF58CC02).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF58CC02).withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: Color(0xFF58CC02)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Güçlü Yanınız',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${strongestSubject.key} dersinde başarılısınız (Ort: ${strongestSubject.value.toStringAsFixed(1)})',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  void _deleteTrial(BuildContext context, TrialResult trial) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Deneme Sil'),
        content: Text('${trial.name} adlı denemeyi silmek istediğinizden emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () {
              Provider.of<TrialProvider>(context, listen: false).deleteTrial(trial.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Deneme silindi'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            child: const Text('Sil', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

// Duolingo tarzı istatistik kartı
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatCard({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

// Duolingo tarzı bar chart öğesi
class _BarChartItem extends StatelessWidget {
  final double height;
  final String label;
  final String value;
  final Color color;

  const _BarChartItem({
    required this.height,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Container(
          width: 40,
          height: 100 * height.clamp(0.0, 1.0),
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

// Duolingo tarzı deneme kartı
class _ExamCard extends StatelessWidget {
  final TrialResult trial;
  final bool isImproved;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const _ExamCard({
    required this.trial,
    required this.isImproved,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final mainSubjects = trial.type == 'TYT' 
        ? ['Türkçe', 'Matematik', 'Fen Bilimleri', 'Sosyal Bilimler']
        : ['Matematik', 'Fizik', 'Kimya', 'Biyoloji'];
    
    final netText = mainSubjects
        .where((subject) => trial.scores.containsKey(subject))
        .take(3)
        .map((subject) => '${subject == 'Matematik' ? 'Mat' : 
                          subject == 'Fen Bilimleri' ? 'Fen' :
                          subject == 'Sosyal Bilimler' ? 'Sosyal' :
                          subject == 'Türkçe' ? 'Tr' : subject}: ${trial.scores[subject]}')
        .join(', ');
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isImproved ? const Color(0xFF58CC02) : Colors.grey.withOpacity(0.3),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isImproved 
                      ? const Color(0xFF58CC02) 
                      : const Color(0xFF1CB0F6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isImproved ? Icons.trending_up : Icons.analytics,
                  color: isImproved ? Colors.white : const Color(0xFF1CB0F6),
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trial.name,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${trial.date.day}/${trial.date.month}/${trial.date.year}',
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      netText,
                      style: const TextStyle(color: Colors.black54, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${trial.totalScore}',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isImproved ? const Color(0xFF58CC02) : Colors.grey,
                    ),
                  ),
                  const Text(
                    'Net',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  if (isImproved)
                    const Icon(
                      Icons.trending_up,
                      color: Color(0xFF58CC02),
                      size: 16,
                    ),
                ],
              ),
              if (onDelete != null) ...[
                const SizedBox(width: 8),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  iconSize: 20,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}


