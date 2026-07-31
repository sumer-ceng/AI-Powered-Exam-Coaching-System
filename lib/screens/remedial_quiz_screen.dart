import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/student_panel_service.dart';
import '../theme/app_theme.dart';

class RemedialQuizScreen extends StatefulWidget {
  final String subjectName;
  final String topicName;

  const RemedialQuizScreen({
    super.key,
    required this.subjectName,
    required this.topicName,
  });

  @override
  State<RemedialQuizScreen> createState() => _RemedialQuizScreenState();
}

class _RemedialQuizScreenState extends State<RemedialQuizScreen> {
  final StudentPanelService _studentService = StudentPanelService();
  final ApiService _apiService = ApiService();
  
  List<QuizQuestion> _questions = [];
  int _currentQuestionIndex = 0;
  int? _selectedOptionIndex;
  bool _isAnswered = false;
  int _correctCount = 0;
  int _wrongCount = 0;
  bool _isQuizFinished = false;
  bool _isSendingFeedback = false;
  bool _feedbackSent = false;
  
  Map<String, dynamic>? _targetTeacher;
  bool _isLoadingTeacher = true;

  @override
  void initState() {
    super.initState();
    _generateQuestions();
    _loadTeacher();
  }

  void _generateQuestions() {
    _questions = _getMockQuestionsForTopic(widget.subjectName, widget.topicName);
  }

