import 'package:flutter/material.dart';

class AppStateProvider extends ChangeNotifier {
  int _currentIntroPage = 0;
  bool _introCompleted = false;

  int get currentIntroPage => _currentIntroPage;
  bool get introCompleted => _introCompleted;

  void setCurrentIntroPage(int page) {
    _currentIntroPage = page;
    notifyListeners();
  }

  void completeIntro() {
    _introCompleted = true;
    notifyListeners();
  }
}


