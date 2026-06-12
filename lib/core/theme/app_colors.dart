import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFFFF8A00); // Vibrant orange from image
  static const secondary = Color(0xFF1A1A1A); // Dark gray/black for contrast
  static const tertiary = Color(0xFFFFD600); // Yellow for highlights
  static const background = Color(0xFFF8F8F8); // Clean light background
  static const surface = Color(0xFFFFFFFF);
  static const success = Color(0xFF4CAF50);
  static const warning = Color(0xFFFFC107);
  static const error = Color(0xFFFF5252);
  static const info = Color(0xFF2196F3);

  static const textPrimary = Color(0xFF2D2D2D);
  static const textSecondary = Color(0xFF757575);
  static const textTertiary = Color(0xFFBDBDBD);
  static const textInverse = Color(0xFFFFFFFF);
}

class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const x2l = 48.0;
  static const x3l = 64.0;
}

class AppRadius {
  static const sm = BorderRadius.all(Radius.circular(12));
  static const md = BorderRadius.all(Radius.circular(20));
  static const lg = BorderRadius.all(Radius.circular(28));
  static const xl = BorderRadius.all(Radius.circular(36));
  static const pill = BorderRadius.all(Radius.circular(9999));
}
