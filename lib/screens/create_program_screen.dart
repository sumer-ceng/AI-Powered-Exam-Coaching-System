import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/subject_model.dart';
import '../models/study_schedule_model.dart';
import '../services/subject_service.dart';
import '../services/study_program_service.dart';
import 'home_shell.dart';
import 'package:provider/provider.dart';

class CreateProgramScreen extends StatefulWidget {
  const CreateProgramScreen({super.key});

  @override
  State<CreateProgramScreen> createState() => _CreateProgramScreenState();
}

class _CreateProgramScreenState extends State<CreateProgramScreen> 
    with SingleTickerProviderStateMixin {
  int currentStep = 0;
  List<List<int>> selectedHours = List.generate(7, (index) => <int>[]);
  List<Subject> allSubjects = [];
  List<Subject> selectedSubjects = [];
  Map<String, List<String>> selectedTopics = {};
  bool isLoading = true;
  bool isGenerating = false;
  String selectedExamType = 'TYT';
  
  final SubjectService _subjectService = SubjectService();
  final StudyProgramService _programService = StudyProgramService();

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final List<String> weekDays = [
    'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'
  ];

  // Hardcoded topics for now as backend doesn't provide them yet
  final Map<String, List<String>> subjectTopics = {
    'Matematik': ['Fonksiyonlar', 'Türev', 'İntegral', 'Limit', 'Analitik Geometri', 'Trigonometri', 'Polinomlar', 'İkinci Dereceden Denklemler'],
    'Türkçe': ['Paragraf', 'Dil Bilgisi', 'Yapı Bilgisi', 'Anlam Bilgisi', 'Çizgi Roman', 'Yazım Kuralları'],
    'Fizik': ['Hareket', 'Kuvvet', 'Enerji', 'Elektrik', 'Manyetizma', 'Optik', 'Modern Fizik'],
    'Kimya': ['Atom', 'Bağlar', 'Asit-Baz', 'Elektrokimya', 'Organik Kimya', 'Çözeltiler'],
    'Biyoloji': ['Hücre', 'Genetik', 'Ekoloji', 'Sinir Sistemi', 'Dolaşım Sistemi', 'Hormonlar'],
    'Tarih': ['Osmanlı', 'Cumhuriyet', 'Dünya Savaşları', 'İlk Çağ', 'Orta Çağ', 'Yakın Çağ'],
    'Coğrafya': ['Fiziki Coğrafya', 'Beşeri Coğrafya', 'Türkiye Coğrafyası', 'İklim', 'Nüfus'],
    'Felsefe': ['Mantık', 'Bilgi Felsefesi', 'Ahlak', 'Siyaset Felsefesi', 'Din Felsefesi'],
    'İngilizce': ['Grammar', 'Vocabulary', 'Reading', 'Listening', 'Writing', 'Speaking'],
    'Edebiyat': ['Divan Edebiyatı', 'Tanzimat', 'Servet-i Fünun', 'Cumhuriyet Dönemi', 'Çağdaş Edebiyat'],
    'Geometri': ['Üçgenler', 'Çokgenler', 'Çember', 'Katı Cisimler'],
    'Din Kültürü': ['İnanç', 'İbadet', 'Ahlak', 'Hz. Muhammed'],
  };

  final List<_StepInfo> _steps = const [
    _StepInfo(
      title: 'Zaman',
      icon: Icons.schedule_rounded,
      gradient: AppTheme.blueGradient,
    ),
    _StepInfo(
      title: 'Dersler',
      icon: Icons.book_rounded,
      gradient: AppTheme.orangeGradient,
    ),
    _StepInfo(
      title: 'Konular',
      icon: Icons.topic_rounded,
      gradient: AppTheme.purpleGradient,
    ),
    _StepInfo(
      title: 'Oluştur',
      icon: Icons.auto_awesome_rounded,
      gradient: AppTheme.greenGradient,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );
    _animationController.forward();
    _loadSubjects();
  }

  Future<void> _loadSubjects() async {
    try {
      final subjects = await _subjectService.getSubjects();
      setState(() {
        allSubjects = subjects;
        isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Dersler yüklenirken hata oluştu: $e')),
        );
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _generateProgram() async {
    setState(() => isGenerating = true);

    try {
      // 1. Availability
      List<DailyAvailability> availability = [];
      for (int i = 0; i < selectedHours.length; i++) {
        if (selectedHours[i].isNotEmpty) {
          availability.add(DailyAvailability(
            dayOfWeek: i,
            timeSlots: selectedHours[i].map((h) => '${h.toString().padLeft(2, '0')}:00').toList(),
          ));
        }
      }

      // 2. Preferences
      List<SubjectPreference> preferences = [];
      for (var subject in selectedSubjects) {
        preferences.add(SubjectPreference(
          subjectId: subject.id,
          subjectName: subject.name,
          selectedTopics: selectedTopics[subject.name] ?? [],
        ));
      }

      final request = GenerateScheduleRequest(
        weeklyAvailability: availability,
        subjectPreferences: preferences,
        examType: selectedExamType,
        weakTopics: const [],
      );

      final schedule = await _programService.generateSchedule(request);

      if (mounted) {
        if (schedule.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Program oluşturuldu ama ders bulunamadı.')),
          );
          return;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ders programın oluşturuldu ve kaydedildi.')),
        );

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => const HomeShell(initialIndex: 0),
          ),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Program oluşturulamadı: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => isGenerating = false);
    }
  }


  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _animateStepChange() {
    _animationController.reset();
    _animationController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      body: Column(
        children: [
          _buildHeader(),
          _buildStepIndicator(),
          Expanded(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: _buildCurrentStep(),
            ),
          ),
          _buildNavigationButtons(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final currentStepInfo = _steps[currentStep];
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(8, 50, 16, 20),
      decoration: BoxDecoration(
        gradient: currentStepInfo.gradient,
        boxShadow: AppTheme.glowShadow(
          currentStep == 0 ? AppTheme.accentBlue :
          currentStep == 1 ? AppTheme.accentOrange :
          currentStep == 2 ? AppTheme.accentPurple : AppTheme.accentGreen,
        ),
      ),
      child: Stack(
        children: [
          // Decorative circles
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.1),
              ),
            ),
          ),
          Positioned(
            bottom: -20,
            left: -20,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.05),
              ),
            ),
          ),
          // Content
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 28),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      'Program Oluştur',
                      style: AppTheme.heading2.copyWith(color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Adım ${currentStep + 1}/4 - ${currentStepInfo.title}',
                      style: AppTheme.bodySmall.copyWith(
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Container(
      color: AppTheme.cardLight,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          for (int i = 0; i < 4; i++) ...[
            GestureDetector(
              onTap: i < currentStep ? () {
                setState(() {
                  currentStep = i;
                  _animateStepChange();
                });
              } : null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: i <= currentStep ? _steps[i].gradient : null,
                  color: i > currentStep ? AppTheme.textMuted.withOpacity(0.2) : null,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: i == currentStep ? AppTheme.softShadow : null,
                ),
                child: Center(
                  child: i < currentStep
                      ? const Icon(Icons.check_rounded, color: Colors.white, size: 20)
                      : Icon(
                          _steps[i].icon,
                          size: 20,
                          color: i <= currentStep ? Colors.white : AppTheme.textMuted,
                        ),
                ),
              ),
            ),
            if (i < 3) 
              Expanded(
                child: Container(
                  height: 3,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    gradient: i < currentStep ? _steps[i].gradient : null,
                    color: i >= currentStep ? AppTheme.textMuted.withOpacity(0.2) : null,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (currentStep) {
      case 0:
        return _buildTimeSelectionStep();
      case 1:
        return _buildSubjectSelectionStep();
      case 2:
        return _buildTopicSelectionStep();
      case 3:
        return _buildAIProgramStep();
      default:
        return const SizedBox();
    }
  }

  Widget _buildTimeSelectionStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info Card
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingLg),
            decoration: BoxDecoration(
              gradient: AppTheme.blueGradient,
              borderRadius: BorderRadius.circular(AppTheme.radiusXl),
              boxShadow: AppTheme.glowShadow(AppTheme.accentBlue),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.schedule_rounded, size: 32, color: Colors.white),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Haftalık Zaman Planın',
                        style: AppTheme.heading3.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Çalışabileceğin saatleri seç',
                        style: AppTheme.bodySmall.copyWith(
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          
          // Days
          for (int dayIndex = 0; dayIndex < weekDays.length; dayIndex++) ...[
            _buildDayTimeSelector(dayIndex),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildDayTimeSelector(int dayIndex) {
    final isExpanded = selectedHours[dayIndex].isNotEmpty;
    
    return Container(
      decoration: AppTheme.cardDecoration(
        borderRadius: AppTheme.radiusMd,
        shadow: AppTheme.softShadow,
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: isExpanded ? AppTheme.blueGradient : null,
              color: isExpanded ? null : AppTheme.accentBlue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                weekDays[dayIndex].substring(0, 2),
                style: AppTheme.bodyMedium.copyWith(
                  color: isExpanded ? Colors.white : AppTheme.accentBlue,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          title: Text(
            weekDays[dayIndex],
            style: AppTheme.bodyLarge.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          subtitle: Text(
            '${selectedHours[dayIndex].length} saat seçili',
            style: AppTheme.caption.copyWith(color: AppTheme.textSecondary),
          ),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (int hour = 6; hour <= 23; hour++)
                  _buildHourChip(dayIndex, hour),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHourChip(int dayIndex, int hour) {
    bool isSelected = selectedHours[dayIndex].contains(hour);
    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            selectedHours[dayIndex].remove(hour);
          } else {
            selectedHours[dayIndex].add(hour);
            selectedHours[dayIndex].sort();
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          gradient: isSelected ? AppTheme.greenGradient : null,
          color: isSelected ? null : AppTheme.surfaceLight,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? Colors.transparent : AppTheme.textMuted.withOpacity(0.3),
          ),
          boxShadow: isSelected ? AppTheme.softShadow : null,
        ),
        child: Text(
          '${hour.toString().padLeft(2, '0')}:00',
          style: AppTheme.bodySmall.copyWith(
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildSubjectSelectionStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info Card
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingLg),
            decoration: BoxDecoration(
              gradient: AppTheme.orangeGradient,
              borderRadius: BorderRadius.circular(AppTheme.radiusXl),
              boxShadow: AppTheme.glowShadow(AppTheme.accentOrange),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.book_rounded, size: 32, color: Colors.white),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ders Seçimi',
                        style: AppTheme.heading3.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Çalışmak istediğin dersleri seç',
                        style: AppTheme.bodySmall.copyWith(
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          
          // Subjects Grid
          isLoading 
            ? const Center(child: CircularProgressIndicator())
            : GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 2.5,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: allSubjects.length,
            itemBuilder: (context, index) {
              return _buildSubjectCard(allSubjects[index]);
            },
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildSubjectCard(Subject subject) {
    bool isSelected = selectedSubjects.contains(subject);
    final color = _getSubjectColor(subject.name);
    
    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            selectedSubjects.remove(subject);
            selectedTopics.remove(subject.name);
          } else {
            selectedSubjects.add(subject);
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: isSelected ? LinearGradient(
            colors: [color, color.withOpacity(0.8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ) : null,
          color: isSelected ? null : AppTheme.cardLight,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          border: Border.all(
            color: isSelected ? Colors.transparent : color.withOpacity(0.3),
            width: 1.5,
          ),
          boxShadow: isSelected ? AppTheme.softShadow : null,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white.withOpacity(0.2) : color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                _getSubjectIcon(subject.name),
                size: 20,
                color: isSelected ? Colors.white : color,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                subject.name,
                style: AppTheme.bodySmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : AppTheme.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
          ],
        ),
      ),
    );
  }

  Color _getSubjectColor(String subject) {
    switch (subject) {
      case 'Matematik': return AppTheme.accentBlue;
      case 'Türkçe': return const Color(0xFFE91E63);
      case 'Fizik': return AppTheme.accentPurple;
      case 'Kimya': return const Color(0xFF00BCD4);
      case 'Biyoloji': return AppTheme.accentGreen;
      case 'Tarih': return AppTheme.accentOrange;
      case 'Coğrafya': return const Color(0xFF795548);
      case 'Felsefe': return const Color(0xFF607D8B);
      case 'İngilizce': return const Color(0xFF3F51B5);
      case 'Edebiyat': return const Color(0xFFF44336);
      default: return AppTheme.accentPurple;
    }
  }

  IconData _getSubjectIcon(String subject) {
    switch (subject) {
      case 'Matematik': return Icons.calculate_rounded;
      case 'Türkçe': return Icons.menu_book_rounded;
      case 'Fizik': return Icons.science_rounded;
      case 'Kimya': return Icons.biotech_rounded;
      case 'Biyoloji': return Icons.nature_rounded;
      case 'Tarih': return Icons.museum_rounded;
      case 'Coğrafya': return Icons.public_rounded;
      case 'Felsefe': return Icons.psychology_rounded;
      case 'İngilizce': return Icons.language_rounded;
      case 'Edebiyat': return Icons.auto_stories_rounded;
      default: return Icons.book_rounded;
    }
  }

  Widget _buildTopicSelectionStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info Card
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingLg),
            decoration: BoxDecoration(
              gradient: AppTheme.purpleGradient,
              borderRadius: BorderRadius.circular(AppTheme.radiusXl),
              boxShadow: AppTheme.glowShadow(AppTheme.accentPurple),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.topic_rounded, size: 32, color: Colors.white),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Konu Seçimi',
                        style: AppTheme.heading3.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Her ders için konuları seç',
                        style: AppTheme.bodySmall.copyWith(
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          
          if (selectedSubjects.isEmpty)
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingXl),
              decoration: AppTheme.cardDecoration(borderRadius: AppTheme.radiusMd),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.warning_rounded, size: 48, color: AppTheme.accentOrange),
                    const SizedBox(height: 12),
                    Text(
                      'Önce ders seçmelisiniz',
                      style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
            )
          else
            for (var subject in selectedSubjects) ...[
              _buildSubjectTopicSection(subject),
              const SizedBox(height: 16),
            ],
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildSubjectTopicSection(Subject subject) {
    // Topic listesini subject adına göre al, yoksa boş liste
    // Not: Gerçek API'de topics subject içinde yoksa manuel mapping kullanıyoruz
    // Eğer konu bulamazsak genel konuları göster veya boş bırak
    List<String> topics = subjectTopics[subject.name] ?? 
                          subjectTopics.entries.firstWhere(
                            (e) => subject.name.contains(e.key), 
                            orElse: () => MapEntry('', [])
                          ).value;
                          
    List<String> selectedSubjectTopics = selectedTopics[subject.name] ?? [];
    final color = _getSubjectColor(subject.name);
    
    return Container(
      decoration: AppTheme.cardDecoration(
        borderRadius: AppTheme.radiusMd,
        shadow: AppTheme.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
              ),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(AppTheme.radiusMd)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(_getSubjectIcon(subject.name), size: 20, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subject.name,
                        style: AppTheme.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Text(
                        '${selectedSubjectTopics.length}/${topics.length} konu seçili',
                        style: AppTheme.caption.copyWith(color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      if (selectedSubjectTopics.length == topics.length) {
                        selectedTopics[subject.name] = [];
                      } else {
                        selectedTopics[subject.name] = List.from(topics);
                      }
                    });
                  },
                  child: Text(
                    selectedSubjectTopics.length == topics.length ? 'Temizle' : 'Tümü',
                    style: AppTheme.caption.copyWith(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: topics.map((topic) => _buildTopicChip(subject.name, topic, color)).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopicChip(String subject, String topic, Color color) {
    List<String> selectedSubjectTopics = selectedTopics[subject] ?? [];
    bool isSelected = selectedSubjectTopics.contains(topic);
    
    return GestureDetector(
      onTap: () {
        setState(() {
          if (selectedTopics[subject] == null) {
            selectedTopics[subject] = [];
          }
          if (isSelected) {
            selectedTopics[subject]!.remove(topic);
          } else {
            selectedTopics[subject]!.add(topic);
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? color : color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : color.withOpacity(0.3),
          ),
        ),
        child: Text(
          topic,
          style: AppTheme.bodySmall.copyWith(
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.white : color,
          ),
        ),
      ),
    );
  }

  Widget _buildAIProgramStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      child: Column(
        children: [
          // Info Card
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingLg),
            decoration: BoxDecoration(
              gradient: AppTheme.greenGradient,
              borderRadius: BorderRadius.circular(AppTheme.radiusXl),
              boxShadow: AppTheme.glowShadow(AppTheme.accentGreen),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.auto_awesome_rounded, size: 32, color: Colors.white),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI Destekli Program',
                        style: AppTheme.heading3.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Kişiselleştirilmiş programın hazır!',
                        style: AppTheme.bodySmall.copyWith(
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // Exam Type Selection
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingLg),
            decoration: AppTheme.cardDecoration(
              borderRadius: AppTheme.radiusXl,
              shadow: AppTheme.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: AppTheme.blueGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.school_rounded, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Hedef Sınav',
                      style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedExamType,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppTheme.surfaceLight,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      borderSide: BorderSide(color: AppTheme.textMuted.withOpacity(0.2)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      borderSide: BorderSide(color: AppTheme.textMuted.withOpacity(0.2)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      borderSide: BorderSide(color: AppTheme.accentBlue),
                    ),
                  ),
                  dropdownColor: AppTheme.cardLight,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppTheme.textSecondary),
                  style: AppTheme.bodyMedium.copyWith(color: AppTheme.textPrimary),
                  items: const [
                    DropdownMenuItem(value: 'TYT', child: Text('TYT (Temel Yeterlilik Testi)')),
                    DropdownMenuItem(value: 'SAYISAL', child: Text('AYT Sayısal')),
                    DropdownMenuItem(value: 'EA', child: Text('AYT Eşit Ağırlık')),
                    DropdownMenuItem(value: 'SOZEL', child: Text('AYT Sözel')),
                    DropdownMenuItem(value: 'DIL', child: Text('YDT (Yabancı Dil)')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        selectedExamType = value;
                      });
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // Summary Card
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingLg),
            decoration: AppTheme.cardDecoration(
              borderRadius: AppTheme.radiusXl,
              shadow: AppTheme.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: AppTheme.purpleGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.summarize_rounded, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Program Özeti',
                      style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildSummaryItem(
                  'Haftalık Süre',
                  '${_getTotalSelectedHours()} saat',
                  Icons.schedule_rounded,
                  AppTheme.accentBlue,
                ),
                const Divider(height: 24),
                _buildSummaryItem(
                  'Seçilen Dersler',
                  '${selectedSubjects.length} ders',
                  Icons.book_rounded,
                  AppTheme.accentOrange,
                ),
                const Divider(height: 24),
                _buildSummaryItem(
                  'Toplam Konu',
                  '${_getTotalSelectedTopics()} konu',
                  Icons.topic_rounded,
                  AppTheme.accentPurple,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // Selected Subjects
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingLg),
            decoration: AppTheme.cardDecoration(
              borderRadius: AppTheme.radiusXl,
              shadow: AppTheme.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Seçilen Dersler',
                  style: AppTheme.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: selectedSubjects.map((subject) {
                    final color = _getSubjectColor(subject.name);
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: color.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(_getSubjectIcon(subject.name), size: 16, color: color),
                          const SizedBox(width: 6),
                          Text(
                            subject.name,
                            style: AppTheme.caption.copyWith(
                              color: color,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // AI Animation
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingXl),
            decoration: AppTheme.cardDecoration(
              borderRadius: AppTheme.radiusXl,
            ),
            child: Column(
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(seconds: 2),
                  builder: (context, value, child) {
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 80,
                          height: 80,
                          child: CircularProgressIndicator(
                            value: value,
                            strokeWidth: 4,
                            strokeCap: StrokeCap.round,
                            backgroundColor: AppTheme.accentGreen.withOpacity(0.2),
                            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accentGreen),
                          ),
                        ),
                        Icon(
                          Icons.psychology_rounded,
                          size: 36,
                          color: AppTheme.accentGreen.withOpacity(0.5 + value * 0.5),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),
                Text(
                  'AI Koçun Hazır! 🎉',
                  style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 8),
                Text(
                  'Programını oluşturmak için "Oluştur" butonuna bas',
                  style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String title, String value, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 22, color: color),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            title,
            style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
          ),
        ),
        Text(
          value,
          style: AppTheme.bodyLarge.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      decoration: BoxDecoration(
        color: AppTheme.cardLight,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            if (currentStep > 0)
              Expanded(
                child: TextButton(
                  onPressed: () {
                    setState(() {
                      currentStep--;
                      _animateStepChange();
                    });
                  },
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      side: BorderSide(color: AppTheme.textMuted.withOpacity(0.3)),
                    ),
                  ),
                  child: Text(
                    'Geri',
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            if (currentStep > 0) const SizedBox(width: 12),
            Expanded(
              flex: currentStep > 0 ? 2 : 1,
              child: Container(
                height: 54,
                decoration: BoxDecoration(
                  gradient: _canProceed() ? AppTheme.greenGradient : null,
                  color: _canProceed() ? null : AppTheme.textMuted.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  boxShadow: _canProceed() ? AppTheme.glowShadow(AppTheme.accentGreen) : null,
                ),
                child: ElevatedButton(
                  onPressed: _canProceed() ? _handleNext : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    ),
                  ),
                  child: isGenerating
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        currentStep == 3 ? 'Programı Oluştur' : 'Devam Et',
                        style: AppTheme.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                          color: _canProceed() ? Colors.white : AppTheme.textMuted,
                        ),
                      ),
                      if (currentStep < 3) ...[
                        const SizedBox(width: 8),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 20,
                          color: _canProceed() ? Colors.white : AppTheme.textMuted,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _canProceed() {
    switch (currentStep) {
      case 0:
        return _getTotalSelectedHours() > 0;
      case 1:
        return selectedSubjects.isNotEmpty;
      case 2:
        return selectedTopics.isNotEmpty && 
               selectedTopics.values.any((topics) => topics.isNotEmpty);
      case 3:
        return true;
      default:
        return false;
    }
  }

  void _handleNext() {
    if (currentStep < 3) {
      setState(() {
        currentStep++;
        _animateStepChange();
      });
    } else {
      _generateProgram();
    }
  }

  int _getTotalSelectedHours() {
    return selectedHours.fold(0, (sum, dayHours) => sum + dayHours.length);
  }

  int _getTotalSelectedTopics() {
    return selectedTopics.values.fold(0, (sum, topics) => sum + topics.length);
  }
}

class _StepInfo {
  final String title;
  final IconData icon;
  final LinearGradient gradient;

  const _StepInfo({
    required this.title,
    required this.icon,
    required this.gradient,
  });
}
