import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF12344A);
  static const Color headerDeepNavy = Color(0xFF0B2A40);
  static const Color secondary = Color(0xFF08744F);
  static const Color background = Color(0xFFF3F6FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color text = Color(0xFF142B3D);
  static const Color muted = Color(0xFF566979);
  static const Color border = Color(0xFFDCE4EA);
  static const Color danger = Color(0xFFB42318);
  static const Color route = Color(0xFF1677D2);
  static const Color softGreen = Color(0xFFE7F4ED);
  static const Color onDarkText = Color(0xFFF5FAFF);
  static const Color onDarkSecondary = Color(0xFFC8D8E3);

  // Section Color Mappings
  static Color getSectionBgColor(String name) {
    switch (name.toLowerCase()) {
      case 'lecture rooms': return const Color(0xFFE0F2EA);
      case 'examination halls': return const Color(0xFFEAE5F9);
      case 'teachers\' offices': return const Color(0xFFFFF1D8);
      case 'labs': return const Color(0xFFE0F0FA);
      case 'facilities': return const Color(0xFFEAE7FA);
      default: return const Color(0xFFE7EDF2);
    }
  }

  static Color getSectionFgColor(String name) {
    switch (name.toLowerCase()) {
      case 'lecture rooms': return const Color(0xFF176B52);
      case 'examination halls': return const Color(0xFF6249A1);
      case 'teachers\' offices': return const Color(0xFF855D17);
      case 'labs': return const Color(0xFF236587);
      case 'facilities': return const Color(0xFF6556A2);
      default: return const Color(0xFF35566E);
    }
  }

  static IconData getSectionIcon(String name) {
    switch (name.toLowerCase()) {
      case 'lecture rooms': return Icons.school_outlined;
      case 'examination halls': return Icons.assignment_outlined;
      case 'teachers\' offices': return Icons.groups_outlined;
      case 'labs': return Icons.science_outlined;
      case 'facilities': return Icons.apartment_outlined;
      default: return Icons.folder_outlined;
    }
  }
}
