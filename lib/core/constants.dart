import 'package:material_ui/material_ui.dart';

/// App-wide constants such as colors, spacing, and Firestore collection names.
class AppConstants {
  AppConstants._();

  // Brand & Surface Colors
  static const Color primaryPurple = Color(0xFF6C63FF);
  static const Color primaryPurpleDark = Color(0xFF554CE6);
  static const Color primaryPurpleLight = Color(0xFFEDEBFF);
  static const Color backgroundColor = Color(0xFFF5F6FA);
  static const Color cardColor = Colors.white;
  static const Color inputFillColor = Color(0xFFF0F1F5);
  static const Color textPrimary = Color(0xFF1E1E2C);
  static const Color textSecondary = Color(0xFF6E7191);

  // Priority Colors
  static const Color lowPriorityBg = Color(0xFFE8F5E9);
  static const Color lowPriorityText = Color(0xFF2E7D32);

  static const Color mediumPriorityBg = Color(0xFFFFF3E0);
  static const Color mediumPriorityText = Color(0xFFEF6C00);

  static const Color highPriorityBg = Color(0xFFFFEBEE);
  static const Color highPriorityText = Color(0xFFD32F2F);

  // Dimensions
  static const double cardRadius = 16.0;
  static const double inputRadius = 14.0;
  static const double pagePadding = 20.0;

  // Firestore Collections
  static const String usersCollection = 'users';
  static const String tasksCollection = 'tasks';
}
