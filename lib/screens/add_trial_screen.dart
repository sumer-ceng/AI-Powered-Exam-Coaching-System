import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/trial_exam_models.dart';
import '../providers/trial_provider.dart';

class AddTrialScreen extends StatefulWidget {
  final TrialExamDto? existingTrial;
  
  const AddTrialScreen({super.key, this.existingTrial});

  @override
  State<AddTrialScreen> createState() => _AddTrialScreenState();
}

class _AddTrialScreenState extends State<AddTrialScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final Map<int, Map<String, TextEditingController>> _scoreControllers = {};
  
  String _selectedType = 'TYT';
  DateTime _selectedDate = DateTime.now();
  List<SubjectDto> _subjects = [];
  bool _isLoading = false;
  
  @override
  void initState() {
    super.initState();
    
    // Load subjects
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSubjects();
    });
    
    if (widget.existingTrial != null) {
      final trial = widget.existingTrial!;
      _nameController.text = trial.name;
      _selectedType = trial.examType;
      _selectedDate = trial.examDate;
    }
  }
  
  Future<void> _loadSubjects() async {
    final provider = Provider.of<TrialProvider>(context, listen: false);
    await provider.loadSubjects(examType: _selectedType);
    setState(() {
      // API already filters by examType, so use subjects directly
      _subjects = provider.subjects;
      _initializeControllers();
    });
  }
  
  void _initializeControllers() {
    _scoreControllers.clear();
    for (var subject in _subjects) {
      _scoreControllers[subject.id] = {
        'correct': TextEditingController(),
        'wrong': TextEditingController(),
      };
    }
  }
  
  @override
  void dispose() {
    _nameController.dispose();
    for (var controllers in _scoreControllers.values) {
      controllers['correct']?.dispose();
      controllers['wrong']?.dispose();
    }
    super.dispose();
  }
  
  void _updateSubjects() async {
    final provider = Provider.of<TrialProvider>(context, listen: false);
    await provider.loadSubjects(examType: _selectedType);
    setState(() {
      // API already filters by examType, so use subjects directly
      _subjects = provider.subjects;
      _initializeControllers();
    });
  }
  
  Future<void> _saveTrial() async {
    if (!_formKey.currentState!.validate()) return;
    
    final subjectScores = <SubjectScoreRequest>[];
    bool hasValidScores = false;
    
    _scoreControllers.forEach((subjectId, controllers) {
      final correct = int.tryParse(controllers['correct']?.text ?? '') ?? 0;
      final wrong = int.tryParse(controllers['wrong']?.text ?? '') ?? 0;
      
      if (correct > 0 || wrong > 0) {
        subjectScores.add(SubjectScoreRequest(
          subjectId: subjectId,
          correctAnswers: correct,
          wrongAnswers: wrong,
          emptyAnswers: 0,
        ));
        hasValidScores = true;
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
    
    setState(() => _isLoading = true);
    
    final provider = Provider.of<TrialProvider>(context, listen: false);
    
    if (widget.existingTrial != null) {
      final request = UpdateTrialExamRequest(
        name: _nameController.text,
        examDate: _selectedDate,
        subjectScores: subjectScores,
      );
      await provider.updateTrial(widget.existingTrial!.id, request);
    } else {
      final request = CreateTrialExamRequest(
        name: _nameController.text,
        examType: _selectedType,
        examDate: _selectedDate,
        subjectScores: subjectScores,
      );
      await provider.createTrial(request);
    }
    
    setState(() => _isLoading = false);
    
    if (mounted) {
      if (provider.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.error!),
            backgroundColor: Colors.red,
          ),
        );
        provider.clearError();
      } else {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.existingTrial != null ? 'Deneme güncellendi' : 'Deneme eklendi'),
            backgroundColor: const Color(0xFF58CC02),
          ),
        );
      }
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: _buildContent(context),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 48, 16, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFCE82FF), Color(0xFF9C27B0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
          ),
          Expanded(
            child: Text(
              widget.existingTrial != null ? 'Deneme Düzenle' : 'Yeni Deneme Ekle',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          _isLoading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : TextButton(
                  onPressed: _saveTrial,
                  child: const Text(
                    'Kaydet',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Form(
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
            Container(
              width: double.infinity,
              height: 56,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF58CC02), Color(0xFF4CAF50)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF58CC02).withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _saveTrial,
                icon: _isLoading 
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: Text(widget.existingTrial != null ? 'Güncelle' : 'Kaydet'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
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
            onChanged: widget.existingTrial != null ? null : (value) {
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Net Sayıları',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                'Doğru / Yanlış',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          if (_subjects.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(),
              ),
            )
          else
            ...(_subjects.map((subject) => _buildSubjectScoreField(subject)).toList()),
        ],
      ),
    );
  }
  
  Widget _buildSubjectScoreField(SubjectDto subject) {
    final controllers = _scoreControllers[subject.id];
    if (controllers == null) return const SizedBox();
    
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
                  fontSize: 10,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject.name,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: controllers['correct'],
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Doğru',
                          hintText: '0',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          isDense: true,
                        ),
                        style: const TextStyle(fontSize: 14),
                        validator: (value) {
                          if (value != null && value.isNotEmpty) {
                            final score = int.tryParse(value);
                            if (score == null || score < 0 || score > subject.maxQuestions) {
                              return '0-${subject.maxQuestions}';
                            }
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: controllers['wrong'],
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Yanlış',
                          hintText: '0',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          isDense: true,
                        ),
                        style: const TextStyle(fontSize: 14),
                        validator: (value) {
                          if (value != null && value.isNotEmpty) {
                            final score = int.tryParse(value);
                            if (score == null || score < 0 || score > subject.maxQuestions) {
                              return '0-${subject.maxQuestions}';
                            }
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '/${subject.maxQuestions}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
