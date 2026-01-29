import 'package:flutter/material.dart';

class AppColors {

  // ---------------------------
  // CORE APP COLORS
  // ---------------------------
  static const Color primary = Color(0xFF3B82F6); // Blue 500 (Matches Admin Dashboard)
  static const Color secondary = Color(0xFF60A5FA); // Blue 400
  static const Color background = Color(0xFFFFFFFF); // White background
  static const Color surface = Color(0xFFEFF6FF); // Blue 50 surface

  static const Color textPrimary = Color(0xFF333333);
  static const Color textSecondary = Color(0xFF757575);

  static const Color error = Color(0xFFD32F2F);
  static const Color buttonBlack = Colors.black87;

  // ---------------------------
  // COMPATIBILITY COLORS
  // ---------------------------
  static const Color textGrey = textSecondary;
  static const Color textBlack = textPrimary;
  static const Color warningRed = error;
  static const Color successGreen = Colors.green;
  static const Color infoOrange = Colors.orange;
  static const Color primaryPurple = Color(0xFF673AB7); // Kept original Purple here

  // ---------------------------
  // NEW UI COLORS (FOR PREMIUM DESIGN)
  // ---------------------------

  /// Very light visual background for cards and surfaces
  static const Color cardBackground = Color(0xFFF8FAFC); // Slate 50

  /// Light shadow for card elevation
  static const Color shadowLight = Color(0x11000000);

  /// Accent colors for UI highlights
  static const Color accentBlue = Color(0xFF2979FF);
  static const Color softTeal = Color(0xFF26A69A);
  static const Color softOrange = Color(0xFFFFB74D);
  static const Color softGreen = Color(0xFFC8E6C9);

  /// Section background
  static const Color lightBackground = Color(0xFFF1F5F9); // Slate 100

  /// Input field border
  static const Color borderLight = Color(0xFFE5E5EA);

  /// Gradient colors
  static const Color gradientStart = Color(0xFF1E3A8A); // Dark Blue
  static const Color gradientEnd = Color(0xFF3B82F6); // Blue
}
