import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/trial_result.dart';

class TrialProvider extends ChangeNotifier {
  List<TrialResult> _trials = [];
  String? _selectedTrialType = 'TYT';
  String? _selectedSubject;
  
  List<TrialResult> get trials => _trials;
  String? get selectedTrialType => _selectedTrialType;
  String? get selectedSubject => _selectedSubject;
  
  List<TrialResult> get filteredTrials {
    if (_selectedTrialType == null) return _trials;
    return _trials.where((trial) => trial.type == _selectedTrialType).toList();
  }
  
  List<TrialResult> get sortedTrials {
    final filtered = filteredTrials;
    filtered.sort((a, b) => b.date.compareTo(a.date));
    return filtered;
  }
  
  // Get trial data for specific subject over time
  List<MapEntry<DateTime, int>> getSubjectProgress(String subject) {
    return filteredTrials
        .where((trial) => trial.scores.containsKey(subject))
        .map((trial) => MapEntry(trial.date, trial.scores[subject]!))
        .toList()
      ..sort((a, b) => a.key.compareTo(b.key));
  }
  
  // Get total score progress over time
  List<MapEntry<DateTime, int>> getTotalProgress() {
    return filteredTrials
        .map((trial) => MapEntry(trial.date, trial.totalScore))
        .toList()
      ..sort((a, b) => a.key.compareTo(b.key));
  }
  
  // Get average scores by subject
  Map<String, double> getAverageScores() {
    if (filteredTrials.isEmpty) return {};
    
    Map<String, List<int>> subjectScores = {};
    
    for (var trial in filteredTrials) {
      trial.scores.forEach((subject, score) {
        subjectScores.putIfAbsent(subject, () => []).add(score);
      });
    }
    
    Map<String, double> averages = {};
    subjectScores.forEach((subject, scores) {
      averages[subject] = scores.reduce((a, b) => a + b) / scores.length;
    });
    
    return averages;
  }
  
  void setSelectedTrialType(String? type) {
    _selectedTrialType = type;
    notifyListeners();
  }
  
  void setSelectedSubject(String? subject) {
    _selectedSubject = subject;
    notifyListeners();
  }
  
  Future<void> addTrial(TrialResult trial) async {
    _trials.add(trial);
    await _saveTrials();
    notifyListeners();
  }
  
  Future<void> updateTrial(String id, TrialResult updatedTrial) async {
    final index = _trials.indexWhere((trial) => trial.id == id);
    if (index != -1) {
      _trials[index] = updatedTrial;
      await _saveTrials();
      notifyListeners();
    }
  }
  
  Future<void> deleteTrial(String id) async {
    _trials.removeWhere((trial) => trial.id == id);
    await _saveTrials();
    notifyListeners();
  }
  
  Future<void> loadTrials() async {
    final prefs = await SharedPreferences.getInstance();
    final trialsJson = prefs.getString('trials');
    
    if (trialsJson != null) {
      final trialsList = jsonDecode(trialsJson) as List;
      _trials = trialsList.map((json) => TrialResult.fromJson(json)).toList();
      notifyListeners();
    }
  }
  
  Future<void> _saveTrials() async {
    final prefs = await SharedPreferences.getInstance();
    final trialsJson = jsonEncode(_trials.map((trial) => trial.toJson()).toList());
    await prefs.setString('trials', trialsJson);
  }
  
  // Add some sample data for demonstration
  Future<void> addSampleData() async {
    if (_trials.isEmpty) {
      final sampleTrials = [
        TrialResult(
          id: '1',
          name: 'TYT Deneme 1',
          date: DateTime.now().subtract(const Duration(days: 21)),
          type: 'TYT',
          scores: {
            'Türkçe': 28,
            'Matematik': 22,
            'Fen Bilimleri': 10,
            'Sosyal Bilimler': 15,
          },
        ),
        TrialResult(
          id: '2',
          name: 'TYT Deneme 2',
          date: DateTime.now().subtract(const Duration(days: 14)),
          type: 'TYT',
          scores: {
            'Türkçe': 30,
            'Matematik': 25,
            'Fen Bilimleri': 12,
            'Sosyal Bilimler': 16,
          },
        ),
        TrialResult(
          id: '3',
          name: 'TYT Deneme 3',
          date: DateTime.now().subtract(const Duration(days: 7)),
          type: 'TYT',
          scores: {
            'Türkçe': 32,
            'Matematik': 28,
            'Fen Bilimleri': 14,
            'Sosyal Bilimler': 18,
          },
        ),
      ];
      
      for (var trial in sampleTrials) {
        await addTrial(trial);
      }
    }
  }
}
