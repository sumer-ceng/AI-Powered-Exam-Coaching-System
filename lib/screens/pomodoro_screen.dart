import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'dart:math' as math;
import 'dart:ui';
import '../providers/pomodoro_provider.dart';
import '../theme/app_theme.dart';
import '../models/trial_exam_models.dart';
import '../models/pomodoro_models.dart';

class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late AnimationController _fadeController;
  int _currentTabIndex = 0; // 0: Sayaç, 1: Bugünkü Program, 2: Analiz & Günlük

  // Form fields for setup (saved on screen)
  int? _selectedSubjectId;
  int _selectedDurationMinutes = 25;
  final TextEditingController _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    )..forward();

    // Load necessary data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<PomodoroProvider>(context, listen: false);
      if (provider.isRunning) {
        _pulseController.repeat(reverse: true);
      }
      _loadAllData();
    });
  }

  void _loadAllData() {
    final provider = Provider.of<PomodoroProvider>(context, listen: false);
    provider.loadStats();
    provider.loadHistory();
    provider.loadTodaySchedule();
    provider.loadWeeklySchedule();
    provider.loadSubjects();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _fadeController.dispose();
    _notesController.dispose();
    super.dispose();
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

  @override
  Widget build(BuildContext context) {
    return Consumer<PomodoroProvider>(
      builder: (context, provider, child) {
        final phaseColor = _getPhaseColor(provider.currentPhase);
        
        // Sync pulse animation with timer status
        if (provider.isRunning && !_pulseController.isAnimating) {
          _pulseController.repeat(reverse: true);
        } else if (!provider.isRunning && _pulseController.isAnimating) {
          _pulseController.stop();
        }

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
                    phaseColor.withOpacity(0.08),
                    AppTheme.surfaceLight,
                  ],
                ),
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    _buildHeader(context, provider, phaseColor),
                    _buildTabSelector(),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: _buildCurrentTabContent(provider, phaseColor),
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

  Widget _buildHeader(BuildContext context, PomodoroProvider provider, Color phaseColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Odaklanma Merkezi',
                  style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary, fontWeight: FontWeight.bold),
                ),
                Text(
                  provider.hasActiveOrPausedSession 
                      ? 'Aktif Oturum: ${provider.currentPhase.displayName}' 
                      : 'Zamanını verimli kullan',
                  style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [phaseColor, phaseColor.withOpacity(0.8)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: AppTheme.glowShadow(phaseColor),
            ),
            child: Row(
              children: [
                const Icon(Icons.local_fire_department_rounded, color: Colors.white, size: 16),
                const SizedBox(width: 4),
                Text(
                  '${provider.completedSessions} Seans',
                  style: AppTheme.bodySmall.copyWith(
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

  Widget _buildTabSelector() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: AppTheme.softShadow,
      ),
      child: Row(
        children: [
          _buildTabItem(0, 'Sayaç', Icons.timer_rounded),
          _buildTabItem(1, 'Program', Icons.calendar_today_rounded),
          _buildTabItem(2, 'Analiz & Günlük', Icons.bar_chart_rounded),
        ],
      ),
    );
  }

  Widget _buildTabItem(int index, String label, IconData icon) {
    final isSelected = _currentTabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _currentTabIndex = index;
          });
          HapticFeedback.lightImpact();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.accentPurple : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isSelected ? AppTheme.glowShadow(AppTheme.accentPurple) : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: isSelected ? Colors.white : AppTheme.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTheme.bodySmall.copyWith(
                  color: isSelected ? Colors.white : AppTheme.textSecondary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentTabContent(PomodoroProvider provider, Color phaseColor) {
    switch (_currentTabIndex) {
      case 0:
        return _buildTimerTab(provider, phaseColor);
      case 1:
        return _buildProgramTab(provider);
      case 2:
        return _buildAnalyticsTab(provider);
      default:
        return _buildTimerTab(provider, phaseColor);
    }
  }

  // ==========================================
  // TAB 1: SAYAÇ & SETUP
  // ==========================================
  Widget _buildTimerTab(PomodoroProvider provider, Color phaseColor) {
    if (provider.hasActiveOrPausedSession) {
      return _buildActiveTimerView(provider, phaseColor);
    } else {
      return _buildSetupConfigurator(provider);
    }
  }

  Widget _buildActiveTimerView(PomodoroProvider provider, Color phaseColor) {
    final screenWidth = MediaQuery.of(context).size.width;
    final timerDiameter = (screenWidth * 0.72).clamp(220.0, 290.0);
    final ringDiameter = timerDiameter - 16;
    
    // Subject Details
    String subjectName = 'Genel Odaklanma';
    Color subjectColor = phaseColor;
    String notes = '';
    
    if (provider.activeSession != null) {
      subjectName = provider.activeSession!.subjectName ?? 'Genel Odaklanma';
      if (provider.activeSession!.subjectId != null) {
        subjectColor = SubjectColors.getColor(subjectName);
      }
      notes = provider.activeSession!.notes ?? '';
    } else if (provider.currentStudySession != null) {
      subjectName = provider.currentStudySession!.subject;
      subjectColor = SubjectColors.getColor(subjectName);
      notes = provider.currentStudySession!.topic;
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(AppTheme.spacingLg),
      child: Column(
        children: [
          const SizedBox(height: 10),
          
          // Pulsing glowing timer
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              final scale = provider.isRunning ? _pulseAnimation.value : 1.0;
              return Transform.scale(
                scale: scale,
                child: Container(
                  width: timerDiameter,
                  height: timerDiameter,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: phaseColor.withOpacity(0.18),
                        blurRadius: 40,
                        offset: const Offset(0, 20),
                      ),
                      BoxShadow(
                        color: phaseColor.withOpacity(0.08),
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
                        width: ringDiameter,
                        height: ringDiameter,
                        child: CustomPaint(
                          painter: _TimerPainter(
                            progress: 1.0 - provider.progress,
                            color: phaseColor,
                            backgroundColor: AppTheme.surfaceLight,
                          ),
                        ),
                      ),
                      // Content inside
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: phaseColor.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              provider.currentPhase.icon,
                              size: 28,
                              color: phaseColor,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            provider.formattedTime,
                            style: TextStyle(
                              fontSize: 54,
                              fontWeight: FontWeight.w900,
                              color: phaseColor,
                              letterSpacing: 2,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(height: 6),
                          _buildStatusChip(
                            provider.currentPhase == PomodoroPhase.work 
                              ? 'Odaklanma Süresi' 
                              : 'Mola Zamanı',
                            phaseColor,
                            icon: provider.currentPhase == PomodoroPhase.work 
                              ? Icons.play_arrow_rounded 
                              : Icons.self_improvement_rounded,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          
          const SizedBox(height: 35),
          
          // Focus Details Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppTheme.spacingMd),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              border: Border.all(color: subjectColor.withOpacity(0.15), width: 1),
              boxShadow: AppTheme.softShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: subjectColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      subjectName,
                      style: AppTheme.bodyLarge.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    if (provider.currentPhase == PomodoroPhase.work)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.accentOrange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '+XP Etkin',
                          style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.accentOrange,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                if (notes.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  const Divider(height: 1),
                  const SizedBox(height: 10),
                  Text(
                    'Konu / Hedef:',
                    style: AppTheme.caption.copyWith(color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notes,
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.textPrimary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
          
          const SizedBox(height: 35),
          
          // Control Actions
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Play/Pause button
              if (!provider.isRunning)
                _ModernControlButton(
                  icon: Icons.play_arrow_rounded,
                  label: provider.isPaused ? 'Devam' : 'Başla',
                  gradient: LinearGradient(colors: [phaseColor, phaseColor.withOpacity(0.8)]),
                  onTap: () => provider.startTimer(),
                  size: 80,
                )
              else
                _ModernControlButton(
                  icon: Icons.pause_rounded,
                  label: 'Duraklat',
                  gradient: const LinearGradient(
                    colors: [AppTheme.accentOrange, Color(0xFFFF8C00)],
                  ),
                  onTap: () => provider.pauseTimer(),
                  size: 80,
                ),
              const SizedBox(width: 24),
              // Stop button
              _ModernControlButton(
                icon: Icons.stop_rounded,
                label: 'Durdur',
                isSecondary: true,
                onTap: () => _showStopConfirmation(context, provider),
                size: 65,
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String text, Color color, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: AppTheme.bodySmall.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // MINIMAL SETUP CONFIGURATOR
  Widget _buildSetupConfigurator(PomodoroProvider provider) {
    // Look up the selected subject name
    String subjectName = 'Genel Odaklanma';
    Color subjectColor = AppTheme.accentPurple;
    
    if (_selectedSubjectId != null) {
      final availableSubjects = provider.subjects.isNotEmpty 
          ? provider.subjects 
          : _getDefaultSubjectsFallback();
      try {
        final selectedSub = availableSubjects.firstWhere((s) => s.id == _selectedSubjectId);
        subjectName = selectedSub.name;
        subjectColor = SubjectColors.getColor(subjectName);
      } catch (_) {}
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingLg, vertical: 30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 10),
          // Clean focus stopwatch graphic
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: subjectColor.withOpacity(0.08),
              shape: BoxShape.circle,
              border: Border.all(color: subjectColor.withOpacity(0.1), width: 4),
            ),
            child: Icon(
              Icons.timer_outlined,
              size: 80,
              color: subjectColor,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Odaklanmaya Hazır Mısın?',
            textAlign: TextAlign.center,
            style: AppTheme.heading2.copyWith(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Kendine sessiz bir ortam yarat ve odaklanmaya başla.',
            textAlign: TextAlign.center,
            style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 35),
          
          // Selection summary card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppTheme.spacingMd),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              boxShadow: AppTheme.softShadow,
              border: Border.all(color: subjectColor.withOpacity(0.2), width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: subjectColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Çalışılacak Ders',
                            style: AppTheme.caption.copyWith(color: AppTheme.textSecondary),
                          ),
                          Text(
                            subjectName,
                            style: AppTheme.bodyLarge.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.schedule_rounded, color: AppTheme.textSecondary, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Odak Süresi',
                            style: AppTheme.caption.copyWith(color: AppTheme.textSecondary),
                          ),
                          Text(
                            '$_selectedDurationMinutes dakika',
                            style: AppTheme.bodyLarge.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (_notesController.text.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Divider(height: 1),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.edit_note_rounded, color: AppTheme.textSecondary, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hedef Notu',
                              style: AppTheme.caption.copyWith(color: AppTheme.textSecondary),
                            ),
                            Text(
                              _notesController.text,
                              style: AppTheme.bodyMedium.copyWith(
                                color: AppTheme.textPrimary,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Action buttons: "Ders Seç & Süre Ayarla"
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: subjectColor, width: 1.5),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
            ),
            onPressed: () => _showSettingsBottomSheet(context, provider),
            icon: Icon(Icons.settings_suggest_rounded, color: subjectColor),
            label: Text(
              'Ders & Süre Ayarla',
              style: AppTheme.bodyLarge.copyWith(
                color: subjectColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Action button: "Odaklanmayı Başlat"
          GestureDetector(
            onTap: () async {
              final activeSession = await provider.startManualSession(
                subjectId: _selectedSubjectId,
                durationMinutes: _selectedDurationMinutes,
                notes: _notesController.text,
              );
              
              if (activeSession != null) {
                // Refresh data
                _loadAllData();
              }
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [subjectColor, subjectColor.withOpacity(0.8)],
                ),
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                boxShadow: AppTheme.glowShadow(subjectColor),
              ),
              child: Center(
                child: provider.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.rocket_launch_rounded, color: Colors.white, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Odaklanmayı Başlat',
                            style: AppTheme.bodyLarge.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  void _showSettingsBottomSheet(BuildContext context, PomodoroProvider provider) {
    final availableSubjects = provider.subjects.isNotEmpty 
        ? provider.subjects 
        : _getDefaultSubjectsFallback();

    // Local temporary variables to hold user selections in the sheet
    int? tempSelectedSubjectId = _selectedSubjectId;
    int tempSelectedDurationMinutes = _selectedDurationMinutes;
    final TextEditingController tempNotesController = TextEditingController(text: _notesController.text);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setSheetState) {
            final activeColor = tempSelectedSubjectId != null
                ? SubjectColors.getColor(
                    availableSubjects.firstWhere((s) => s.id == tempSelectedSubjectId).name)
                : AppTheme.accentPurple;

            return ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppTheme.radiusXl),
                topRight: Radius.circular(AppTheme.radiusXl),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Container(
                  color: Colors.white.withOpacity(0.95),
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom + AppTheme.spacingLg,
                    left: AppTheme.spacingLg,
                    right: AppTheme.spacingLg,
                    top: AppTheme.spacingLg,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 5,
                          decoration: BoxDecoration(
                            color: AppTheme.textMuted.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Icon(Icons.settings_rounded, color: activeColor, size: 22),
                          const SizedBox(width: 8),
                          Text(
                            'Çalışma Ayarları',
                            style: AppTheme.heading2.copyWith(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      
                      Text(
                        'Ders Seçimi',
                        style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                      ),
                      const SizedBox(height: 10),
                      
                      // Horizontal list of subjects
                      SizedBox(
                        height: 75,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: availableSubjects.length + 1,
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              final isSelected = tempSelectedSubjectId == null;
                              return GestureDetector(
                                onTap: () {
                                  setSheetState(() {
                                    tempSelectedSubjectId = null;
                                  });
                                  HapticFeedback.lightImpact();
                                },
                                child: Container(
                                  width: 80,
                                  margin: const EdgeInsets.only(right: 8, bottom: 6, top: 4),
                                  decoration: BoxDecoration(
                                    color: isSelected ? AppTheme.accentPurple.withOpacity(0.08) : Colors.white,
                                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                                    border: Border.all(
                                      color: isSelected ? AppTheme.accentPurple : Colors.transparent,
                                      width: 2,
                                    ),
                                    boxShadow: AppTheme.softShadow,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.tune_rounded, 
                                        color: isSelected ? AppTheme.accentPurple : AppTheme.textSecondary,
                                        size: 20,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Genel',
                                        style: AppTheme.bodySmall.copyWith(
                                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                          color: isSelected ? AppTheme.accentPurple : AppTheme.textSecondary,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }

                            final subject = availableSubjects[index - 1];
                            final isSelected = tempSelectedSubjectId == subject.id;
                            final color = SubjectColors.getColor(subject.name);

                            return GestureDetector(
                              onTap: () {
                                setSheetState(() {
                                  tempSelectedSubjectId = subject.id;
                                });
                                HapticFeedback.lightImpact();
                              },
                              child: Container(
                                width: 85,
                                margin: const EdgeInsets.only(right: 8, bottom: 6, top: 4),
                                decoration: BoxDecoration(
                                  color: isSelected ? color.withOpacity(0.08) : Colors.white,
                                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                                  border: Border.all(
                                    color: isSelected ? color : Colors.transparent,
                                    width: 2,
                                  ),
                                  boxShadow: AppTheme.softShadow,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: color,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                                      child: Text(
                                        subject.name,
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTheme.bodySmall.copyWith(
                                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                          color: isSelected ? color : AppTheme.textPrimary,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      Text(
                        'Odak Süresi',
                        style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                      ),
                      const SizedBox(height: 10),
                      
                      // Preset selections
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [15, 25, 45, 60].map((mins) {
                          final isSelected = tempSelectedDurationMinutes == mins;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () {
                                setSheetState(() {
                                  tempSelectedDurationMinutes = mins;
                                });
                                HapticFeedback.lightImpact();
                              },
                              child: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: isSelected ? activeColor : Colors.white,
                                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                                  boxShadow: AppTheme.softShadow,
                                ),
                                child: Center(
                                  child: Text(
                                    '$mins dk',
                                    style: AppTheme.bodyMedium.copyWith(
                                      color: isSelected ? Colors.white : AppTheme.textPrimary,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Custom Duration Slider
                      Row(
                        children: [
                          Icon(Icons.tune_rounded, color: activeColor, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Özel Süre:',
                            style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
                          ),
                          const Spacer(),
                          Text(
                            '$tempSelectedDurationMinutes dakika',
                            style: AppTheme.bodyMedium.copyWith(
                              fontWeight: FontWeight.bold,
                              color: activeColor,
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: tempSelectedDurationMinutes.toDouble(),
                        min: 5,
                        max: 120,
                        divisions: 23,
                        activeColor: activeColor,
                        inactiveColor: AppTheme.textMuted.withOpacity(0.2),
                        onChanged: (val) {
                          setSheetState(() {
                            tempSelectedDurationMinutes = val.round();
                          });
                        },
                      ),
                      
                      const SizedBox(height: 12),
                      
                      Text(
                        'Çalışma Hedefi / Notlar',
                        style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                      ),
                      const SizedBox(height: 10),
                      
                      Container(
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceLight,
                          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                        ),
                        child: TextField(
                          controller: tempNotesController,
                          decoration: const InputDecoration(
                            hintText: 'Çalışacağınız konuyu belirtin (örn: Limit soru çözümü)',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.all(12),
                          ),
                          maxLines: 2,
                          style: AppTheme.bodyMedium,
                        ),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Bottom sheet confirmation button
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedSubjectId = tempSelectedSubjectId;
                            _selectedDurationMinutes = tempSelectedDurationMinutes;
                            _notesController.text = tempNotesController.text;
                          });
                          HapticFeedback.mediumImpact();
                          Navigator.pop(context);
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: activeColor,
                            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                            boxShadow: AppTheme.glowShadow(activeColor),
                          ),
                          child: Center(
                            child: Text(
                              'Ayarları Kaydet',
                              style: AppTheme.bodyLarge.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  List<SubjectDto> _getDefaultSubjectsFallback() {
    return [
      SubjectDto(id: 1, name: 'Matematik', shortName: 'MAT', colorHex: '#7C3AED', examType: 'TYT', maxQuestions: 40, isActive: true),
      SubjectDto(id: 2, name: 'Türkçe', shortName: 'TR', colorHex: '#3B82F6', examType: 'TYT', maxQuestions: 40, isActive: true),
      SubjectDto(id: 3, name: 'Fizik', shortName: 'FİZ', colorHex: '#F97316', examType: 'TYT', maxQuestions: 7, isActive: true),
      SubjectDto(id: 4, name: 'Kimya', shortName: 'KİM', colorHex: '#EC4899', examType: 'TYT', maxQuestions: 7, isActive: true),
      SubjectDto(id: 5, name: 'Biyoloji', shortName: 'BİYO', colorHex: '#10B981', examType: 'TYT', maxQuestions: 6, isActive: true),
    ];
  }

  void _showStopConfirmation(BuildContext context, PomodoroProvider provider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(AppTheme.radiusXl),
            topRight: Radius.circular(AppTheme.radiusXl),
          ),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              color: Colors.white.withOpacity(0.92),
              padding: const EdgeInsets.all(AppTheme.spacingLg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppTheme.textMuted.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.timer_off_rounded, color: AppTheme.error, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        'Odaklanmayı Sonlandır',
                        style: AppTheme.heading2.copyWith(color: AppTheme.textPrimary, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Seans henüz tamamlanmadı. Şu ana kadarki çalışmanı veritabanına kaydetmek mi istersin yoksa tamamen iptal mi etmek istersin?',
                    textAlign: TextAlign.center,
                    style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppTheme.error, width: 1.5),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                            ),
                          ),
                          onPressed: () async {
                            Navigator.pop(context);
                            final success = await provider.cancelPomodoro();
                            if (context.mounted && success) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Seans iptal edildi.'),
                                  backgroundColor: AppTheme.error,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                              _loadAllData();
                            }
                          },
                          child: Text(
                            'İptal Et (Sil)',
                            style: AppTheme.bodyLarge.copyWith(
                              color: AppTheme.error,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.accentGreen,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                            ),
                          ),
                          onPressed: () async {
                            Navigator.pop(context);
                            final completed = await provider.completeEarly();
                            if (context.mounted && completed != null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Row(
                                    children: [
                                      const Icon(Icons.stars_rounded, color: AppTheme.accentYellow, size: 20),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Çalışmanız kaydedildi! +${completed.xpEarned} XP kazandınız!',
                                          style: const TextStyle(color: Colors.white),
                                        ),
                                      ),
                                    ],
                                  ),
                                  backgroundColor: AppTheme.success,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                              _loadAllData();
                            }
                          },
                          child: Text(
                            'Süreyi Kaydet',
                            style: AppTheme.bodyLarge.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'Vazgeç, Çalışmaya Devam Et',
                      style: AppTheme.bodyMedium.copyWith(
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ==========================================
  // TAB 2: BUGÜNKÜ PROGRAM
  // ==========================================
  Widget _buildProgramTab(PomodoroProvider provider) {
    final schedules = provider.todaySchedule;

    if (schedules.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingLg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.accentPurple.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.event_busy_rounded, color: AppTheme.accentPurple, size: 48),
              ),
              const SizedBox(height: 16),
              Text(
                'Programınız Boş',
                style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Bugün için planlanmış bir çalışma saatiniz bulunmuyor. Sayaç sekmesinden yeni bir çalışma başlatabilirsiniz!',
                textAlign: TextAlign.center,
                style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(AppTheme.spacingLg),
      itemCount: schedules.length,
      itemBuilder: (context, index) {
        final item = schedules[index];
        final color = SubjectColors.getColor(item.subjectName);

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(AppTheme.spacingMd),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            boxShadow: AppTheme.softShadow,
            border: Border(
              left: BorderSide(color: color, width: 6),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '${item.startTime} - ${item.endTime}',
                          style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.textSecondary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${item.durationMinutes} dk',
                            style: AppTheme.caption.copyWith(color: color, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.subjectName,
                      style: AppTheme.bodyLarge.copyWith(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (item.topic != null && item.topic!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        item.topic!,
                        style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              
              // Start schedule item button
              GestureDetector(
                onTap: () async {
                  if (provider.hasActiveOrPausedSession) {
                    // Navigate to timer directly
                    setState(() {
                      _currentTabIndex = 0;
                    });
                    return;
                  }
                  
                  final session = await provider.startPomodoro(
                    StartPomodoroRequest(
                      subjectId: item.subjectId,
                      scheduleId: item.id,
                      plannedDurationMinutes: item.durationMinutes,
                      sessionType: 'STUDY',
                      notes: item.topic,
                    ),
                  );

                  if (session != null) {
                    setState(() {
                      _currentTabIndex = 0;
                    });
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.play_arrow_rounded,
                    color: color,
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ==========================================
  // TAB 3: ANALİZ & GEÇMİŞ GÜNLÜK
  // ==========================================
  Widget _buildAnalyticsTab(PomodoroProvider provider) {
    final stats = provider.stats;
    final history = provider.history;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(AppTheme.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 2x2 Stats Dashboard
          Row(
            children: [
              Expanded(
                child: _buildDashboardCard(
                  title: 'Seans Sayısı',
                  value: '${stats?.completedSessions ?? 0} Seans',
                  subtitle: 'Başarıyla biten',
                  icon: Icons.done_all_rounded,
                  color: AppTheme.accentGreen,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDashboardCard(
                  title: 'Toplam Çalışma',
                  value: _formatStudiedTime(stats?.totalMinutesStudied ?? 0),
                  subtitle: 'Odaklanma süresi',
                  icon: Icons.timer_rounded,
                  color: AppTheme.accentBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildDashboardCard(
                  title: 'Kazanılan XP',
                  value: '${stats?.totalXpEarned ?? 0} XP',
                  subtitle: 'Kazanılan puanlar',
                  icon: Icons.workspace_premium_rounded,
                  color: AppTheme.accentOrange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDashboardCard(
                  title: 'Başarı Oranı',
                  value: _calculateSuccessPercentage(stats),
                  subtitle: 'Yarıda kesilmeyen',
                  icon: Icons.trending_up_rounded,
                  color: AppTheme.accentPurple,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 28),
          
          Text(
            'Çalışma Günlüğü (Geçmiş)',
            style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 12),
          
          if (history.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                boxShadow: AppTheme.softShadow,
              ),
              child: Column(
                children: [
                  Icon(Icons.history_toggle_off_rounded, color: AppTheme.textMuted, size: 40),
                  const SizedBox(height: 12),
                  Text(
                    'Kayıt Bulunmamaktadır',
                    style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: history.length,
              itemBuilder: (context, index) {
                final log = history[index];
                final isCompleted = log.isCompleted;
                final duration = log.actualDurationMinutes ?? log.plannedDurationMinutes;
                final subjectName = log.subjectName ?? 'Genel Odaklanma';
                final color = log.subjectId != null 
                    ? SubjectColors.getColor(subjectName) 
                    : AppTheme.textMuted;
                
                final formattedDate = _formatLogDate(log.startTime);

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(AppTheme.spacingMd),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    boxShadow: AppTheme.softShadow,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          log.sessionType == 'STUDY' ? Icons.school_rounded : Icons.coffee_rounded,
                          color: color,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              subjectName,
                              style: AppTheme.bodyMedium.copyWith(
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$formattedDate • $duration dk',
                              style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                            ),
                            if (log.notes != null && log.notes!.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                log.notes!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.bodySmall.copyWith(
                                  color: AppTheme.textMuted,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (isCompleted)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppTheme.success.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '+${log.xpEarned} XP',
                                style: AppTheme.caption.copyWith(
                                  color: AppTheme.success,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            )
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppTheme.error.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'İptal',
                                style: AppTheme.caption.copyWith(
                                  color: AppTheme.error,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildDashboardCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              Text(
                subtitle,
                style: AppTheme.caption.copyWith(color: AppTheme.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: AppTheme.bodyLarge.copyWith(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: AppTheme.caption.copyWith(color: AppTheme.textMuted),
          ),
        ],
      ),
    );
  }

  String _formatStudiedTime(int minutes) {
    if (minutes < 60) {
      return '$minutes dakika';
    }
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    return '${hours}s ${mins}dk';
  }

  String _calculateSuccessPercentage(PomodoroStatsDto? stats) {
    if (stats == null || stats.totalSessions == 0) {
      return '%0';
    }
    final rate = (stats.completedSessions / stats.totalSessions) * 100;
    return '%${rate.round()}';
  }

  String _formatLogDate(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final logDate = DateTime(dateTime.year, dateTime.month, dateTime.day);

    final hourStr = dateTime.hour.toString().padLeft(2, '0');
    final minStr = dateTime.minute.toString().padLeft(2, '0');
    final timeStr = '$hourStr:$minStr';

    if (logDate == today) {
      return 'Bugün, $timeStr';
    } else if (logDate == yesterday) {
      return 'Dün, $timeStr';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}, $timeStr';
    }
  }
}

// Custom Timer Painter with Glowing and Double Indicators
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

    // Background track
    final bgPaint = Paint()
      ..color = backgroundColor.withOpacity(0.5)
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(center, radius - strokeWidth / 2, bgPaint);

    if (progress <= 0) return;

    // Glowing blur effect
    final glowPaint = Paint()
      ..color = color.withOpacity(0.3)
      ..strokeWidth = strokeWidth + 4
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      glowPaint,
    );

    // Active progress arc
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

    // Indicator Dot/Handle at progress tip
    if (progress < 1.0) {
      final angle = -math.pi / 2 + (2 * math.pi * progress);
      final handleX = center.dx + (radius - strokeWidth / 2) * math.cos(angle);
      final handleY = center.dy + (radius - strokeWidth / 2) * math.sin(angle);

      final handlePaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;

      final handleBorderPaint = Paint()
        ..color = color
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke;

      canvas.drawCircle(
        Offset(handleX, handleY),
        8,
        Paint()
          ..color = color.withOpacity(0.4)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );

      canvas.drawCircle(Offset(handleX, handleY), 7, handlePaint);
      canvas.drawCircle(Offset(handleX, handleY), 7, handleBorderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _TimerPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

// Control button designed to feel premium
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
            border: Border.all(color: AppTheme.textMuted.withOpacity(0.3), width: 1.5),
            boxShadow: AppTheme.softShadow,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppTheme.textSecondary, size: 24),
              const SizedBox(height: 2),
              Text(
                label,
                style: AppTheme.caption.copyWith(color: AppTheme.textSecondary, fontWeight: FontWeight.bold),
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
              color: (gradient?.colors.first ?? AppTheme.accentPurple).withOpacity(0.35),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 34),
            const SizedBox(height: 2),
            Text(
              label,
              style: AppTheme.caption.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
