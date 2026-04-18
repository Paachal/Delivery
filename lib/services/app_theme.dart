// lib/services/app_theme.dart
// Central theme definition for Polar Scoop Driver Assistant

import 'package:flutter/material.dart';

class AppTheme {
  // Brand colors
  static const Color primaryBlue = Color(0xFF0A3D6B); // Deep polar blue
  static const Color accentCyan = Color(0xFF00B4D8); // Ice accent
  static const Color backgroundGrey = Color(0xFFF4F6FB);

  // Status colors
  static const Color pendingColor = Color(0xFFF7941D); // Orange
  static const Color deliveredColor = Color(0xFF27AE60); // Green
  static const Color failedColor = Color(0xFFE74C3C); // Red

  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryBlue,
          primary: primaryBlue,
          secondary: accentCyan,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: backgroundGrey,
        appBarTheme: const AppBarTheme(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 18,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: primaryBlue, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: failedColor, width: 1.5),
          ),
          labelStyle: const TextStyle(fontSize: 15),
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shadowColor: Colors.black12,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        ),
      );

  /// Returns status color based on DeliveryStatus value
  static Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return deliveredColor;
      case 'failed':
        return failedColor;
      default:
        return pendingColor;
    }
  }

  /// Returns icon data for a delivery status
  static IconData statusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return Icons.check_circle_rounded;
      case 'failed':
        return Icons.cancel_rounded;
      default:
        return Icons.schedule_rounded;
    }
  }
}
