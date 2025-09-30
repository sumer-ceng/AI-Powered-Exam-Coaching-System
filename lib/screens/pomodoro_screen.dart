import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pomodoro_provider.dart';
import '../providers/program_provider.dart';

class PomodoroScreen extends StatelessWidget {
  const PomodoroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          // Header
          _buildHeader(),
          
          // Ana içerik
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Pomodoro Timer
                  _buildPomodoroTimer(),
                  const SizedBox(height: 24),
                  
                  // Kontrol butonları
                  _buildControlButtons(),
                  const SizedBox(height: 24),
                  
                  // İstatistikler
                  _buildStatistics(),
                  const SizedBox(height: 24),
                  
                  // Bugün tamamlanan oturumlar
                  _buildTodayCompletedSessions(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Consumer<PomodoroProvider>(
      builder: (context, pomodoroProvider, child) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 48, 16, 20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                pomodoroProvider.currentPhase.color,
                pomodoroProvider.currentPhase.color.withOpacity(0.8),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  Expanded(
                    child: Text(
                      pomodoroProvider.currentPhase.displayName,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      // İstatistikler modal'ı göster
                      _showStatisticsModal(context);
                    },
                    icon: const Icon(Icons.analytics, color: Colors.white),
                  ),
                ],
              ),
              if (pomodoroProvider.currentStudySession != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        pomodoroProvider.currentStudySession!.subject,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        pomodoroProvider.currentStudySession!.topic,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildPomodoroTimer() {
    return Consumer<PomodoroProvider>(
      builder: (context, pomodoroProvider, child) {
        return Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              // Timer circle
              SizedBox(
                width: 220,
                height: 220,
                child: Stack(
                  children: [
                    // Background circle
                    Container(
                      width: 220,
                      height: 220,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: pomodoroProvider.currentPhase.color.withOpacity(0.1),
                      ),
                    ),
                    // Progress circle
                    SizedBox(
                      width: 220,
                      height: 220,
                      child: CircularProgressIndicator(
                        value: 1.0 - pomodoroProvider.progress,
                        strokeWidth: 8,
                        backgroundColor: Colors.grey.withOpacity(0.2),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          pomodoroProvider.currentPhase.color,
                        ),
                      ),
                    ),
                    // Timer text
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            pomodoroProvider.currentPhase.icon,
                            size: 32,
                            color: pomodoroProvider.currentPhase.color,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            pomodoroProvider.formattedTime,
                            style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: pomodoroProvider.currentPhase.color,
                            ),
                          ),
                          if (pomodoroProvider.currentPhase == PomodoroPhase.work &&
                              pomodoroProvider.sessionXP > 0)
                            Text(
                              '${pomodoroProvider.sessionXP} XP',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Session info
              if (pomodoroProvider.currentPhase == PomodoroPhase.work) ...[
                Text(
                  'Oturum ${pomodoroProvider.completedSessions + 1}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${pomodoroProvider.completedSessions} pomodoro tamamlandı',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),
              ] else ...[
                Text(
                  'Mola Zamanı!',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: pomodoroProvider.currentPhase.color,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Biraz dinlen ve sonra devam et',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildControlButtons() {
    return Consumer2<PomodoroProvider, ProgramProvider>(
      builder: (context, pomodoroProvider, programProvider, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Başlat/Duraklat butonu
            if (!pomodoroProvider.isRunning)
              _ControlButton(
                icon: pomodoroProvider.isPaused ? Icons.play_arrow : Icons.play_arrow,
                label: pomodoroProvider.isPaused ? 'Devam Et' : 'Başla',
                color: pomodoroProvider.currentPhase.color,
                onTap: () => pomodoroProvider.startTimer(),
              )
            else
              _ControlButton(
                icon: Icons.pause,
                label: 'Duraklat',
                color: Colors.orange,
                onTap: () => pomodoroProvider.pauseTimer(),
              ),
            
            // Durdur butonu
            _ControlButton(
              icon: Icons.stop,
              label: 'Durdur',
              color: Colors.red,
              onTap: () => pomodoroProvider.stopTimer(),
            ),
            
            // Tamamla butonu (sadece çalışma fazında)
            if (pomodoroProvider.currentPhase == PomodoroPhase.work &&
                pomodoroProvider.currentStudySession != null)
              _ControlButton(
                icon: Icons.check_circle,
                label: 'Tamamla',
                color: const Color(0xFF58CC02),
                onTap: () {
                  pomodoroProvider.completeCurrentSession(programProvider);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '${pomodoroProvider.currentStudySession!.subject} dersi tamamlandı! +${pomodoroProvider.sessionXP} XP',
                      ),
                      backgroundColor: const Color(0xFF58CC02),
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }

  Widget _buildStatistics() {
    return Consumer<PomodoroProvider>(
      builder: (context, pomodoroProvider, child) {
        final stats = pomodoroProvider.getStatistics();
        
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
              const Text(
                'Bugünkü İstatistikler',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.timer,
                      label: 'Pomodoro',
                      value: '${stats['todayPomodoros']}',
                      color: const Color(0xFF58CC02),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.star,
                      label: 'XP Kazanıldı',
                      value: '${stats['todayXP']}',
                      color: const Color(0xFFFF9600),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.access_time,
                      label: 'Çalışma Süresi',
                      value: '${stats['totalStudyTime']} dk',
                      color: const Color(0xFF1CB0F6),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.trending_up,
                      label: 'Ortalama XP',
                      value: '${stats['averageXPPerSession']}',
                      color: const Color(0xFFCE82FF),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTodayCompletedSessions() {
    return Consumer<PomodoroProvider>(
      builder: (context, pomodoroProvider, child) {
        final completedSessions = pomodoroProvider.getTodayCompletedSessions();
        
        if (completedSessions.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(24),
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
              children: [
                Icon(
                  Icons.timer_outlined,
                  size: 48,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'Henüz pomodoro tamamlanmadı',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'İlk çalışma oturumunu başlat!',
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          );
        }
        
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
              const Text(
                'Bugün Tamamlanan Oturumlar',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ...completedSessions.map((completed) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _CompletedSessionCard(completed: completed),
              )).toList(),
            ],
          ),
        );
      },
    );
  }

  void _showStatisticsModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Detaylı İstatistikler',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: Consumer<PomodoroProvider>(
                    builder: (context, pomodoroProvider, child) {
                      final weeklyStats = pomodoroProvider.getWeeklyStats();
                      
                      return ListView(
                        controller: scrollController,
                        padding: const EdgeInsets.all(16),
                        children: [
                          // Haftalık grafik
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.grey[50],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Bu Hafta',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: weeklyStats.entries.map((entry) {
                                    final height = (entry.value * 20.0).clamp(4.0, 100.0);
                                    return Column(
                                      children: [
                                        Text(
                                          '${entry.value}',
                                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 4),
                                        Container(
                                          width: 24,
                                          height: height,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF58CC02),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          entry.key,
                                          style: const TextStyle(fontSize: 10),
                                        ),
                                      ],
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ControlButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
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
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _CompletedSessionCard extends StatelessWidget {
  final CompletedPomodoro completed;

  const _CompletedSessionCard({required this.completed});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: completed.session.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              completed.session.icon,
              color: completed.session.color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  completed.session.subject,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  completed.session.topic,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '+${completed.xpEarned} XP',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
              ),
              Text(
                '${completed.completedAt.hour.toString().padLeft(2, '0')}:${completed.completedAt.minute.toString().padLeft(2, '0')}',
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
