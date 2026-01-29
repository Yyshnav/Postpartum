import 'package:flutter/material.dart';

class MotherTheme {
  // Color Palette
  static const Color primary = Color(0xFFAD1457); // Dark Pink / Maroon Pink
  static const Color primaryLight = Color(0xFFFCE4EC); // Soft Pink Base
  static const Color accent = Color(0xFFF06292); // Lighter Pink
  static const Color background = Color(0xFFFFFFFF); // Clean White
  static const Color surface = Color(0xFFF9FAFB); // Very Light Grey for contrast
  static const Color textPrimary = Color(0xFF1F2937); // Dark Grey
  static const Color textSecondary = Color(0xFF6B7280); // Medium Grey
  static const Color medicalBlue = Color(0xFFE3F2FD); // Pastel Blue for medical accents
  static const Color medicalGreen = Color(0xFFE8F5E9); // Pastel Green for health accents
  
  // Shadows
  static List<BoxShadow> softShadow = [
    BoxShadow(
      color: Colors.black.withOpacity(0.05),
      blurRadius: 10,
      offset: const Offset(0, 4),
    ),
  ];

  // Card Decorations
  static BoxDecoration cardDecoration = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    boxShadow: softShadow,
  );

  // Typography (Simplified placeholders for use in widgets)
  static const TextStyle titleStyle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: textPrimary,
    letterSpacing: -0.5,
  );

  static const TextStyle subtitleStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: textPrimary,
  );

  static const TextStyle bodyStyle = TextStyle(
    fontSize: 14,
    color: textSecondary,
  );

  static const TextStyle labelStyle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: textSecondary,
    letterSpacing: 0.5,
  );
}
