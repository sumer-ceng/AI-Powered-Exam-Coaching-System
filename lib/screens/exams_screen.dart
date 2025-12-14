import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/trial_provider.dart';
import '../models/trial_exam_models.dart';
import '../theme/app_theme.dart';
import 'add_trial_screen.dart';

class ExamsScreen extends StatefulWidget {
  const ExamsScreen({super.key});

  @override
  State<ExamsScreen> createState() => _ExamsScreenState();
}

class _ExamsScreenState extends State<ExamsScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _animationController;
  final List<String> _predictionMonths = const [
    'Eylül',
    'Aralık',
    'Şubat',
    'Mart',
    'Mayıs',
  ];
  late final Map<String, TextEditingController> _tytControllers;
  late final Map<String, TextEditingController> _aytEaControllers;
  late final Map<String, TextEditingController> _aytSayControllers;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      // FAB ve layout güncellemesi için
      if (mounted) setState(() {});
    });
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..forward();
    
    _tytControllers = {
      for (final month in _predictionMonths) month: TextEditingController(),
    };
    _aytEaControllers = {
      for (final month in _predictionMonths) month: TextEditingController(),
    };
    _aytSayControllers = {
      for (final month in _predictionMonths) month: TextEditingController(),
    };
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<TrialProvider>(context, listen: false);
      // Tüm denemeleri yükle (TYT ve AYT)
      provider.setSelectedTrialType(null);
    });
  }
  
  @override
  void dispose() {
    _tabController.dispose();
    _animationController.dispose();
    for (final controller in _tytControllers.values) {
      controller.dispose();
    }
    for (final controller in _aytEaControllers.values) {
      controller.dispose();
    }
    for (final controller in _aytSayControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  // Her sekme için TYT/AYT seçimi
  int _trialsTab = 0; // 0: TYT, 1: AYT
  int _chartTab = 0; // 0: TYT, 1: AYT
  int _analysisTab = 0; // 0: TYT, 1: AYT
  int _predictionMainTab = 0; // 0: TYT, 1: AYT
  int _predictionAytTab = 0; // 0: EA, 1: Sayısal

  Widget _buildPredictionTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.spacingLg,
        AppTheme.spacingLg,
        AppTheme.spacingLg,
        AppTheme.spacingLg + 72,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Başlık kartı
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingLg),
            decoration: BoxDecoration(
              gradient: AppTheme.purpleGradient,
              borderRadius: BorderRadius.circular(AppTheme.radiusXl),
              boxShadow: AppTheme.glowShadow(AppTheme.accentPurple),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_fix_high_rounded,
                        color: Colors.white, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Net Tahmin',
                        style: AppTheme.heading2.copyWith(color: Colors.white),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'TYT ve AYT (EA/Sayısal) için aylık denemelerindeki netlerini gir. '
                  'Hesaplama backend tarafında (Python) yapılacak.',
                  style: AppTheme.bodyMedium.copyWith(
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spacingLg),
          
          // TYT / AYT seçici
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              boxShadow: AppTheme.cardShadow,
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildTabButton(
                    label: 'TYT',
                    isSelected: _predictionMainTab == 0,
                    onTap: () => setState(() => _predictionMainTab = 0),
                    color: AppTheme.accentPurple,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildTabButton(
                    label: 'AYT',
                    isSelected: _predictionMainTab == 1,
                    onTap: () => setState(() => _predictionMainTab = 1),
                    color: AppTheme.accentBlue,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spacingMd),
          
          // AYT ise EA/Sayısal alt seçici
          if (_predictionMainTab == 1) ...[
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildTabButton(
                      label: 'EA (Eşit Ağırlık)',
                      isSelected: _predictionAytTab == 0,
                      onTap: () => setState(() => _predictionAytTab = 0),
                      color: AppTheme.accentBlue,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildTabButton(
                      label: 'Sayısal',
                      isSelected: _predictionAytTab == 1,
                      onTap: () => setState(() => _predictionAytTab = 1),
                      color: AppTheme.accentGreen,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spacingMd),
          ],
          
          // Seçime göre form göster
          if (_predictionMainTab == 0)
            _buildPredictionFormInline(
              title: 'TYT Net Tahmin',
              controllers: _tytControllers,
              accent: AppTheme.accentPurple,
            )
          else if (_predictionAytTab == 0)
            _buildPredictionFormInline(
              title: 'AYT EA Net Tahmin',
              controllers: _aytEaControllers,
              accent: AppTheme.accentBlue,
            )
          else
            _buildPredictionFormInline(
              title: 'AYT Sayısal Net Tahmin',
              controllers: _aytSayControllers,
              accent: AppTheme.accentGreen,
            ),
          
          const SizedBox(height: AppTheme.spacingLg),
          
          // Tahmin sonucu kartı
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingLg),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.radiusXl),
              boxShadow: AppTheme.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.accentGreen.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.trending_up_rounded,
                        color: AppTheme.accentGreen,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Tahmin Sonucu',
                      style: AppTheme.heading3.copyWith(
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.accentOrange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Sınava kadar',
                        style: AppTheme.caption.copyWith(
                          color: AppTheme.accentOrange,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Backend\'den gelen tahmin burada gösterilecek.',
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppTheme.spacingMd),
                  decoration: BoxDecoration(
                    gradient: AppTheme.greenGradient,
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                    boxShadow: AppTheme.glowShadow(AppTheme.accentGreen),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '+0.0 net',
                        style: AppTheme.heading1.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Python servisi eklendiğinde otomatik hesaplanacak.',
                        style: AppTheme.caption.copyWith(
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Hesaplama backend servisine bağlandığında çalışacak.',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Tahmini Hesapla'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentPurple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required Color color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          border: Border.all(
            color: isSelected ? color : Colors.transparent,
            width: 2,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: AppTheme.bodyMedium.copyWith(
              color: isSelected ? color : AppTheme.textSecondary,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPredictionFormInline({
    required String title,
    required Map<String, TextEditingController> controllers,
    required Color accent,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary),
        ),
        const SizedBox(height: AppTheme.spacingMd),
        ..._predictionMonths.map((month) {
          final controller = controllers[month]!;
          return Container(
            margin: const EdgeInsets.only(bottom: AppTheme.spacingMd),
            padding: const EdgeInsets.all(AppTheme.spacingMd),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              boxShadow: AppTheme.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: accent.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.event_note_rounded,
                        color: accent,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '$month Denemesi',
                      style: AppTheme.bodyLarge.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Opsiyonel',
                      style: AppTheme.caption.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Toplam net',
                    hintText: 'Örn: 85.5',
                    filled: true,
                    fillColor: AppTheme.surfaceLight,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      borderSide: BorderSide.none,
                    ),
                    suffixText: 'net',
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      body: FadeTransition(
        opacity: CurvedAnimation(
          parent: _animationController,
          curve: Curves.easeOut,
        ),
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
          _buildHeader(),
            SliverPersistentHeader(
              delegate: _StickyTabBarDelegate(
                TabBar(
              controller: _tabController,
                  labelColor: AppTheme.accentPurple,
                  unselectedLabelColor: AppTheme.textSecondary,
                  indicatorColor: AppTheme.accentPurple,
                  indicatorWeight: 3,
                  labelStyle: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w600),
                  unselectedLabelStyle: AppTheme.bodyMedium,
              tabs: const [
                    Tab(text: 'Denemeler'),
                    Tab(text: 'Grafik'),
                    Tab(text: 'Analiz'),
                    Tab(text: 'Net Tahmin'),
              ],
            ),
          ),
              pinned: true,
            ),
          ],
          body: TabBarView(
              controller: _tabController,
              children: [
                _buildTrialsTab(),
                _buildChartsTab(),
                _buildAnalysisTab(),
                _buildPredictionTab(),
              ],
            ),
          ),
      ),
      floatingActionButton: _tabController.index == 3 ? null : _buildFAB(),
    );
  }

  Widget _buildFAB() {
    return Container(
        decoration: BoxDecoration(
        gradient: AppTheme.greenGradient,
          borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.glowShadow(AppTheme.accentGreen),
        ),
        child: FloatingActionButton.extended(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AddTrialScreen()),
            );
          },
          icon: const Icon(Icons.add_rounded),
          label: const Text('Yeni Deneme'),
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
      ),
    );
  }
  
  Widget _buildHeader() {
    return Consumer<TrialProvider>(
      builder: (context, provider, child) {
        final trials = provider.trials;
        final stats = provider.stats;
        
        double improvement = stats?.lastChange ?? 0;
        double avgTotal = stats?.averageNet ?? 0;
        
        return SliverAppBar(
          expandedHeight: 220,
          floating: false,
          pinned: true,
          backgroundColor: AppTheme.accentPurple,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: const BoxDecoration(
                gradient: AppTheme.purpleGradient,
              ),
              child: Stack(
                children: [
                  // Decorative elements
                  Positioned(
                    top: -60,
                    right: -60,
                    child: Container(
                      width: 200,
                      height: 200,
          decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.1),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 20,
                    left: -30,
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.05),
                      ),
                    ),
                  ),
                  // Content
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spacingMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                                  Text(
                                    'Denemeler 📝',
                                    style: AppTheme.heading1.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        trials.isEmpty 
                          ? 'Henüz deneme eklenmemiş'
                          : '${trials.length} deneme yapıldı',
                                    style: AppTheme.bodyMedium.copyWith(
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                  if (avgTotal > 0)
                                _buildAverageCircle(avgTotal),
                            ],
                          ),
                          if (trials.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _GlassStatCard(
                                    icon: Icons.trending_up_rounded,
                                    value: improvement >= 0 
                                        ? '+${improvement.toStringAsFixed(1)}' 
                                        : improvement.toStringAsFixed(1),
                                    label: 'Son Değişim',
                                    valueColor: improvement >= 0 
                                        ? AppTheme.accentGreen 
                                        : AppTheme.error,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _GlassStatCard(
                                    icon: Icons.emoji_events_rounded,
                                    value: stats?.highestNet.toStringAsFixed(1) ?? '0',
                                    label: 'En Yüksek',
                                    valueColor: AppTheme.accentYellow,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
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
  }

  Widget _buildAverageCircle(double avgTotal) {
    return Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 70,
                          height: 70,
                          child: CircularProgressIndicator(
            value: (avgTotal / 120).clamp(0.0, 1.0),
                            strokeWidth: 6,
            strokeCap: StrokeCap.round,
                            backgroundColor: Colors.white.withOpacity(0.3),
                            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),
                        Column(
          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              avgTotal.toStringAsFixed(0),
              style: AppTheme.heading3.copyWith(
                                color: Colors.white,
                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
              'Ort.',
              style: AppTheme.caption.copyWith(
                color: Colors.white.withOpacity(0.8),
                              ),
                            ),
                          ],
                        ),
                      ],
    );
  }
  
  Widget _buildTrialsTab() {
    return Consumer<TrialProvider>(
      builder: (context, provider, child) {
        final allTrials = provider.trials;
        
        if (allTrials.isEmpty) {
          return _buildEmptyState();
        }
        
        // Seçime göre filtrele ve sırala
        final selectedType = _trialsTab == 0 ? 'TYT' : 'AYT';
        final filteredTrials = allTrials.where((t) => t.examType == selectedType).toList()
          ..sort((a, b) => b.examDate.compareTo(a.examDate));
        
        return Column(
          children: [
            // TYT / AYT seçici
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.spacingMd,
                AppTheme.spacingMd,
                AppTheme.spacingMd,
                0,
              ),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                  boxShadow: AppTheme.cardShadow,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildTabButton(
                        label: 'TYT',
                        isSelected: _trialsTab == 0,
                        onTap: () => setState(() => _trialsTab = 0),
                        color: AppTheme.accentPurple,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildTabButton(
                        label: 'AYT',
                        isSelected: _trialsTab == 1,
                        onTap: () => setState(() => _trialsTab = 1),
                        color: AppTheme.accentBlue,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spacingMd),
            
            // Deneme listesi
            Expanded(
              child: filteredTrials.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.assignment_outlined,
                            size: 48,
                            color: AppTheme.textMuted,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '$selectedType denemesi bulunamadı',
                            style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () => provider.loadTrials(),
                      color: AppTheme.accentPurple,
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(
                          AppTheme.spacingMd,
                          0,
                          AppTheme.spacingMd,
                          100,
                        ),
                        itemCount: filteredTrials.length,
                        itemBuilder: (context, index) {
                          final trial = filteredTrials[index];
                          final previousTrial = index < filteredTrials.length - 1 ? filteredTrials[index + 1] : null;
                          final isImproved = previousTrial != null && trial.totalNet > previousTrial.totalNet;
                          
                          return _ModernExamCard(
                            trial: trial,
                            isImproved: isImproved,
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('${trial.name} detayı yakında'),
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                                  ),
                                ),
                              );
                            },
                            onDelete: () => _deleteTrial(context, trial),
                          );
                        },
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingXl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppTheme.accentPurple.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.quiz_outlined,
                size: 50,
                color: AppTheme.accentPurple,
              ),
            ),
            const SizedBox(height: AppTheme.spacingLg),
            Text(
              'Henüz deneme yok',
              style: AppTheme.heading2.copyWith(color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              'İlk denemenizi eklemek için\n+ butonuna tıklayın',
              style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildChartsTab() {
    return Consumer<TrialProvider>(
      builder: (context, provider, child) {
        final allTrials = provider.trials;
        
        if (allTrials.isEmpty) {
          return Center(
            child: Text(
              'Grafik görüntülemek için en az 1 deneme ekleyin',
              style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
            ),
          );
        }
        
        // Detaylı verileri yükle
        if (provider.detailedTrials.isEmpty && allTrials.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            provider.loadDetailedTrials();
          });
        }
        
        // Seçime göre filtrele ve sırala
        final selectedType = _chartTab == 0 ? 'TYT' : 'AYT';
        final filteredTrials = allTrials.where((t) => t.examType == selectedType).toList()
          ..sort((a, b) => b.examDate.compareTo(a.examDate));
        
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.spacingMd,
            AppTheme.spacingMd,
            AppTheme.spacingMd,
            100,
          ),
          child: Column(
            children: [
              // TYT / AYT seçici
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                  boxShadow: AppTheme.cardShadow,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildTabButton(
                        label: 'TYT',
                        isSelected: _chartTab == 0,
                        onTap: () => setState(() => _chartTab = 0),
                        color: AppTheme.accentPurple,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildTabButton(
                        label: 'AYT',
                        isSelected: _chartTab == 1,
                        onTap: () => setState(() => _chartTab = 1),
                        color: AppTheme.accentBlue,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.spacingLg),
              
              // Seçilen tür için grafikler
              if (filteredTrials.isEmpty)
                Container(
                  padding: const EdgeInsets.all(AppTheme.spacingXl),
                  decoration: AppTheme.cardDecoration(borderRadius: AppTheme.radiusXl),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.show_chart_rounded,
                          size: 48,
                          color: AppTheme.textMuted,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '$selectedType için deneme bulunamadı',
                          style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                _buildProgressChartFiltered(filteredTrials, selectedType),
                const SizedBox(height: 20),
                _buildStatsOverviewFiltered(filteredTrials, selectedType),
                const SizedBox(height: 20),
                _buildSubjectChartsSectionFiltered(provider, selectedType),
              ],
            ],
          ),
        );
      },
    );
  }
  
  Widget _buildProgressChartFiltered(List<TrialExamListItemDto> trials, String examType) {
    final color = examType == 'TYT' ? AppTheme.accentPurple : AppTheme.accentBlue;
    
    final sortedTrials = List<TrialExamListItemDto>.from(trials)
      ..sort((a, b) => a.examDate.compareTo(b.examDate));
    
    final spots = sortedTrials.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.totalNet);
    }).toList();
    
    if (spots.isEmpty) return const SizedBox();
    
    final maxY = (sortedTrials.map((t) => t.totalNet).reduce((a, b) => a > b ? a : b) * 1.2).ceilToDouble();
    
    return Container(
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
                  gradient: examType == 'TYT' ? AppTheme.purpleGradient : AppTheme.blueGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.show_chart_rounded, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                '$examType Net Gelişimi',
                style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: maxY / 5,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: AppTheme.surfaceLight,
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) => Text(
                        value.toInt().toString(),
                        style: AppTheme.caption.copyWith(color: AppTheme.textSecondary),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index >= 0 && index < sortedTrials.length) {
                          return Text(
                            '${index + 1}',
                            style: AppTheme.caption.copyWith(color: AppTheme.textSecondary),
                          );
                        }
                        return const SizedBox();
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: (spots.length - 1).toDouble(),
                minY: 0,
                maxY: maxY,
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: color,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(
                        radius: 5,
                        color: Colors.white,
                        strokeWidth: 3,
                        strokeColor: color,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          color.withOpacity(0.3),
                          color.withOpacity(0.0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildStatsOverviewFiltered(List<TrialExamListItemDto> trials, String examType) {
    final color = examType == 'TYT' ? AppTheme.accentPurple : AppTheme.accentBlue;
    
    final avgNet = trials.isNotEmpty 
        ? trials.map((t) => t.totalNet).reduce((a, b) => a + b) / trials.length 
        : 0.0;
    final highestNet = trials.isNotEmpty 
        ? trials.map((t) => t.totalNet).reduce((a, b) => a > b ? a : b) 
        : 0.0;
    final lowestNet = trials.isNotEmpty 
        ? trials.map((t) => t.totalNet).reduce((a, b) => a < b ? a : b) 
        : 0.0;
    
    return Container(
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
                  gradient: examType == 'TYT' ? AppTheme.purpleGradient : AppTheme.blueGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.analytics_rounded, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                '$examType İstatistikleri',
                style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  label: 'Ortalama',
                  value: avgNet.toStringAsFixed(1),
                  color: color,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  label: 'En Yüksek',
                  value: highestNet.toStringAsFixed(1),
                  color: AppTheme.accentGreen,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  label: 'En Düşük',
                  value: lowestNet.toStringAsFixed(1),
                  color: AppTheme.accentOrange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildStatItem({required String label, required String value, required Color color}) {
    return Column(
      children: [
        Text(
          value,
          style: AppTheme.heading2.copyWith(color: color),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTheme.caption.copyWith(color: AppTheme.textSecondary),
        ),
      ],
    );
  }
  
  Widget _buildSubjectChartsSectionFiltered(TrialProvider provider, String examType) {
    final allSubjectProgress = provider.getSubjectNetProgress();
    final allSubjectAverages = provider.getSubjectAverages();
    
    // Sınav türüne göre dersleri filtrele
    final tytSubjects = ['Türkçe', 'Matematik', 'Fen Bilimleri', 'Sosyal Bilimler'];
    final aytSubjects = ['Fizik', 'Kimya', 'Biyoloji', 'Matematik', 'Edebiyat', 'Tarih', 'Coğrafya', 'Felsefe'];
    
    final relevantSubjects = examType == 'TYT' ? tytSubjects : aytSubjects;
    
    final subjectProgress = Map.fromEntries(
      allSubjectProgress.entries.where((e) => relevantSubjects.contains(e.key))
    );
    final subjectAverages = Map.fromEntries(
      allSubjectAverages.entries.where((e) => relevantSubjects.contains(e.key))
    );
    
    if (subjectAverages.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(AppTheme.spacingLg),
        decoration: AppTheme.cardDecoration(borderRadius: AppTheme.radiusXl),
        child: Column(
          children: [
            const CircularProgressIndicator(color: AppTheme.accentPurple),
            const SizedBox(height: 16),
            Text(
              '$examType ders bazlı veriler yükleniyor...',
              style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
            ),
          ],
        ),
      );
    }
    
    final color = examType == 'TYT' ? AppTheme.accentPurple : AppTheme.accentBlue;
    
    // Ders renklerini belirle
    final subjectColors = <String, Color>{
      'Türkçe': const Color(0xFFE91E63),
      'Matematik': const Color(0xFF2196F3),
      'Fen Bilimleri': const Color(0xFF4CAF50),
      'Sosyal Bilimler': const Color(0xFFFF9800),
      'Fizik': const Color(0xFF9C27B0),
      'Kimya': const Color(0xFF00BCD4),
      'Biyoloji': const Color(0xFF8BC34A),
      'Tarih': const Color(0xFFFF5722),
      'Coğrafya': const Color(0xFF795548),
      'Felsefe': const Color(0xFF607D8B),
      'Din Kültürü': const Color(0xFF3F51B5),
      'Edebiyat': const Color(0xFFF44336),
    };
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Ders Bazlı Ortalamalar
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
                      gradient: examType == 'TYT' ? AppTheme.purpleGradient : AppTheme.blueGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.bar_chart_rounded, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '$examType Ders Bazlı Ortalamalar',
                    style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ...subjectAverages.entries.map((entry) {
                final subjectColor = subjectColors[entry.key] ?? color;
                final maxNet = _getMaxNetForSubject(entry.key);
                final progress = maxNet > 0 ? (entry.value / maxNet).clamp(0.0, 1.0) : 0.0;
                
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            entry.key,
                            style: AppTheme.bodyMedium.copyWith(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            '${entry.value.toStringAsFixed(1)} net',
                            style: AppTheme.bodyMedium.copyWith(
                              color: subjectColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 10,
                          backgroundColor: subjectColor.withOpacity(0.15),
                          valueColor: AlwaysStoppedAnimation<Color>(subjectColor),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        
        const SizedBox(height: 20),
        
        // Ders Bazlı Gelişim Grafikleri
        ...subjectProgress.entries.map((entry) {
          final subjectColor = subjectColors[entry.key] ?? color;
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _buildSubjectChart(entry.key, entry.value, subjectColor),
          );
        }),
      ],
    );
  }
  
  double _getMaxNetForSubject(String subjectName) {
    // TYT dersleri için max net değerleri
    final maxNets = {
      'Türkçe': 40.0,
      'Matematik': 40.0,
      'Fen Bilimleri': 20.0,
      'Sosyal Bilimler': 20.0,
      'Fizik': 14.0,
      'Kimya': 13.0,
      'Biyoloji': 13.0,
      'Tarih': 10.0,
      'Coğrafya': 6.0,
      'Felsefe': 12.0,
      'Din Kültürü': 6.0,
      'Edebiyat': 24.0,
    };
    return maxNets[subjectName] ?? 40.0;
  }
  
  Widget _buildSubjectChart(String subjectName, List<MapEntry<DateTime, double>> data, Color color) {
    if (data.length < 2) {
    return Container(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        decoration: AppTheme.cardDecoration(borderRadius: AppTheme.radiusMd),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
      decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.show_chart_rounded, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    subjectName,
                    style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    'Grafik için en az 2 deneme gerekli',
                    style: AppTheme.caption.copyWith(color: AppTheme.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    
    // Gelişim yüzdesini hesapla
    final firstValue = data.first.value;
    final lastValue = data.last.value;
    final improvement = lastValue - firstValue;
    final isPositive = improvement >= 0;
    
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      decoration: AppTheme.cardDecoration(
        borderRadius: AppTheme.radiusMd,
        shadow: AppTheme.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.show_chart_rounded, color: color, size: 20),
              ),
              const SizedBox(width: 12),
          Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subjectName,
                      style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '${data.length} deneme',
                      style: AppTheme.caption.copyWith(color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (isPositive ? AppTheme.accentGreen : AppTheme.error).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isPositive ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                      size: 14,
                      color: isPositive ? AppTheme.accentGreen : AppTheme.error,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${isPositive ? '+' : ''}${improvement.toStringAsFixed(1)}',
                      style: AppTheme.caption.copyWith(
                        color: isPositive ? AppTheme.accentGreen : AppTheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 150,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 5,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: AppTheme.textMuted.withOpacity(0.1),
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 25,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= data.length) return const SizedBox();
                        final date = data[index].key;
                        return Text(
                          '${date.day}/${date.month}',
                          style: AppTheme.caption.copyWith(
                            color: AppTheme.textMuted,
                            fontSize: 10,
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (value, meta) => Text(
                        value.toInt().toString(),
                        style: AppTheme.caption.copyWith(
                          color: AppTheme.textMuted,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: data.asMap().entries.map((entry) {
                      return FlSpot(entry.key.toDouble(), entry.value.value);
                    }).toList(),
                    isCurved: true,
                    color: color,
                    barWidth: 2.5,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(
                        radius: 4,
                        color: color,
                        strokeWidth: 2,
                        strokeColor: Colors.white,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          color.withOpacity(0.2),
                          color.withOpacity(0.0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
      ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildAnalysisTab() {
    return Consumer<TrialProvider>(
      builder: (context, provider, child) {
        final allTrials = provider.trials;
        
        if (allTrials.isEmpty) {
          return Center(
            child: Text(
              'Analiz için en az 1 deneme ekleyin',
              style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
            ),
          );
        }
        
        // Seçime göre filtrele ve sırala
        final selectedType = _analysisTab == 0 ? 'TYT' : 'AYT';
        final filteredTrials = allTrials.where((t) => t.examType == selectedType).toList()
          ..sort((a, b) => b.examDate.compareTo(a.examDate));
        
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.spacingMd,
            AppTheme.spacingMd,
            AppTheme.spacingMd,
            100,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // TYT / AYT seçici
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                  boxShadow: AppTheme.cardShadow,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildTabButton(
                        label: 'TYT',
                        isSelected: _analysisTab == 0,
                        onTap: () => setState(() => _analysisTab = 0),
                        color: AppTheme.accentPurple,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildTabButton(
                        label: 'AYT',
                        isSelected: _analysisTab == 1,
                        onTap: () => setState(() => _analysisTab = 1),
                        color: AppTheme.accentBlue,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.spacingLg),
              
              // Analiz içeriği
              if (filteredTrials.isEmpty)
                Container(
                  padding: const EdgeInsets.all(AppTheme.spacingXl),
                  decoration: AppTheme.cardDecoration(borderRadius: AppTheme.radiusXl),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.analytics_outlined,
                          size: 48,
                          color: AppTheme.textMuted,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '$selectedType için deneme bulunamadı',
                          style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                _buildSummaryCardFiltered(filteredTrials, selectedType),
                const SizedBox(height: 16),
                _buildProgressAnalysisFiltered(filteredTrials, selectedType),
              ],
            ],
          ),
        );
      },
    );
  }
  
  Widget _buildSummaryCardFiltered(List<TrialExamListItemDto> trials, String examType) {
    final totalTrials = trials.length;
    final avgNet = trials.isNotEmpty 
        ? trials.map((t) => t.totalNet).reduce((a, b) => a + b) / trials.length 
        : 0.0;
    final highestNet = trials.isNotEmpty 
        ? trials.map((t) => t.totalNet).reduce((a, b) => a > b ? a : b) 
        : 0.0;
    
    return Container(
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
                  gradient: examType == 'TYT' ? AppTheme.purpleGradient : AppTheme.blueGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.analytics_rounded, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                '$examType Özeti',
                style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingLg),
          _SummaryRow(label: 'Toplam Deneme', value: '$totalTrials'),
          _SummaryRow(label: 'Ortalama Net', value: '${avgNet.toStringAsFixed(1)} net'),
          _SummaryRow(
            label: 'En Yüksek Net',
            value: '${highestNet.toStringAsFixed(1)} net',
            valueColor: AppTheme.accentGreen,
          ),
        ],
      ),
    );
  }
  
  Widget _buildProgressAnalysisFiltered(List<TrialExamListItemDto> trials, String examType) {
    if (trials.length < 2) {
      return Container(
        padding: const EdgeInsets.all(AppTheme.spacingLg),
        decoration: AppTheme.cardDecoration(borderRadius: AppTheme.radiusXl),
        child: Center(
          child: Text(
            '$examType gelişim analizi için en az 2 deneme gerekli',
            style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
          ),
        ),
      );
    }
    
    final sortedTrials = List<TrialExamListItemDto>.from(trials)
      ..sort((a, b) => b.examDate.compareTo(a.examDate));
    
    final firstTrial = sortedTrials.last;
    final lastTrial = sortedTrials.first;
    final improvement = lastTrial.totalNet - firstTrial.totalNet;
    final isPositive = improvement >= 0;
    
    return Container(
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
                  gradient: isPositive ? AppTheme.greenGradient : const LinearGradient(
                    colors: [AppTheme.error, Color(0xFFFF6B6B)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isPositive ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$examType Gelişim Analizi',
                style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingLg),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${isPositive ? '+' : ''}${improvement.toStringAsFixed(1)} net',
                      style: AppTheme.heading2.copyWith(
                        color: isPositive ? AppTheme.accentGreen : AppTheme.error,
                      ),
                    ),
                    Text(
                      'İlk denemeye göre değişim',
                      style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingMd),
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingMd),
            decoration: BoxDecoration(
              color: (isPositive ? AppTheme.accentGreen : AppTheme.error).withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: Text(
              isPositive 
                ? '🎉 Tebrikler! $examType\'de ilk denemenize göre ${improvement.toStringAsFixed(1)} net artış gösterdiniz.'
                : '📚 $examType\'de son denemenizde ${improvement.abs().toStringAsFixed(1)} net azalma var. Çalışma planınızı gözden geçirin.',
              style: AppTheme.bodySmall.copyWith(
                color: isPositive ? AppTheme.accentGreen : AppTheme.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  void _deleteTrial(BuildContext context, TrialExamListItemDto trial) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        ),
        title: Text(
          'Deneme Sil',
          style: AppTheme.heading3.copyWith(color: AppTheme.textPrimary),
        ),
        content: Text(
          '${trial.name} adlı denemeyi silmek istediğinizden emin misiniz?',
          style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'İptal',
              style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              Provider.of<TrialProvider>(context, listen: false).deleteTrial(trial.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Deneme silindi'),
                  backgroundColor: AppTheme.error,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  ),
                ),
              );
            },
            child: Text(
              'Sil',
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Sticky Tab Bar Delegate
class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  
  _StickyTabBarDelegate(this.tabBar);
  
  @override
  double get minExtent => tabBar.preferredSize.height;
  
  @override
  double get maxExtent => tabBar.preferredSize.height;
  
  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: AppTheme.surfaceLight,
      child: tabBar,
    );
  }
  
  @override
  bool shouldRebuild(covariant _StickyTabBarDelegate oldDelegate) => false;
}

// Glass Stat Card
class _GlassStatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color? valueColor;

  const _GlassStatCard({
    required this.icon, 
    required this.value,
    required this.label,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: AppTheme.glassDecoration(borderRadius: 16),
      child: Row(
        children: [
          Icon(icon, color: valueColor ?? Colors.white, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: AppTheme.bodyLarge.copyWith(
                    color: valueColor ?? Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  label,
                  style: AppTheme.caption.copyWith(
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Summary Row
class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
          label,
            style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
          ),
          Text(
            value,
            style: AppTheme.bodyMedium.copyWith(
              color: valueColor ?? AppTheme.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// Modern Exam Card
class _ModernExamCard extends StatelessWidget {
  final TrialExamListItemDto trial;
  final bool isImproved;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const _ModernExamCard({
    required this.trial,
    required this.isImproved,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final changeText = trial.netChange != null 
        ? (trial.netChange! >= 0 ? '+${trial.netChange!.toStringAsFixed(1)}' : trial.netChange!.toStringAsFixed(1))
        : '';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppTheme.spacingMd),
          decoration: BoxDecoration(
            color: AppTheme.cardLight,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(
              color: isImproved 
                  ? AppTheme.accentGreen.withOpacity(0.3) 
                  : AppTheme.textMuted.withOpacity(0.2),
              width: 1.5,
            ),
            boxShadow: AppTheme.softShadow,
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: isImproved 
                      ? AppTheme.greenGradient 
                      : null,
                  color: isImproved ? null : AppTheme.accentBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
                child: Icon(
                  isImproved ? Icons.trending_up_rounded : Icons.analytics_rounded,
                  color: isImproved ? Colors.white : AppTheme.accentBlue,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trial.name,
                      style: AppTheme.bodyLarge.copyWith(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${trial.examDate.day}/${trial.examDate.month}/${trial.examDate.year}',
                      style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: trial.examType == 'TYT' 
                                ? AppTheme.accentBlue.withOpacity(0.1) 
                                : AppTheme.accentPurple.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            trial.examType,
                            style: AppTheme.caption.copyWith(
                              color: trial.examType == 'TYT' 
                                  ? AppTheme.accentBlue 
                                  : AppTheme.accentPurple,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (changeText.isNotEmpty) ...[
                          const SizedBox(width: 8),
                    Text(
                            changeText,
                            style: AppTheme.caption.copyWith(
                              color: trial.netChange != null && trial.netChange! >= 0 
                                  ? AppTheme.accentGreen 
                                  : AppTheme.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    trial.totalNet.toStringAsFixed(1),
                    style: AppTheme.heading3.copyWith(
                      color: isImproved ? AppTheme.accentGreen : AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    'Net',
                    style: AppTheme.caption.copyWith(color: AppTheme.textSecondary),
                    ),
                ],
              ),
              if (onDelete != null) ...[
                const SizedBox(width: 8),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline_rounded),
                  color: AppTheme.error,
                  iconSize: 22,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
