import 'package:flutter/material.dart';

Color primaryAppColor = const Color(0xff0F766E);
Color primaryPurpleLite = const Color(0xFF2DD4BF);
Color primaryPurpleMedium = const Color(0xFF14B8A6);
Color primaryPurpleDark = const Color(0xFF134E4A);
Color primaryButtonColor = const Color(0xFF0F766E);
Color primaryRedButtonColor = const Color(0xFFEF4444);
Color colorGreenHighlight = const Color(0xFF21DE66);


class AppColors {
  static const List<Color> colors = [
    Color(0xFF0F766E),
    Color(0xFF14B8A6),
    Color(0xFF2DD4BF),
    Color(0xFF06B6D4),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFFEF4444),
  ];

  static Color getColor(int index) {
    return colors[index % colors.length];
  }
}
