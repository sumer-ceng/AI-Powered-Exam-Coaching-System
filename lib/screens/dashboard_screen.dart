import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/program_provider.dart';
import '../providers/pomodoro_provider.dart';
import 'pomodoro_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          // Header with gradient (similar to exams screen)
          _buildHeader(),
          
          // Content
          Expanded(
            child: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Streak ve XP kartları
          Row(
            children: [
              Expanded(child: _StreakCard(days: 7)),
              const SizedBox(width: 12),
              Expanded(child: _XPCard(xp: 1250)),
            ],
          ),
          const SizedBox(height: 24),
          
          // Günlük hedef
                  Consumer<ProgramProvider>(
                    builder: (context, programProvider, child) {
                      return _DailyGoalCard(programProvider: programProvider);
                    },
                  ),
                  const SizedBox(height: 24),
                  
                  // Günün Programı
                  Consumer<ProgramProvider>(
                    builder: (context, programProvider, child) {
                      final todaySessions = programProvider.todaysSessions;
                      
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Günün Programı',
                                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                              ),
                              Text(
                                programProvider.todayName,
                                style: const TextStyle(
                                  fontSize: 16, 
                                  color: Colors.grey,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (todaySessions.isEmpty)
                            _EmptyProgramCard()
                          else
                            ...todaySessions.asMap().entries.map((entry) {
                              final index = entry.key;
                              final session = entry.value;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _TodaySessionCard(
                                  session: session,
                                  onTap: () {
                                    if (!session.isCompleted) {
                                      // Pomodoro'ya git
                                      final pomodoroProvider = Provider.of<PomodoroProvider>(context, listen: false);
                                      pomodoroProvider.startStudySession(
                                        session, 
                                        index, 
                                        programProvider.todayName
                                      );
                                      
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => const PomodoroScreen(),
                                        ),
                                      ).then((_) {
                                        // Pomodoro'dan döndüğünde XP güncellenecek
                                        // Provider otomatik olarak notifyListeners çağıracak
                                      });
                                    } else {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('${session.subject} - ${session.topic} zaten tamamlandı!'),
                                          backgroundColor: Colors.green,
                                        ),
                                      );
                                    }
                                  },
                                ),
                              );
                            }).toList(),
                        ],
                      );
                    },
                  ),
          const SizedBox(height: 24),
          
                  // AI Önerileri
                  Consumer<ProgramProvider>(
                    builder: (context, programProvider, child) {
                      final recommendations = programProvider.todayRecommendations;
                      
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
          const Text(
                            'AI Önerileri',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
                          ...recommendations.map((recommendation) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _SuggestionCard(
                              title: recommendation.title,
                              description: recommendation.description,
                              time: '${recommendation.estimatedTime} dk',
                              color: recommendation.priorityColor,
                              priority: recommendation.priority,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('${recommendation.title} başlatılıyor...'),
                                    backgroundColor: recommendation.priorityColor,
                                  ),
                                );
                              },
                            ),
                          )).toList(),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Consumer<ProgramProvider>(
      builder: (context, programProvider, child) {
        final todayProgress = programProvider.todayProgress;
        final progressPercentage = (todayProgress * 100).toInt();
        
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
                "CoMentor'e Hoş Geldin!",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Bugün ${programProvider.todaysSessions.length} görevin var',
                style: const TextStyle(fontSize: 16, color: Colors.white70),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _StatCard(
                    icon: Icons.local_fire_department, 
                    label: 'Streak', 
                    value: '${programProvider.currentStreak} gün'
                  )),
                  const SizedBox(width: 12),
                  Expanded(child: _StatCard(
                    icon: Icons.star, 
                    label: 'XP', 
                    value: '${programProvider.totalXP}'
              )),
              const SizedBox(width: 12),
                  Expanded(child: _StatCard(
                    icon: Icons.emoji_events, 
                    label: 'Günlük Hedef', 
                    value: '$progressPercentage%'
              )),
            ],
          ),
            ],
          ),
        );
      },
    );
  }
}

// Duolingo tarzı istatistik kartı (exams_screen'den)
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