  Future<void> _loadTeacher() async {
    setState(() => _isLoadingTeacher = true);
    try {
      final response = await _apiService.get('/api/StudentPanel/appointments/teachers');
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final List<dynamic> data = jsonDecode(response.body);
        final teachers = data.map((t) => {
          'id': t['id'],
          'name': '${t['name']} ${t['surname']}',
          'branch': t['branch'] ?? '',
          'avatarUrl': t['avatarUrl'] ?? '',
        }).toList();

        // Normalleştirilmiş konu veya ders adına göre öğretmen ara
        final cleanSubject = widget.subjectName.toLowerCase();
        
        Map<String, dynamic>? matchedTeacher;

        for (var teacher in teachers) {
          final branch = (teacher['branch'] as String).toLowerCase();
          
          if (cleanSubject.contains('matematik') && branch.contains('matematik')) {
            matchedTeacher = teacher;
            break;
          } else if (cleanSubject.contains('türkçe') && (branch.contains('türkçe') || branch.contains('edebiyat'))) {
            matchedTeacher = teacher;
            break;
          } else if (cleanSubject.contains('edebiyat') && branch.contains('edebiyat')) {
            matchedTeacher = teacher;
            break;
          } else if (cleanSubject.contains('fizik') && branch.contains('fizik')) {
            matchedTeacher = teacher;
            break;
          } else if (cleanSubject.contains('kimya') && branch.contains('kimya')) {
            matchedTeacher = teacher;
            break;
          } else if (cleanSubject.contains('biyoloji') && branch.contains('biyoloji')) {
            matchedTeacher = teacher;
            break;
          } else if (cleanSubject.contains('tarih') && branch.contains('tarih')) {
            matchedTeacher = teacher;
            break;
          } else if (cleanSubject.contains('coğrafya') && branch.contains('coğrafya')) {
            matchedTeacher = teacher;
            break;
          } else if (cleanSubject.contains('felsefe') && branch.contains('felsefe')) {
            matchedTeacher = teacher;
            break;
          } else if (cleanSubject.contains('din') && branch.contains('din')) {
            matchedTeacher = teacher;
            break;
          }
        }

        // Eğer eşleşen öğretmen yoksa listedeki ilk öğretmeni seçelim
        if (matchedTeacher == null && teachers.isNotEmpty) {
          matchedTeacher = teachers.first;
        }

        setState(() {
          _targetTeacher = matchedTeacher;
          _isLoadingTeacher = false;
        });
      } else {
        setState(() => _isLoadingTeacher = false);
      }
    } catch (e) {
      print('RemedialQuizScreen: Load teacher error: $e');
      setState(() => _isLoadingTeacher = false);
    }
  }

  void _handleOptionSelect(int index) {
    if (_isAnswered) return;
    setState(() {
      _selectedOptionIndex = index;
      _isAnswered = true;
      if (index == _questions[_currentQuestionIndex].correctOptionIndex) {
        _correctCount++;
      } else {
        _wrongCount++;
      }
    });
  }

  void _nextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _selectedOptionIndex = null;
        _isAnswered = false;
      });
    } else {
      setState(() {
        _isQuizFinished = true;
      });
    }
  }

  Future<void> _sendFeedback() async {
    if (_targetTeacher == null) return;
    setState(() => _isSendingFeedback = true);
    
    await _studentService.sendQuizFeedback(
      teacherId: _targetTeacher!['id'],
      subject: widget.subjectName,
      topic: widget.topicName,
      correctCount: _correctCount,
      wrongCount: _wrongCount,
    );

    setState(() {
      _isSendingFeedback = false;
      _feedbackSent = true;
    });

    if (mounted) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusMd)),
          title: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: AppTheme.accentGreen),
              const SizedBox(width: 8),
              const Text('Başarılı'),
            ],
          ),
          content: Text(
            'Konu analiz sonuçları ve çözdüğünüz sorular ${_targetTeacher!['name']} öğretmenine geri bildirim olarak başarıyla iletildi!',
            style: AppTheme.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // close dialog
                Navigator.pop(context); // go back to trial exam details
              },
              child: const Text('Kapat', style: TextStyle(color: AppTheme.accentPurple, fontWeight: FontWeight.bold)),
            )
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final progressValue = (_currentQuestionIndex + 1) / _questions.length;
    
    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      appBar: AppBar(
        title: Text(widget.topicName, style: AppTheme.heading3.copyWith(fontSize: 16)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: _isQuizFinished ? _buildResultsView() : _buildQuizView(progressValue),
        ),
      ),
    );
  }

  Widget _buildQuizView(double progressValue) {
    final question = _questions[_currentQuestionIndex];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Progress bar
        LinearProgressIndicator(
          value: progressValue,
          backgroundColor: Colors.grey[200],
          valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accentPurple),
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Soru ${_currentQuestionIndex + 1}/${_questions.length}',
              style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary, fontWeight: FontWeight.w700),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.accentPurple.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                widget.subjectName,
                style: AppTheme.caption.copyWith(color: AppTheme.accentPurple, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        // Question Box
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: AppTheme.softShadow,
            border: Border.all(color: const Color(0xFFF1F5F9)),
          ),
          child: Text(
            question.questionText,
            style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
          ),
        ),
        const SizedBox(height: 24),
        // Options List
        Expanded(
          child: ListView.builder(
            itemCount: question.options.length,
            itemBuilder: (context, i) {
              final optionLetter = String.fromCharCode(65 + i); // A, B, C, D...
              final optionText = question.options[i];
              
              Color cardBorderColor = const Color(0xFFE2E8F0);
              Color cardBgColor = Colors.white;
              Color prefixColor = AppTheme.textSecondary;
              Color prefixBgColor = const Color(0xFFF1F5F9);
              
              if (_isAnswered) {
                if (i == question.correctOptionIndex) {
                  // Doğru seçenek yeşil
                  cardBorderColor = AppTheme.accentGreen;
                  cardBgColor = AppTheme.accentGreen.withOpacity(0.08);
                  prefixColor = Colors.white;
                  prefixBgColor = AppTheme.accentGreen;
                } else if (_selectedOptionIndex == i) {
                  // Yanlış seçilen seçenek kırmızı
                  cardBorderColor = AppTheme.error;
                  cardBgColor = AppTheme.error.withOpacity(0.08);
                  prefixColor = Colors.white;
                  prefixBgColor = AppTheme.error;
                }
              } else if (_selectedOptionIndex == i) {
                // Seçilen ama henüz doğrulanmayan
                cardBorderColor = AppTheme.accentPurple;
                cardBgColor = AppTheme.accentPurple.withOpacity(0.05);
                prefixColor = Colors.white;
                prefixBgColor = AppTheme.accentPurple;
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: GestureDetector(
                  onTap: () => _handleOptionSelect(i),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardBgColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: cardBorderColor, width: 1.5),
                      boxShadow: AppTheme.softShadow,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: prefixBgColor,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              optionLetter,
                              style: TextStyle(color: prefixColor, fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            optionText,
                            style: AppTheme.bodyMedium.copyWith(
                              fontWeight: FontWeight.w500,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        // Explanation or Continue
        if (_isAnswered) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.07),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.blue.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded, color: Colors.blue, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    question.explanation,
                    style: AppTheme.bodySmall.copyWith(color: Colors.blue[800], fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _nextQuestion,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentPurple,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                _currentQuestionIndex == _questions.length - 1 ? 'Testi Tamamla' : 'Sonraki Soru',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildResultsView() {
    final totalXp = _correctCount * 15;
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 24),
          const Center(
            child: Icon(
              Icons.stars_rounded,
              color: AppTheme.accentYellow,
              size: 80,
            ),
          ),
          const SizedBox(height: 16),
          Text('Tebrikler!', style: AppTheme.heading2.copyWith(color: AppTheme.textPrimary)),
          Text(
            '${widget.topicName} eksiğini kapatmak için güzel bir pratik yaptın.',
            textAlign: TextAlign.center,
            style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 24),
          
          // Score Cards Row
          Row(
            children: [
              Expanded(
                child: _buildResultCard(
                  title: 'Doğru',
                  value: '$_correctCount',
                  color: AppTheme.accentGreen,
                  icon: Icons.check_circle_outline_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildResultCard(
                  title: 'Yanlış',
                  value: '$_wrongCount',
                  color: AppTheme.error,
                  icon: Icons.cancel_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildResultCard(
                  title: 'Kazanılan XP',
                  value: '+$totalXp',
                  color: AppTheme.accentYellow,
                  icon: Icons.flash_on_rounded,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 32),
          
          // Teacher feedback card
          if (_isLoadingTeacher)
            const Center(child: CircularProgressIndicator(color: AppTheme.accentPurple))
          else if (_targetTeacher != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: AppTheme.softShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'İlgili Branş Öğretmeni',
                    style: AppTheme.caption.copyWith(color: AppTheme.textSecondary, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: AppTheme.accentPurple.withOpacity(0.1),
                        child: Text(
                          _targetTeacher!['name'].substring(0, 1),
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.accentPurple),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _targetTeacher!['name'],
                              style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                            ),
                            Text(
                              _targetTeacher!['branch'],
                              style: AppTheme.caption.copyWith(color: AppTheme.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Soru çözümündeki başarı ve yanlış yaptığınız konularla ilgili analiz sonuçları öğretmeninizle paylaşılarak etüt ve ödevlendirme planlarında size öncelik tanınmasını sağlayacaktır.',
                    style: AppTheme.caption.copyWith(color: AppTheme.textSecondary, height: 1.5),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _isSendingFeedback || _feedbackSent ? null : _sendFeedback,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentPurple,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: _isSendingFeedback 
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Icon(Icons.send_rounded, size: 16),
                      label: Text(
                        _feedbackSent ? 'Sonuçlar İletildi' : 'Sonuçları Öğretmenime Gönder',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            const Center(child: Text('Ders öğretmeniniz bulunamadı.', style: TextStyle(color: AppTheme.textSecondary))),
            
          const SizedBox(height: 16),
          if (_feedbackSent)
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  side: const BorderSide(color: AppTheme.accentPurple),
                ),
                child: const Text('Geri Dön', style: TextStyle(color: AppTheme.accentPurple, fontWeight: FontWeight.bold)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildResultCard({
    required String title,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: AppTheme.caption.copyWith(color: color.withOpacity(0.85), fontSize: 10),
          ),
        ],
      ),
    );
  }

  List<QuizQuestion> _getMockQuestionsForTopic(String subject, String topic) {
    // Ders ve konu bazlı özelleştirilmiş, zengin şablon sorular üretir
    final cleanSubject = subject.toLowerCase();
    
    if (cleanSubject.contains('matematik')) {
      return [
        QuizQuestion(
          questionText: '$topic konusunda, x ve y birer tam sayı olmak üzere, 3x + 5y = 120 denklemini sağlayan kaç farklı (x,y) pozitif tam sayı ikilisi vardır?',
          options: ['6', '7', '8', '9'],
          correctOptionIndex: 1,
          explanation: '3x + 5y = 120 denkleminde x = 5k ve y = 24 - 3k olarak yazılır. Pozitif olmaları için k değerleri {1, 2, 3, 4, 5, 6, 7} olmak üzere 7 farklı değer alır.',
        ),
        QuizQuestion(
          questionText: '$topic konusu ile ilgili bir fonksiyon sorusunda f(x) = f(x-1) + x ve f(1) = 5 ise f(20) değeri kaçtır?',
          options: ['209', '214', '215', '220'],
          correctOptionIndex: 1,
          explanation: 'Teleskopik toplam yapıldığında f(20) = f(1) + 2 + 3 + ... + 20 = 5 + (20*21/2 - 1) = 5 + 209 = 214 olur.',
        ),
        QuizQuestion(
          questionText: '$topic işlemlerinde, taban aritmetiğine göre (124)_x sayısı 10 tabanında 39\'a eşit olduğuna göre taban x kaçtır?',
          options: ['5', '6', '7', '8'],
          correctOptionIndex: 0,
          explanation: '1*x^2 + 2*x^1 + 4 = 39 denkleminden x^2 + 2x - 35 = 0 elde edilir. Buradan (x-5)(x+7)=0 olur. Taban pozitif olacağından x = 5 bulunur.',
        ),
      ];
    } else if (cleanSubject.contains('türkçe') || cleanSubject.contains('edebiyat')) {
      return [
        QuizQuestion(
          questionText: '$topic konusunda aşağıdaki cümlelerin hangisinde bir yazım veya anlatım bozukluğu yapılmıştır?',
          options: [
            'Dünkü toplantıda herkes kendi fikrini savundu.',
            'Yarışmadaki katılım oranının yüksek olması sevindirdi.',
            'Olayı duyar duymaz hemen olay yerine intikal ettik.',
            'Evrakları eksiksiz doldurup, sekretere teslim etti.',
          ],
          correctOptionIndex: 2,
          explanation: '"Duyar duymaz" ifadesi ile "hemen" kelimesinin bir arada kullanılması gereksiz sözcük kullanımından kaynaklanan anlatım bozukluğudur.',
        ),
        QuizQuestion(
          questionText: 'Aşağıdakilerden hangisi $topic konusundaki dil bilgisi veya yapı kurallarına uygun bir örnektir?',
          options: [
            'Sıralı cümlelerde özne ortaklığı bulunmak zorundadır.',
            'Edat tümleçleri yüklemin anlamını yönsel olarak etkiler.',
            'Fiilimsi ekleri eklendiği fiili isim soylu yapar.',
            'Zincirleme isim tamlamalarında en az dört isim bulunur.',
          ],
          correctOptionIndex: 2,
          explanation: 'Fiilimsi ekleri fiil kök ve gövdelerine gelerek onları cümlede isim, sıfat veya zarf görevinde kullanabilmemizi sağlar; yani isim soylu yaparlar.',
        ),
      ];
    } else {
      // Diğer fen ve sosyal dersler için genel şablon
      return [
        QuizQuestion(
          questionText: '$topic ile ilgili yapılan bir deneyde, değişkenlerin kontrol altında tutulmasının temel sebebi nedir?',
          options: [
            'Deneyin daha hızlı sonuçlanmasını sağlamak',
            'Sadece bağımsız değişkenin bağımlı değişken üzerindeki etkisini ölçmek',
            'Hata payını tamamen sıfıra indirmek',
            'Deney araçlarının ömrünü uzatmak',
          ],
          correctOptionIndex: 1,
          explanation: 'Kontrollü deneylerde tek bir bağımsız değişkenin etkisi incelenir. Diğer tüm etkenler kontrol altında sabit tutularak sonuçların doğruluğu sağlanır.',
        ),
        QuizQuestion(
          questionText: '$topic teorisine göre, aşağıdaki olayların hangisinde sistemin toplam enerjisi korunurken entropi artar?',
          options: [
            'Dışarıdan ısı alan izotermik genleşmede',
            'Yalıtılmış bir kapta gerçekleşen tersinmez gaz genleşmesinde',
            'Sürtünmesiz bir ortamda serbest düşüş yapan cisimde',
            'Sabit basınç altında eriyen buzdaki ısı alışverişinde',
          ],
          correctOptionIndex: 1,
          explanation: 'Yalıtılmış (izole) bir kapta toplam enerji sabittir. Tersinmez süreçlerde evrenin/sistemin entropisi her zaman artış gösterir.',
        ),
      ];
    }
  }
}

class QuizQuestion {
  final String questionText;
  final List<String> options;
  final int correctOptionIndex;
  final String explanation;

  QuizQuestion({
    required this.questionText,
    required this.options,
    required this.correctOptionIndex,
    required this.explanation,
  });
}
