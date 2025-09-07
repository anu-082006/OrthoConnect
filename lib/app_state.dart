import 'package:flutter/material.dart';

class AppState extends ChangeNotifier {
  double currentROM = 0.0;
  double targetROM = 0.0;
  bool isConnected = false;
  String currentSession = '';
  double latestAngle = 0.0;
  double progressScore = 0.0;
  String userId = '';

  void setCurrentROM(double value) {
    currentROM = value;
    notifyListeners();
  }

  void setTargetROM(double value) {
    targetROM = value;
    notifyListeners();
  }

  void setIsConnected(bool value) {
    isConnected = value;
    notifyListeners();
  }

  void setCurrentSession(String value) {
    currentSession = value;
    notifyListeners();
  }

  void setLatestAngle(double value) {
    latestAngle = value;
    notifyListeners();
  }

  void setProgressScore(double value) {
    progressScore = value;
    notifyListeners();
  }

  void setUserId(String value) {
    userId = value;
    notifyListeners();
  }
}