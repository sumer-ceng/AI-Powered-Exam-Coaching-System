import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state_provider.dart';
import 'auth_screen.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  final Color _brand = const Color(0xFF0A2342);

  final List<_IntroPageData> _pages = [
    _IntroPageData(
      title: 'Başarı yolunda sana özel rehberlik yapan yapay zekâ destekli sınav koçun CoMentor',
      subtitle: 'Hedeflerine uygun kişiselleştirilmiş koçluk deneyimi',
      icon: Icons.psychology,
    ),
    _IntroPageData(
      title: 'Akıllı Ders Programı',
      subtitle: 'Yapay zeka ile kişiselleştirilmiş günlük ders programı',
      icon: Icons.schedule,
    ),
    _IntroPageData(
      title: 'Gamifikasyon',
      subtitle: 'XP, rozet ve lig sistemi ile motivasyon',
      icon: Icons.emoji_events,
    ),
    _IntroPageData(
      title: 'Deneme Analizi',
      subtitle: 'Detaylı analiz ve gelişim takibi',
      icon: Icons.analytics,
    ),
    _IntroPageData(
      title: 'Video Önerileri',
      subtitle: 'Eksik konular için kişiselleştirilmiş video önerileri',
      icon: Icons.play_circle,
    ),
    _IntroPageData(
      title: 'Hazır mısın?',
      subtitle: 'Başarı yolculuğuna başlamak için kayıt ol',
      icon: Icons.rocket_launch,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeIntro();
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _completeIntro() {
    Provider.of<AppStateProvider>(context, listen: false).completeIntro();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const AuthScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Row(
                      children: List.generate(
                        _pages.length,
                        (index) => Expanded(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            height: 4,
                            decoration: BoxDecoration(
                              color: index <= _currentPage
                                  ? _brand
                                  : Colors.grey.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      onPageChanged: (index) {
                        setState(() {
                          _currentPage = index;
                        });
                      },
                      itemCount: _pages.length,
                      itemBuilder: (context, index) {
                        return _IntroPage(
                          data: _pages[index],
                          onNext: _nextPage,
                          onPrevious: _previousPage,
                          isLastPage: index == _pages.length - 1,
                          brand: _brand,
                          currentPage: index,
                        );
                      },
                    ),
                  ),
                ],
        ),
      ),
    );
  }
}

class _IntroPage extends StatelessWidget {
  final _IntroPageData data;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final bool isLastPage;
  final Color brand;
  final int currentPage;

  const _IntroPage({
    required this.data,
    required this.onNext,
    required this.onPrevious,
    required this.isLastPage,
    required this.brand,
    required this.currentPage,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: brand.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              data.icon,
              size: 60,
              color: brand,
            ),
          ),
          const SizedBox(height: 40),
          Text(
            data.title,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: brand,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            data.subtitle,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 60),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (currentPage > 0)
                IconButton(
                  onPressed: onPrevious,
                  icon: const Icon(Icons.arrow_back, size: 36),
                  color: brand,
                )
              else
                const SizedBox(width: 36),
              IconButton(
                onPressed: onNext,
                icon: const Icon(Icons.arrow_downward, size: 36),
                color: brand,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _IntroPageData {
  final String title;
  final String subtitle;
  final IconData icon;

  _IntroPageData({
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}
