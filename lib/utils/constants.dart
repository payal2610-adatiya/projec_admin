import 'package:flutter/material.dart';

class AdminColors {
  static const Color primary = Color(0xFF004D40); // Dark Teal
  static const Color primaryLight = Color(0xFF009688); // Teal
  static const Color secondary = Color(0xFF7C4DFF); // Deep Purple
  static const Color accent = Color(0xFF00BFA5); // Aqua
  static const Color danger = Color(0xFFF44336); // Red
  static const Color warning = Color(0xFFFF9800); // Orange
  static const Color success = Color(0xFF4CAF50); // Green
  static const Color info = Color(0xFF2196F3); // Blue
  static const Color dark = Color(0xFF263238); // Blue Grey
  static const Color light = Color(0xFFF5F7FA); // Light Grey
  static const Color grey = Color(0xFF607D8B); // Grey

  // Role colors
  static const Color designer = Color(0xFF009688);
  static const Color frontend = Color(0xFF2196F3);
  static const Color backend = Color(0xFF9C27B0);
  static const Color tester = Color(0xFFFF9800);
  static const Color admin = Color(0xFFF44336);

  // Status colors
  static const Color pending = Color(0xFFFFB74D);
  static const Color inProgress = Color(0xFF4FC3F7);
  static const Color onHold = Color(0xFFF06292);
  static const Color completed = Color(0xFF81C784);
}

class AdminStyles {
  static const TextStyle heading1 = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w800,
    color: AdminColors.dark,
    letterSpacing: -0.5,
  );

  static const TextStyle heading2 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AdminColors.dark,
  );

  static const TextStyle heading3 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AdminColors.dark,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AdminColors.dark,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AdminColors.grey,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AdminColors.grey,
  );

  static const TextStyle button = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  static const TextStyle cardTitle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AdminColors.primary,
  );

  static const TextStyle label = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AdminColors.grey,
  );
}

class AdminConstants {
  static const String appName = 'Admin Panel';
  static const String companyName = 'ProjectFlow';
  static const String version = '1.0.0';

  // SharedPreferences keys
  static const String prefAdminEmail = 'admin_email';
  static const String prefAdminPassword = 'admin_password';
  static const String prefRememberMe = 'remember_me';
  static const String prefFirstLaunch = 'first_launch';
  static const String prefDarkMode = 'dark_mode';
  static const String prefLastDashboard = 'last_dashboard';
  static const String prefFilterStatus = 'filter_status';
  static const String prefFilterStage = 'filter_stage';
  static const String prefSearchHistory = 'search_history';
}