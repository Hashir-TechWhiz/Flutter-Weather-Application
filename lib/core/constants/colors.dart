import 'package:flutter/material.dart';

class AppColors {
  // Main background
  static const Color backgroundColor = Color(
    0xFF0A0E17,
  ); // Deep space blue-black

  // Card/Container backgrounds
  static const Color cardBackground = Color(0xFF1A1F2E); // Dark navy blue
  static const Color iconBackground = Color(
    0xFF23293B,
  ); // Slightly lighter navy

  // Accent/Highlight colors
  static const Color accentColor = Color(0xFF6C8DFA); // Electric blue
  static const Color todayHighlight = Color(0xFF2A3A6E); // Deep blue highlight

  // Text colors
  static const Color textPrimary = Color(0xFFE2E7F6,
  ); // Off-white with blue tint
  static const Color textSecondary = Color(0xFF8A94B3); // Muted blue-gray

  // Borders/Dividers
  static const Color dividerColor = Color(0xFF2A3145); // Dark blue-gray
  static const Color borderColor = Color(
    0xFF2A3145,
  ); // Same as divider for consistency

  // Weather specific colors (for temperature indicators, etc.)
  static const Color warmTemp = Color(0xFFFF9A3D); // Orange for warm temps
  static const Color coolTemp = Color(0xFF6C8DFA); // Blue for cool temps
  static const Color coldTemp = Color(0xFF4AC6FF); // Light blue for cold
}
