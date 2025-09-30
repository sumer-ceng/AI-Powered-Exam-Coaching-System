import 'package:flutter/material.dart';

class CreateProgramScreen extends StatefulWidget {
  const CreateProgramScreen({super.key});

  @override
  State<CreateProgramScreen> createState() => _CreateProgramScreenState();
}

class _CreateProgramScreenState extends State<CreateProgramScreen> {
  int currentStep = 0;
  List<List<int>> selectedHours = List.generate(7, (index) => <int>[]);
  List<String> selectedSubjects = [];
  Map<String, List<String>> selectedTopics = {};

  final List<String> weekDays = [
    'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'
  ];

  final List<String> subjects = [
    'Matematik', 'Türkçe', 'Fizik', 'Kimya', 'Biyoloji', 
    'Tarih', 'Coğrafya', 'Felsefe', 'İngilizce', 'Edebiyat'
  ];

  final Map<String, List<String>> subjectTopics = {
    'Matematik': ['Fonksiyonlar', 'Türev', 'İntegral', 'Limit', 'Analitik Geometri', 'Trigonometri'],
    'Türkçe': ['Paragraf', 'Dil Bilgisi', 'Yapı Bilgisi', 'Anlam Bilgisi', 'Çizgi Roman'],
    'Fizik': ['Hareket', 'Kuvvet', 'Enerji', 'Elektrik', 'Manyetizma', 'Optik'],
    'Kimya': ['Atom', 'Bağlar', 'Asit-Baz', 'Elektrokimya', 'Organik Kimya', 'Çözelti'],
    'Biyoloji': ['Hücre', 'Genetik', 'Ekoloji', 'Sinir Sistemi', 'Dolaşım Sistemi', 'Hormonlar'],
    'Tarih': ['Osmanlı', 'Cumhuriyet', 'Dünya Savaşları', 'İlk Çağ', 'Orta Çağ', 'Yakın Çağ'],
    'Coğrafya': ['Fiziki Coğrafya', 'Beşeri Coğrafya', 'Türkiye Coğrafyası', 'İklim', 'Nüfus'],
    'Felsefe': ['Mantık', 'Bilgi Felsefesi', 'Ahlak', 'Siyaset Felsefesi', 'Din Felsefesi'],
    'İngilizce': ['Grammar', 'Vocabulary', 'Reading', 'Listening', 'Writing', 'Speaking'],
    'Edebiyat': ['Divan Edebiyatı', 'Tanzimat', 'Servet-i Fünun', 'Cumhuriyet Dönemi', 'Çağdaş Edebiyat'],
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildStepIndicator(),
            Expanded(
              child: _buildCurrentStep(),
            ),
            _buildNavigationButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back, color: Color(0xFF0A2342)),
          ),
          const Expanded(
            child: Text(
              'Program Oluştur',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0A2342),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 48), // AppBar balance
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          for (int i = 0; i < 4; i++) ...[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: i <= currentStep ? const Color(0xFF58CC02) : Colors.grey.withOpacity(0.3),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  '${i + 1}',
                  style: TextStyle(
                    color: i <= currentStep ? Colors.white : Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            if (i < 3) 
              Expanded(
                child: Container(
                  height: 2,
                  color: i < currentStep ? const Color(0xFF58CC02) : Colors.grey.withOpacity(0.3),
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
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1CB0F6), Color(0xFF2196F3)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.schedule, size: 48, color: Colors.white),
                SizedBox(height: 16),
                Text(
                  'Haftalık Zaman Planın',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Çalışabileceğin saatleri seç. Her gün için uygun olan saatleri tıkla.',
                  style: TextStyle(fontSize: 16, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          for (int dayIndex = 0; dayIndex < weekDays.length; dayIndex++) ...[
            _buildDayTimeSelector(dayIndex),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }

  Widget _buildDayTimeSelector(int dayIndex) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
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
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF1CB0F6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  weekDays[dayIndex],
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1CB0F6),
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '${selectedHours[dayIndex].length} saat seçili',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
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
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF58CC02) : Colors.grey.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF58CC02) : Colors.grey.withOpacity(0.3),
          ),
        ),
        child: Text(
          '${hour.toString().padLeft(2, '0')}:00',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.white : Colors.grey[700],
          ),
        ),
      ),
    );
  }

  Widget _buildSubjectSelectionStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF9600), Color(0xFFFF6B35)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.book, size: 48, color: Colors.white),
                SizedBox(height: 16),
                Text(
                  'Ders Seçimi',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Çalışmak istediğin dersleri seç. Birden fazla ders seçebilirsin.',
                  style: TextStyle(fontSize: 16, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: subjects.length,
            itemBuilder: (context, index) {
              return _buildSubjectCard(subjects[index]);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectCard(String subject) {
    bool isSelected = selectedSubjects.contains(subject);
    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            selectedSubjects.remove(subject);
            selectedTopics.remove(subject);
          } else {
            selectedSubjects.add(subject);
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFF9600).withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFFFF9600) : Colors.grey.withOpacity(0.3),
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
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFFF9600) : const Color(0xFFFF9600).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                _getSubjectIcon(subject),
                size: 20,
                color: isSelected ? Colors.white : const Color(0xFFFF9600),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                subject,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? const Color(0xFFFF9600) : Colors.black,
                ),
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: Color(0xFFFF9600),
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  IconData _getSubjectIcon(String subject) {
    switch (subject) {
      case 'Matematik': return Icons.calculate;
      case 'Türkçe': return Icons.menu_book;
      case 'Fizik': return Icons.science;
      case 'Kimya': return Icons.biotech;
      case 'Biyoloji': return Icons.nature;
      case 'Tarih': return Icons.museum;
      case 'Coğrafya': return Icons.public;
      case 'Felsefe': return Icons.psychology;
      case 'İngilizce': return Icons.language;
      case 'Edebiyat': return Icons.auto_stories;
      default: return Icons.book;
    }
  }

  Widget _buildTopicSelectionStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFCE82FF), Color(0xFF9C27B0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.topic, size: 48, color: Colors.white),
                SizedBox(height: 16),
                Text(
                  'Konu Seçimi',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Her ders için çalışmak istediğin konuları seç.',
                  style: TextStyle(fontSize: 16, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          for (String subject in selectedSubjects) ...[
            _buildSubjectTopicSection(subject),
            const SizedBox(height: 20),
          ],
        ],
      ),
    );
  }

  Widget _buildSubjectTopicSection(String subject) {
    List<String> topics = subjectTopics[subject] ?? [];
    List<String> selectedSubjectTopics = selectedTopics[subject] ?? [];
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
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
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFCE82FF).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getSubjectIcon(subject),
                  size: 20,
                  color: const Color(0xFFCE82FF),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                subject,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0A2342),
                ),
              ),
              const Spacer(),
              Text(
                '${selectedSubjectTopics.length}/${topics.length}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: topics.map((topic) => _buildTopicChip(subject, topic)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildTopicChip(String subject, String topic) {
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
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFCE82FF) : Colors.grey.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFFCE82FF) : Colors.grey.withOpacity(0.3),
          ),
        ),
        child: Text(
          topic,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.white : Colors.grey[700],
          ),
        ),
      ),
    );
  }

  Widget _buildAIProgramStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF58CC02), Color(0xFF4CAF50)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.psychology, size: 48, color: Colors.white),
                SizedBox(height: 16),
                Text(
                  'AI Destekli Program',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Yapay zeka koçun senin için kişiselleştirilmiş bir program hazırlıyor.',
                  style: TextStyle(fontSize: 16, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          
          // Özet bilgiler
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.withOpacity(0.1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Program Özeti',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0A2342),
                  ),
                ),
                const SizedBox(height: 16),
                _buildSummaryItem(
                  'Toplam Saat', 
                  '${_getTotalSelectedHours()} saat/hafta',
                  Icons.schedule,
                  const Color(0xFF1CB0F6),
                ),
                const SizedBox(height: 12),
                _buildSummaryItem(
                  'Seçilen Dersler', 
                  '${selectedSubjects.length} ders',
                  Icons.book,
                  const Color(0xFFFF9600),
                ),
                const SizedBox(height: 12),
                _buildSummaryItem(
                  'Toplam Konu', 
                  '${_getTotalSelectedTopics()} konu',
                  Icons.topic,
                  const Color(0xFFCE82FF),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          
          // AI işlem simülasyonu
          Container(
            padding: const EdgeInsets.all(20),
            child: const Column(
              children: [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF58CC02)),
                ),
                SizedBox(height: 16),
                Text(
                  'Programın hazırlanıyor...',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF0A2342),
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'AI koçun senin için en uygun programı oluşturuyor',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String title, String value, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 20, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Color(0xFF0A2342),
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          if (currentStep > 0)
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    currentStep--;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey.withOpacity(0.1),
                  foregroundColor: Colors.grey[700],
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Geri', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
          if (currentStep > 0) const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: _canProceed() ? _handleNext : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: _canProceed() ? const Color(0xFF58CC02) : Colors.grey.withOpacity(0.3),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(
                currentStep == 3 ? 'Programı Oluştur' : 'İleri',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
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
      });
    } else {
      // Program oluşturma tamamlandı
      _createProgram();
    }
  }

  void _createProgram() {
    // API bağlandığında bu fonksiyon kullanılacak
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Program başarıyla oluşturuldu! Ana sayfaya yönlendiriliyorsunuz...'),
        backgroundColor: Color(0xFF58CC02),
      ),
    );
    
    // 2 saniye sonra ana sayfaya dön
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.of(context).popUntil((route) => route.isFirst);
    });
  }

  int _getTotalSelectedHours() {
    return selectedHours.fold(0, (sum, dayHours) => sum + dayHours.length);
  }

  int _getTotalSelectedTopics() {
    return selectedTopics.values.fold(0, (sum, topics) => sum + topics.length);
  }
}
