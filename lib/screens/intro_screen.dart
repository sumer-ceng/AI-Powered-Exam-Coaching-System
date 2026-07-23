import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state_provider.dart';
import '../theme/app_theme.dart';
import 'auth_screen.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  final List<_IntroPageData> _pages = [
    _IntroPageData(
      title: 'CoMentor\'a Hoş Geldin!',
      subtitle: 'Yapay zeka destekli sınav koçun ile başarı yolculuğuna başla',
      icon: Icons.psychology_rounded,
      gradient: AppTheme.primaryGradient,
      accentColor: AppTheme.accentPurple,
    ),
    _IntroPageData(
      title: 'Akıllı Ders Programı',
      subtitle: 'Sana özel hazırlanan günlük program ile zamanını en verimli şekilde kullan',
      icon: Icons.calendar_month_rounded,
      gradient: AppTheme.blueGradient,
      accentColor: AppTheme.accentBlue,
    ),
    _IntroPageData(
      title: 'Pomodoro Tekniği',
      subtitle: '25 dakika çalış, 5 dakika dinlen. Odaklanmayı öğren ve verimini artır',
      icon: Icons.timer_rounded,
      gradient: AppTheme.orangeGradient,
      accentColor: AppTheme.accentOrange,
    ),
    _IntroPageData(
      title: 'Deneme Analizi',
      subtitle: 'Deneme sonuçlarını gir, güçlü ve zayıf yönlerini keşfet',
      icon: Icons.analytics_rounded,
      gradient: AppTheme.greenGradient,
      accentColor: AppTheme.accentGreen,
    ),
    _IntroPageData(
      title: 'Lig Sistemi',
      subtitle: 'XP kazan, rozetler topla ve arkadaşlarınla yarış',
      icon: Icons.emoji_events_rounded,
      gradient: AppTheme.purpleGradient,
      accentColor: AppTheme.accentYellow,
    ),
    _IntroPageData(
      title: 'Hazır mısın?',
      subtitle: 'Hedeflerine ulaşmak için ilk adımı at!',
      icon: Icons.rocket_launch_rounded,
      gradient: AppTheme.primaryGradient,
      accentColor: AppTheme.accentPurple,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(_pulseController);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _goToAuth();
    }
  }

  void _goToAuth() {
    Provider.of<AppStateProvider>(context, listen: false).completeIntro();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const AuthScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          return Container(
            decoration: const BoxDecoration(
              gradient: AppTheme.darkGradient,
            ),
            child: Stack(
              children: [
                // Animated background elements
                _buildBackgroundOrb(0, _pulseAnimation.value),
                _buildBackgroundOrb(1, _pulseAnimation.value),
                _buildBackgroundOrb(2, _pulseAnimation.value),
                // Main content
                SafeArea(
                  child: Column(
                    children: [
                      // Skip button
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.spacingMd,
                          vertical: AppTheme.spacingSm,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (_currentPage < _pages.length - 1)
                              TextButton(
                                onPressed: _goToAuth,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Atla',
                                      style: AppTheme.bodyMedium.copyWith(
                                        color: AppTheme.textOnDarkMuted,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      size: 14,
                                      color: AppTheme.textOnDarkMuted,
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                      // Progress indicator
                      _buildProgressIndicator(),
                      // Page content
                      Expanded(
                        child: PageView.builder(
                          controller: _pageController,
                          onPageChanged: (index) {
                            setState(() => _currentPage = index);
                          },
                          itemCount: _pages.length,
                          itemBuilder: (context, index) {
                            return _IntroPage(
                              data: _pages[index],
                              isLastPage: index == _pages.length - 1,
                              pulseValue: _pulseAnimation.value,
                            );
                          },
                        ),
                      ),
                      // Bottom navigation
                      _buildBottomNavigation(),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBackgroundOrb(int index, double pulseValue) {
    final positions = [
      const Offset(-50, 100),
      const Offset(250, 300),
      const Offset(100, 600),
    ];
    final sizes = [180.0, 150.0, 200.0];
    final colors = [
      AppTheme.accentPurple,
      AppTheme.accentBlue,
      AppTheme.accentCyan,
    ];

    return Positioned(
      left: positions[index].dx,
      top: positions[index].dy + (pulseValue * 20 - 10),
      child: Container(
        width: sizes[index],
        height: sizes[index],
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              colors[index].withOpacity(0.2 + pulseValue * 0.1),
              colors[index].withOpacity(0.0),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingLg,
        vertical: AppTheme.spacingMd,
      ),
      child: Row(
        children: List.generate(
          _pages.length,
          (index) => Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              height: 4,
              decoration: BoxDecoration(
                gradient: index <= _currentPage
                    ? _pages[_currentPage].gradient
                    : null,
                color: index <= _currentPage
                    ? null
                    : Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(2),
                boxShadow: index <= _currentPage
                    ? [
                        BoxShadow(
                          color: _pages[_currentPage].accentColor.withOpacity(0.5),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    final isLastPage = _currentPage == _pages.length - 1;
    
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingLg),
      child: Row(
        children: [
          // Page counter
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacingMd,
              vertical: AppTheme.spacingSm,
            ),
            decoration: AppTheme.glassDecoration(borderRadius: AppTheme.radiusSm),
            child: Text(
              '${_currentPage + 1}/${_pages.length}',
              style: AppTheme.bodySmall.copyWith(
                color: AppTheme.textOnDarkMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Spacer(),
          // Next/Start button
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            decoration: BoxDecoration(
              gradient: isLastPage
                  ? AppTheme.primaryGradient
                  : _pages[_currentPage].gradient,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              boxShadow: AppTheme.glowShadow(
                isLastPage ? AppTheme.accentPurple : _pages[_currentPage].accentColor,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _nextPage,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isLastPage ? AppTheme.spacingLg : AppTheme.spacingMd,
                    vertical: AppTheme.spacingMd,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isLastPage) ...[
                        Text(
                          'Başlayalım',
                          style: AppTheme.bodyLarge.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacingSm),
                      ],
                      Icon(
                        isLastPage
                            ? Icons.arrow_forward_rounded
                            : Icons.arrow_forward_ios_rounded,
                        color: Colors.white,
                        size: isLastPage ? 24 : 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IntroPage extends StatelessWidget {
  final _IntroPageData data;
  final bool isLastPage;
  final double pulseValue;

  const _IntroPage({
    required this.data,
    required this.isLastPage,
    required this.pulseValue,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final iconSize = (size.height * 0.18).clamp(100.0, 160.0);
    final topSpacing = (size.height * 0.04).clamp(10.0, 40.0);
    final spacingAfterIcon = (size.height * 0.05).clamp(16.0, 48.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight,
            ),
            child: IntrinsicHeight(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingLg),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(height: topSpacing),
                    // Animated icon container
                    TweenAnimationBuilder<double>(
                      key: ValueKey(data.title),
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.elasticOut,
                      builder: (context, value, child) {
                        return Transform.scale(
                          scale: value,
                          child: Container(
                            width: iconSize,
                            height: iconSize,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: data.gradient,
                              boxShadow: [
                                BoxShadow(
                                  color: data.accentColor.withOpacity(0.3 + pulseValue * 0.2),
                                  blurRadius: 40 + pulseValue * 20,
                                  spreadRadius: pulseValue * 10,
                                ),
                              ],
                            ),
                            child: Icon(
                              data.icon,
                              size: iconSize * 0.5,
                              color: Colors.white,
                            ),
                          ),
                        );
                      },
                    ),
                    SizedBox(height: spacingAfterIcon),
                    // Title with animation
                    TweenAnimationBuilder<double>(
                      key: ValueKey('${data.title}_title'),
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOut,
                      builder: (context, value, child) {
                        return Transform.translate(
                          offset: Offset(0, 30 * (1 - value)),
                          child: Opacity(
                            opacity: value,
                            child: ShaderMask(
                              shaderCallback: (bounds) => data.gradient.createShader(bounds),
                              child: Text(
                                data.title,
                                style: AppTheme.heading1.copyWith(
                                  color: Colors.white,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: AppTheme.spacingMd),
                    // Subtitle with animation
                    TweenAnimationBuilder<double>(
                      key: ValueKey('${data.title}_subtitle'),
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.easeOut,
                      builder: (context, value, child) {
                        return Transform.translate(
                          offset: Offset(0, 30 * (1 - value)),
                          child: Opacity(
                            opacity: value,
                            child: Text(
                              data.subtitle,
                              style: AppTheme.bodyLarge.copyWith(
                                color: AppTheme.textOnDarkMuted,
                                height: 1.6,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      },
                    ),
                    // Feature highlights for non-last pages
                    if (!isLastPage) ...[
                      const SizedBox(height: AppTheme.spacingXl),
                      _buildFeatureHighlight(),
                    ],
                    SizedBox(height: topSpacing),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFeatureHighlight() {
    final features = _getFeatures();
    if (features.isEmpty) return const SizedBox.shrink();

    return TweenAnimationBuilder<double>(
      key: ValueKey('${data.title}_features'),
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Container(
            padding: const EdgeInsets.all(AppTheme.spacingMd),
            decoration: AppTheme.glassDecoration(borderRadius: AppTheme.radiusLg),
            child: Column(
              children: features.asMap().entries.map((entry) {
                final index = entry.key;
                final feature = entry.value;
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index < features.length - 1 ? AppTheme.spacingSm : 0,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          gradient: data.gradient,
                          borderRadius: BorderRadius.circular(AppTheme.radiusXs),
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: AppTheme.spacingSm),
                      Expanded(
                        child: Text(
                          feature,
                          style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.textOnDarkMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  List<String> _getFeatures() {
    if (data.icon == Icons.psychology_rounded) {
      return [
        'Kişiselleştirilmiş öğrenme deneyimi',
        'Yapay zeka destekli öneriler',
      ];
    } else if (data.icon == Icons.calendar_month_rounded) {
      return [
        'Günlük ve haftalık planlama',
        'Akıllı hatırlatmalar',
      ];
    } else if (data.icon == Icons.timer_rounded) {
      return [
        'Odaklanma süresini artır',
        'Verimlilik takibi',
      ];
    } else if (data.icon == Icons.analytics_rounded) {
      return [
        'Detaylı performans analizi',
        'Zayıf konuları tespit et',
      ];
    } else if (data.icon == Icons.emoji_events_rounded) {
      return [
        'Sınıf ve okul ligi',
        'Rozet ve başarı sistemi',
      ];
    }
    return [];
  }
}

class _IntroPageData {
  final String title;
  final String subtitle;
  final IconData icon;
  final LinearGradient gradient;
  final Color accentColor;

  _IntroPageData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.accentColor,
  });
}
