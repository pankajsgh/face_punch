import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF0F766E);
  static const Color primaryLight = Color(0xFF2DD4BF);
  static const Color primaryMedium = Color(0xFF14B8A6);
  static const Color primaryDark = Color(0xFF134E4A);
  static const Color present = Color(0xFF059669);
  static const Color presentBg = Color(0xFFE8F7EF);
  static const Color absent = Color(0xFFE11D48);
  static const Color absentBg = Color(0xFFFFF0F1);
  static const Color late = Color(0xFFD97706);
  static const Color lateBg = Color(0xFFFFF7ED);
  static const Color muted = Color(0xFF64748B);
  static const Color border = Color(0xFFE8EEEE);
  static const Color background = Color(0xFFF5F8F8);
  static const Color dark = Color(0xFF1E293B);
  static const Color lightGreen = Color(0xFFE8F5F3);
  static const Color redButton = Color(0xFFEF4444);
  static const Color greenHighlight = Color(0xFF21DE66);
}

// Backward compatibility global getters and constants
Color get primaryAppColor => AppColors.primary;
Color get primaryPurpleLite => AppColors.primaryLight;
Color get primaryPurpleMedium => AppColors.primaryMedium;
Color get primaryPurpleDark => AppColors.primaryDark;
Color get primaryButtonColor => AppColors.primary;
Color get primaryRedButtonColor => AppColors.redButton;
Color get colorGreenHighlight => AppColors.greenHighlight;
const Color presentColor = AppColors.present;
const Color absentColor = AppColors.absent;
const Color lateColor = AppColors.late;
const Color mutedColor = AppColors.muted;
const Color borderColor = AppColors.border;
const Color backgroundColor = AppColors.background;
const Color darkColor = AppColors.dark;
const Color lightGreenColor = AppColors.lightGreen;
const Color primaryColor = AppColors.primary;
