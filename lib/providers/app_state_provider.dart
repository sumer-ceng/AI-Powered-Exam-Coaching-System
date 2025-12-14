import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppStateProvider extends ChangeNotifier {
  int _currentIntroPage = 0;
  bool _introCompleted = false;
  bool _isInitialized = false;
  bool _isLoggedIn = false;

  int get currentIntroPage => _currentIntroPage;
  bool get introCompleted => _introCompleted;
  bool get isInitialized => _isInitialized;
  bool get isLoggedIn => _isLoggedIn;

  AppStateProvider() {
    _loadIntroState();
  }

  Future<void> _loadIntroState() async {
    final prefs = await SharedPreferences.getInstance();
    _introCompleted = prefs.getBool('introCompleted') ?? false;
    _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    _isInitialized = true;
    notifyListeners();
  }

  void setCurrentIntroPage(int page) {
    _currentIntroPage = page;
    notifyListeners();
  }

  Future<void> completeIntro() async {
    _introCompleted = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('introCompleted', true);
    notifyListeners();
  }

  Future<void> login() async {
    _isLoggedIn = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    notifyListeners();
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);
    notifyListeners();
  }
}