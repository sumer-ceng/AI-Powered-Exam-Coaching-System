import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/trial_result.dart';
import '../providers/trial_provider.dart';

class AddTrialScreen extends StatefulWidget {
  final TrialResult? existingTrial;
  
  const AddTrialScreen({super.key, this.existingTrial});

  @override
  State<AddTrialScreen> createState() => _AddTrialScreenState();
}

class _AddTrialScreenState extends State<AddTrialScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final Map<String, TextEditingController> _scoreControllers = {};
  
  String _selectedType = 'TYT';
  DateTime _selectedDate = DateTime.now();
  
  List<Subject> get _currentSubjects {
    return _selectedType == 'TYT' ? Subject.tytSubjects : Subject.aytSubjects;
  }
  
  @override
  void initState() {
    super.initState();
    
    if (widget.existingTrial != null) {
      final trial = widget.existingTrial!;
      _nameController.text = trial.name;
      _selectedType = trial.type;
      _selectedDate = trial.date;
      
      // Initialize score controllers with existing scores
      trial.scores.forEach((subject, score) {
        _scoreControllers[subject] = TextEditingController(text: score.toString());
      });
    }
    
    // Initialize controllers for all subjects
    for (var subject in _currentSubjects) {
      if (!_scoreControllers.containsKey(subject.name)) {
        _scoreControllers[subject.name] = TextEditingController();
      }
    }
  }
  
  @override
  void dispose() {
    _nameController.dispose();
    _scoreControllers.values.forEach((controller) => controller.dispose());
    super.dispose();
  }
  
  void _updateSubjects() {
    // Clear existing controllers
    _scoreControllers.clear();
    
    // Initialize new controllers for current type
    for (var subject in _currentSubjects) {
      _scoreControllers[subject.name] = TextEditingController();
    }
    
    setState(() {});
  }
  
  Future<void> _saveTrial() async {
    if (!_formKey.currentState!.validate()) return;
    
    final scores = <String, int>{};
    bool hasValidScores = false;
    
    _scoreControllers.forEach((subject, controller) {
      if (controller.text.isNotEmpty) {
        final score = int.tryParse(controller.text);
        if (score != null && score >= 0) {
          scores[subject] = score;
          hasValidScores = true;
        }
      }
    });
    
    if (!hasValidScores) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('En az bir ders için net sayısı girmelisiniz'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    final trial = TrialResult(
      id: widget.existingTrial?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text,
      date: _selectedDate,
      scores: scores,
      type: _selectedType,
    );
    
    final provider = Provider.of<TrialProvider>(context, listen: false);
    
    if (widget.existingTrial != null) {
      await provider.updateTrial(widget.existingTrial!.id, trial);
    } else {
      await provider.addTrial(trial);
    }
    
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.existingTrial != null ? 'Deneme güncellendi' : 'Deneme eklendi'),
          backgroundColor: const Color(0xFF58CC02),
        ),
      );
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(widget.existingTrial != null ? 'Deneme Düzenle' : 'Yeni Deneme Ekle'),
        backgroundColor: const Color(0xFFCE82FF),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _saveTrial,
            child: const Text(
              'Kaydet',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Deneme Bilgileri
              _buildInfoCard(),
              const SizedBox(height: 16),
              
              // Net Girişi
              _buildScoreCard(),
              const SizedBox(height: 24),
              
              // Kaydet Butonu
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saveTrial,
                  icon: const Icon(Icons.save),
                  label: Text(widget.existingTrial != null ? 'Güncelle' : 'Kaydet'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF58CC02),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Deneme Bilgileri',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          
          // Deneme Adı
          TextFormField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: 'Deneme Adı',
              hintText: 'Örn: TYT Deneme 5',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.assignment),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Deneme adı boş olamaz';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          
          // Deneme Türü
          DropdownButtonFormField<String>(
            value: _selectedType,
            decoration: InputDecoration(
              labelText: 'Deneme Türü',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.category),
            ),
            items: const [
              DropdownMenuItem(value: 'TYT', child: Text('TYT')),
              DropdownMenuItem(value: 'AYT', child: Text('AYT')),
            ],
            onChanged: (value) {
              if (value != null && value != _selectedType) {
                setState(() {
                  _selectedType = value;
                });
                _updateSubjects();
              }
            },
          ),
          const SizedBox(height: 16),
          
          // Tarih
          InkWell(
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: _selectedDate,
                firstDate: DateTime.now().subtract(const Duration(days: 365)),
                lastDate: DateTime.now(),
              );
              if (date != null) {
                setState(() {
                  _selectedDate = date;
                });
              }
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, color: Colors.grey),
                  const SizedBox(width: 12),
                  Text(
                    '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                    style: const TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildScoreCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Net Sayıları',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          
          // Ders netlerini girme alanları
          ...(_currentSubjects.map((subject) => _buildSubjectScoreField(subject)).toList()),
        ],
      ),
    );
  }
  
  Widget _buildSubjectScoreField(Subject subject) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: subject.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                subject.shortName,
                style: TextStyle(
                  color: subject.color,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: TextFormField(
              controller: _scoreControllers[subject.name],
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: '${subject.name} Net',
                hintText: '0-${subject.maxQuestions}',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixText: '/ ${subject.maxQuestions}',
              ),
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  final score = int.tryParse(value);
                  if (score == null) {
                    return 'Geçerli bir sayı girin';
                  }
                  if (score < 0 || score > subject.maxQuestions) {
                    return '0-${subject.maxQuestions} arasında olmalı';
                  }
                }
                return null;
              },
            ),
          ),
        ],
      ),
    );
  }
}
