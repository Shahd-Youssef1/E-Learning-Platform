import 'package:flutter/material.dart';

/// Unique accent color tokens per category, course, navigation tab, and profile/settings item.
class Accents {
  // Categories
  static const Color programming = Color(0xFF38BDF8);
  static const Color marketing = Color(0xFFFB7185);
  static const Color design = Color(0xFFFBBF24);
  static const Color data = Color(0xFF34D399);

  // Courses
  static const Color flutter = Color(0xFF60A5FA);
  static const Color python = Color(0xFF4ADE80);
  static const Color uiux = Color(0xFFF59E0B);
  static const Color graphic = Color(0xFFFB923C);

  // Bottom nav
  static const Color home = Color(0xFFA855F7);
  static const Color courses = Color(0xFF38BDF8);
  static const Color progress = Color(0xFFFBBF24);
  static const Color quizzes = Color(0xFF34D399);
  static const Color account = Color(0xFFF472B6);

  // Profile menu
  static const Color myCourses = Color(0xFFFBBF24);
  static const Color favorites = Color(0xFFFB7185);
  static const Color certs = Color(0xFFC084FC);
  static const Color myQuizzes = Color(0xFF34D399);
  static const Color settings = Color(0xFF94A3B8);
  static const Color logout = Color(0xFFF87171);

  static Color forCategory(String category) {
    final c = category.toLowerCase();
    if (c.contains('program') || c.contains('برمج') || c.contains('code')) {
      return programming;
    }
    if (c.contains('market') || c.contains('تسويق')) {
      return marketing;
    }
    if (c.contains('design') || c.contains('تصميم')) {
      return design;
    }
    if (c.contains('data') || c.contains('بيانات')) {
      return data;
    }
    return programming;
  }

  static Color forCourse({required String title, required String category}) {
    final combined = '${title.toLowerCase()} ${category.toLowerCase()}';
    if (combined.contains('flutter') ||
        combined.contains('dart') ||
        combined.contains('mobile')) {
      return flutter;
    }
    if (combined.contains('python') ||
        combined.contains('data') ||
        combined.contains('بيانات') ||
        combined.contains('ai') ||
        combined.contains('ml')) {
      return python;
    }
    if (combined.contains('ui') || combined.contains('ux')) {
      return uiux;
    }
    if (combined.contains('graphic') ||
        combined.contains('جرافيك') ||
        combined.contains('photoshop') ||
        combined.contains('figma')) {
      return graphic;
    }

    final cat = category.toLowerCase();
    if (cat.contains('program') || cat.contains('برمج')) return flutter;
    if (cat.contains('data') || cat.contains('بيانات')) return python;
    if (cat.contains('design') || cat.contains('تصميم')) return uiux;
    if (cat.contains('market') || cat.contains('تسويق')) return graphic;
    return flutter;
  }
}
