// lib/services/admin_pref_service.dart

import 'package:shared_preferences/shared_preferences.dart';

import '../utils/constants.dart';

class AdminPrefService {
  static SharedPreferences? _prefs;

  static Future<SharedPreferences> get _instance async =>
      _prefs ??= await SharedPreferences.getInstance();

  // Initialize preferences
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Admin login preferences
  static Future<void> saveAdminCredentials(String email, String password, bool rememberMe) async {
    final prefs = await _instance;
    await prefs.setString(AdminConstants.prefAdminEmail, email);
    if (rememberMe) {
      await prefs.setString(AdminConstants.prefAdminPassword, password);
    } else {
      await prefs.remove(AdminConstants.prefAdminPassword);
    }
    await prefs.setBool(AdminConstants.prefRememberMe, rememberMe);
  }

  static Future<Map<String, String>> getAdminCredentials() async {
    final prefs = await _instance;
    final email = prefs.getString(AdminConstants.prefAdminEmail) ?? '';
    final password = prefs.getString(AdminConstants.prefAdminPassword) ?? '';
    final rememberMe = prefs.getBool(AdminConstants.prefRememberMe) ?? false;

    return {
      'email': email,
      'password': password,
      'rememberMe': rememberMe.toString(),
    };
  }

  // Dashboard filters
  static Future<void> saveDashboardFilters(String status, String stage) async {
    final prefs = await _instance;
    await prefs.setString(AdminConstants.prefFilterStatus, status);
    await prefs.setString(AdminConstants.prefFilterStage, stage);
  }

  static Future<Map<String, String>> getDashboardFilters() async {
    final prefs = await _instance;
    final status = prefs.getString(AdminConstants.prefFilterStatus) ?? 'All';
    final stage = prefs.getString(AdminConstants.prefFilterStage) ?? 'All';

    return {
      'status': status,
      'stage': stage,
    };
  }

  // Search history
  static Future<void> addSearchHistory(String query) async {
    final prefs = await _instance;
    final List<String> history = prefs.getStringList(AdminConstants.prefSearchHistory) ?? [];

    // Add new query at the beginning
    history.insert(0, query);

    // Keep only last 10 searches
    if (history.length > 10) {
      history.removeLast();
    }

    await prefs.setStringList(AdminConstants.prefSearchHistory, history);
  }

  static Future<List<String>> getSearchHistory() async {
    final prefs = await _instance;
    return prefs.getStringList(AdminConstants.prefSearchHistory) ?? [];
  }

  static Future<void> clearSearchHistory() async {
    final prefs = await _instance;
    await prefs.remove(AdminConstants.prefSearchHistory);
  }

  // Theme mode
  static Future<void> saveThemeMode(bool isDarkMode) async {
    final prefs = await _instance;
    await prefs.setBool(AdminConstants.prefDarkMode, isDarkMode);
  }

  static Future<bool> getThemeMode() async {
    final prefs = await _instance;
    return prefs.getBool(AdminConstants.prefDarkMode) ?? false;
  }

  // First launch check
  static Future<bool> isFirstLaunch() async {
    final prefs = await _instance;
    final firstLaunch = prefs.getBool(AdminConstants.prefFirstLaunch) ?? true;
    if (firstLaunch) {
      await prefs.setBool(AdminConstants.prefFirstLaunch, false);
    }
    return firstLaunch;
  }

  // Last viewed dashboard
  static Future<void> saveLastDashboard(String dashboardType) async {
    final prefs = await _instance;
    await prefs.setString(AdminConstants.prefLastDashboard, dashboardType);
  }

  static Future<String> getLastDashboard() async {
    final prefs = await _instance;
    return prefs.getString(AdminConstants.prefLastDashboard) ?? 'overview';
  }

  // Clear all admin preferences (logout)
  static Future<void> clearAdminData() async {
    final prefs = await _instance;
    await prefs.remove(AdminConstants.prefAdminEmail);
    await prefs.remove(AdminConstants.prefAdminPassword);
    await prefs.remove(AdminConstants.prefRememberMe);
    await prefs.remove(AdminConstants.prefLastDashboard);
  }

  // Clear all preferences
  static Future<void> clearAll() async {
    final prefs = await _instance;
    await prefs.clear();
  }
}