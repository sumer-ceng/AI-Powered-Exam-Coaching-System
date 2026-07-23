import 'package:flutter/foundation.dart';
import '../models/parent_panel_models.dart';
import '../services/parent_panel_service.dart';

class ParentProvider extends ChangeNotifier {
  final ParentPanelService _service = ParentPanelService();

  ParentDashboard? _dashboard;
  StudyStats? _studyStats;
  List<Homework> _homeworks = [];
  List<ParentMessage> _messages = [];
  List<DailySchedule> _schedule = [];
  List<Appointment> _appointments = [];
  List<TeacherInfo> _teachers = [];
  
  bool _isLoading = false;
  String? _error;
  int _currentTabIndex = 0;

  // Getters
  ParentDashboard? get dashboard => _dashboard;
  StudyStats? get studyStats => _studyStats;
  List<Homework> get homeworks => _homeworks;
  List<ParentMessage> get messages => _messages;
  List<DailySchedule> get schedule => _schedule;
  List<Appointment> get appointments => _appointments;
  List<TeacherInfo> get teachers => _teachers;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get currentTabIndex => _currentTabIndex;

  void setCurrentTabIndex(int index) {
    _currentTabIndex = index;
    notifyListeners();
  }

  // Derived Getters for Veli Dashboard Features
  double get weeklyStudyHours {
    if (_studyStats == null) return 0.0;
    final totalMinutes = _studyStats!.weeklyStudyMinutes.fold(0, (sum, mins) => sum + mins);
    return totalMinutes / 60.0;
  }

  double get homeworkCompletionRate {
    if (_homeworks.isEmpty) return 0.0;
    final completedCount = _homeworks.where((hw) => hw.isCompleted).length;
    return (completedCount / _homeworks.length) * 100.0;
  }

  int get unreadMessagesCount => _messages.where((m) => !m.isRead).length;

  /// Loads all data required for the Parent Dashboard in parallel.
  Future<void> loadAllData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _service.getDashboard().catchError((e) {
          print('ParentProvider: getDashboard failed: $e');
          throw e; // Dashboard is critical
        }),
        _service.getStudentStudyStats().catchError((e) {
          print('ParentProvider: getStudentStudyStats failed: $e');
          return StudyStats(
            currentStreak: 0,
            totalXp: 0,
            dailyGoalMinutes: 60,
            todayStudyMinutes: 0,
            weeklyStudyMinutes: const [0, 0, 0, 0, 0, 0, 0],
          );
        }),
        _service.getStudentHomeworks().catchError((e) {
          print('ParentProvider: getStudentHomeworks failed: $e');
          return <Homework>[];
        }),
        _service.getMessages().catchError((e) {
          print('ParentProvider: getMessages failed: $e');
          return <ParentMessage>[];
        }),
        _service.getStudentSchedule().catchError((e) {
          print('ParentProvider: getStudentSchedule failed: $e');
          return <DailySchedule>[];
        }),
        _service.getAppointments(forParent: true).catchError((e) {
          print('ParentProvider: getAppointments failed: $e');
          return <Appointment>[];
        }),
        _service.getTeachers(forParent: true).catchError((e) {
          print('ParentProvider: getTeachers failed: $e');
          return <TeacherInfo>[];
        }),
      ]);

      _dashboard = results[0] as ParentDashboard;
      _studyStats = results[1] as StudyStats;
      _homeworks = results[2] as List<Homework>;
      _messages = results[3] as List<ParentMessage>;
      _schedule = results[4] as List<DailySchedule>;
      _appointments = results[5] as List<Appointment>;
      _teachers = results[6] as List<TeacherInfo>;

      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshDashboard() async {
    try {
      _dashboard = await _service.getDashboard();
      _studyStats = await _service.getStudentStudyStats();
      notifyListeners();
    } catch (e) {
      debugPrint("Error refreshing dashboard data: $e");
    }
  }

  Future<void> loadHomeworks() async {
    try {
      _homeworks = await _service.getStudentHomeworks();
      notifyListeners();
    } catch (e) {
      debugPrint("Error loading homeworks: $e");
    }
  }

  Future<void> loadMessages() async {
    try {
      _messages = await _service.getMessages();
      notifyListeners();
    } catch (e) {
      debugPrint("Error loading messages: $e");
    }
  }

  Future<void> loadSchedule() async {
    try {
      _schedule = await _service.getStudentSchedule();
      notifyListeners();
    } catch (e) {
      debugPrint("Error loading schedule: $e");
    }
  }

  Future<void> loadAppointments() async {
    try {
      _appointments = await _service.getAppointments(forParent: true);
      notifyListeners();
    } catch (e) {
      debugPrint("Error loading appointments: $e");
    }
  }

  Future<void> loadTeachers() async {
    try {
      _teachers = await _service.getTeachers(forParent: true);
      notifyListeners();
    } catch (e) {
      debugPrint("Error loading teachers: $e");
    }
  }

  Future<void> requestNewAppointment({
    required int teacherId,
    String? notes,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _service.requestAppointment(
        forParent: true,
        teacherId: teacherId,
        notes: notes,
      );
      // Reload appointments after request
      _appointments = await _service.getAppointments(forParent: true);
      _error = null;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<TrialExamProgress?> getTrialExamDetail(int id) async {
    try {
      return await _service.getTrialExamDetail(id);
    } catch (e) {
      debugPrint("Error fetching trial exam detail: $e");
      return null;
    }
  }
}