// Duolingo tarzı streak kartı
class _StreakCard extends StatelessWidget {
  final int days;

  const _StreakCard({required this.days});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(Icons.local_fire_department, color: Colors.orange, size: 32),
          const SizedBox(height: 8),
          Text(
            '$days',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.orange,
            ),
          ),
          const Text(
            'Gün Streak',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

// Duolingo tarzı XP kartı
class _XPCard extends StatelessWidget {
  final int xp;

  const _XPCard({required this.xp});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(Icons.star, color: Colors.blue, size: 32),
          const SizedBox(height: 8),
          Text(
            '$xp',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
          const Text(
            'XP',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

// Program tabanlı günlük hedef kartı
class _DailyGoalCard extends StatelessWidget {
  final ProgramProvider programProvider;
  
  const _DailyGoalCard({required this.programProvider});

  @override
  Widget build(BuildContext context) {
    final progress = programProvider.todayProgress;
    final progressPercentage = (progress * 100).toInt();
    final completedSessions = programProvider.completedTodaySessions.length;
    final totalSessions = programProvider.todaysSessions.length;
    final completedMinutes = programProvider.completedTodayMinutes;
    final totalMinutes = programProvider.totalTodayMinutes;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Günlük Hedef',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: progress >= 1.0 
                      ? const Color(0xFF58CC02).withOpacity(0.1)
                      : const Color(0xFF1CB0F6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  progress >= 1.0 ? 'Tamamlandı!' : 'Devam ediyor...',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: progress >= 1.0 
                        ? const Color(0xFF58CC02)
                        : const Color(0xFF1CB0F6),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.grey.withOpacity(0.3),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    progress >= 1.0 
                        ? const Color(0xFF58CC02)
                        : const Color(0xFF1CB0F6),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$progressPercentage%',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$completedSessions/$totalSessions görev tamamlandı',
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$completedMinutes/$totalMinutes dakika çalışıldı',
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
              if (progress >= 1.0)
                const Icon(
                  Icons.check_circle,
                  color: Color(0xFF58CC02),
                  size: 24,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// Duolingo tarzı hızlı başlatma kartı
class _QuickStartCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;
  final VoidCallback? onTap;

  const _QuickStartCard({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 32),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Bugünün oturum kartı
class _TodaySessionCard extends StatelessWidget {
  final StudySession session;
  final VoidCallback? onTap;

  const _TodaySessionCard({
    required this.session,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: session.isCompleted 
                ? const Color(0xFF58CC02).withOpacity(0.3)
                : session.color.withOpacity(0.3),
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
                color: session.isCompleted 
                    ? const Color(0xFF58CC02).withOpacity(0.1)
                    : session.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                session.isCompleted ? Icons.check_circle : session.icon,
                color: session.isCompleted 
                    ? const Color(0xFF58CC02)
                    : session.color,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    session.subject,
                    style: TextStyle(
                      fontSize: 16, 
                      fontWeight: FontWeight.bold,
                      color: session.isCompleted ? Colors.grey : Colors.black,
                      decoration: session.isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    session.topic,
                    style: TextStyle(
                      color: session.isCompleted ? Colors.grey : Colors.black54, 
                      fontSize: 14,
                      decoration: session.isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.access_time, size: 12, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        '${session.duration} dk',
                        style: const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: session.color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          session.difficulty,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: session.color,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (session.isCompleted)
              const Icon(
                Icons.check_circle,
                color: Color(0xFF58CC02),
                size: 24,
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: session.color,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Başlat',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// Boş program kartı
class _EmptyProgramCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            Icons.free_breakfast,
            size: 48,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Bugün dinlenme günü!',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Yarın için programını hazırla veya eski konuları tekrar et',
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// AI öneri kartı
class _SuggestionCard extends StatelessWidget {
  final String title;
  final String description;
  final String time;
  final Color color;
  final String? priority;
  final VoidCallback? onTap;

  const _SuggestionCard({
    required this.title,
    required this.description,
    required this.time,
    required this.color,
    this.priority,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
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
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.lightbulb, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                    title,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                      if (priority != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            priority!,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: color,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                time,
                style: TextStyle(color: color, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}