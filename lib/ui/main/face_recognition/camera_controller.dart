import 'package:flutter/material.dart';

class DashboardCameraController extends ChangeNotifier {
  bool isManual = false;

  void changeAttendanceMode(bool value) {
    isManual = value;
    notifyListeners();
  }

  void resetCameraMode() {
    isManual = false;
    notifyListeners();
  }
}