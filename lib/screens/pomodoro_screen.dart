import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math' as math;
import '../providers/pomodoro_provider.dart';
import '../theme/app_theme.dart';

class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late AnimationController _fadeController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    )..forward();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PomodoroProvider>(
      builder: (context, provider, child) {
        final phaseColor = _getPhaseColor(provider.currentPhase);
        
        return Scaffold(
          backgroundColor: AppTheme.surfaceLight,
          body: FadeTransition(
            opacity: _fadeController,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    phaseColor.withOpacity(0.1),
                    AppTheme.surfaceLight,
                  ],
                ),
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    _buildHeader(context, provider, phaseColor),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(AppTheme.spacingLg),
                        child: Column(
                          children: [
                            const SizedBox(height: 20),
                            _buildTimerSection(provider, phaseColor),
                            const SizedBox(height: 40),
                            _buildControls(context, provider, phaseColor),
                            const SizedBox(height: 40),
                            _buildStatsSection(provider),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Color _getPhaseColor(PomodoroPhase phase) {
    switch (phase) {
      case PomodoroPhase.work:
        return AppTheme.accentPurple;
      case PomodoroPhase.shortBreak:
        return AppTheme.accentGreen;
      case PomodoroPhase.longBreak:
        return AppTheme.accentBlue;
    }
  }

  Widget _buildHeader(BuildContext context, PomodoroProvider provider, Color phaseColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // Back button
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              boxShadow: AppTheme.softShadow,
            ),
            child: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back_rounded, size: 22),
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(width: 16),
          // Title
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  provider.currentPhase.displayName,
                  style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary),
                ),
                if (provider.activeSession != null)
                  Text(
                    provider.activeSession!.subjectName ?? 'Çalışma',
                    style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                  )
                else if (provider.currentStudySession != null)
                  Text(
                    provider.currentStudySession!.subject,
                    style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                  ),
              ],
            ),
          ),
          // Session counter
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [phaseColor, phaseColor.withOpacity(0.8)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: AppTheme.glowShadow(phaseColor),
            ),
            child: Row(
              children: [
                const Icon(Icons.local_fire_department_rounded, 
                    color: Colors.white, size: 16),
                const SizedBox(width: 6),
                Text(
                  '${provider.completedSessions}/8',
                  style: AppTheme.bodyMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimerSection(PomodoroProvider provider, Color phaseColor) {
    final isBreak = provider.currentPhase != PomodoroPhase.work;
    
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        final scale = provider.isRunning ? _pulseAnimation.value : 1.0;
        return Transform.scale(
          scale: scale,
          child: Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: phaseColor.withOpacity(0.15),
                  blurRadius: 40,
                  offset: const Offset(0, 20),
                ),
                BoxShadow(
                  color: phaseColor.withOpacity(0.1),
                  blurRadius: 80,
                  spreadRadius: 10,
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Progress ring
                SizedBox(
                  width: 260,
                  height: 260,
                  child: CustomPaint(
                    painter: _TimerPainter(
                      progress: 1.0 - provider.progress,
                      color: phaseColor,
                      backgroundColor: AppTheme.surfaceLight,
                    ),
                  ),
                ),
                // Content
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: phaseColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        provider.currentPhase.icon,
                        size: 32,
                        color: phaseColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      provider.formattedTime,
                      style: TextStyle(
                        fontSize: 56,
                        fontWeight: FontWeight.w800,
                        color: phaseColor,
                        letterSpacing: 4,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (isBreak)
                      _buildStatusChip('Mola Zamanı 🧘', AppTheme.accentGreen)
                    else if (provider.activeSession != null && 
                             provider.activeSession!.xpEarned > 0)
                      _buildStatusChip(
                        '+${provider.activeSession!.xpEarned} XP ✨',
                        AppTheme.accentOrange,
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: AppTheme.bodySmall.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildControls(BuildContext context, PomodoroProvider provider, Color phaseColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Play/Pause button
        if (!provider.isRunning)
          _ModernControlButton(
            icon: Icons.play_arrow_rounded,
            label: provider.isPaused ? 'Devam' : 'Başla',
            gradient: LinearGradient(colors: [phaseColor, phaseColor.withOpacity(0.8)]),
            onTap: () => provider.startTimer(),
            size: 100,
          )
        else
          _ModernControlButton(
            icon: Icons.pause_rounded,
            label: 'Duraklat',
            gradient: const LinearGradient(
              colors: [AppTheme.accentOrange, Color(0xFFFF8C00)],
            ),
            onTap: () => provider.pauseTimer(),
            size: 100,
          ),
        const SizedBox(width: 20),
        // Stop button
        _ModernControlButton(
          icon: Icons.stop_rounded,
          label: 'Durdur',
          isSecondary: true,
          onTap: () => provider.stopTimer(),
          size: 70,
        ),
      ],
    );
  }

  Widget _buildStatsSection(PomodoroProvider provider) {
    final apiStats = provider.stats;
    final localStats = provider.getStatistics();
    
    final todayPomodoros = apiStats?.todaySessions ?? localStats['todayPomodoros'] ?? 0;
    final totalStudyTime = apiStats?.totalMinutesStudied ?? localStats['totalStudyTime'] ?? 0;
    final todayXP = apiStats?.totalXpEarned ?? localStats['todayXP'] ?? 0;
    
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingLg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        children: [
          Expanded(
            child: _StatCard(
              icon: Icons.timer_rounded,
              value: '$todayPomodoros',
              label: 'Pomodoro',
              color: AppTheme.accentGreen,
            ),
          ),
          _buildDivider(),
          Expanded(
            child: _StatCard(
              icon: Icons.schedule_rounded,
              value: '${totalStudyTime ~/ 60}s ${totalStudyTime % 60}dk',
              label: 'Çalışma',
              color: AppTheme.accentBlue,
            ),
          ),
          _buildDivider(),
          Expanded(
            child: _StatCard(
              icon: Icons.star_rounded,
              value: '$todayXP',
              label: 'XP',
              color: AppTheme.accentOrange,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 1,
      height: 50,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      color: AppTheme.surfaceLight,
    );
  }
}

// Custom Timer Painter
class _TimerPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color backgroundColor;

  _TimerPainter({
    required this.progress,
    required this.color,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 10.0;

    // Background circle
    final bgPaint = Paint()
      ..color = backgroundColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius - strokeWidth / 2, bgPaint);

    // Progress arc
    final progressPaint = Paint()
      ..shader = SweepGradient(
        colors: [color.withOpacity(0.3), color],
        startAngle: 0,
        endAngle: math.pi * 2,
        transform: const GradientRotation(-math.pi / 2),
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _TimerPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

// Modern Control Button
class _ModernControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final LinearGradient? gradient;
  final VoidCallback onTap;
  final double size;
  final bool isSecondary;

  const _ModernControlButton({
    required this.icon,
    required this.label,
    this.gradient,
    required this.onTap,
    required this.size,
    this.isSecondary = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isSecondary) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: AppTheme.textMuted.withOpacity(0.3)),
            boxShadow: AppTheme.softShadow,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppTheme.textSecondary, size: 24),
              const SizedBox(height: 2),
              Text(
                label,
                style: AppTheme.caption.copyWith(color: AppTheme.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: gradient,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: (gradient?.colors.first ?? AppTheme.accentPurple).withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 36),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTheme.caption.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Stat Card
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(height: 10),
        Text(
          value,
          style: AppTheme.bodyLarge.copyWith(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTheme.caption.copyWith(color: AppTheme.textSecondary),
        ),
      ],
    );
  }
}
