import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/quiz_result.dart';
import '../models/user.dart';

class StorageService {
  static const String _userKey = 'current_user';
  static const String _resultsKey = 'quiz_results';
  static const String _isDarkModeKey = 'is_dark_mode';

  // Save current user
  Future<void> saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, json.encode(user.toJson()));
  }

  // Get current user
  Future<User?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);
    if (userJson != null) {
      return User.fromJson(json.decode(userJson));
    }
    return null;
  }

  // Clear user (logout)
  Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }

  // Save quiz result
  Future<void> saveQuizResult(QuizResult result) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> results = prefs.getStringList(_resultsKey) ?? [];
    results.add(json.encode(result.toJson()));
    await prefs.setStringList(_resultsKey, results);
  }

  // Get all quiz results
  Future<List<QuizResult>> getQuizResults() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> results = prefs.getStringList(_resultsKey) ?? [];
    return results
        .map((resultJson) => QuizResult.fromJson(json.decode(resultJson)))
        .toList();
  }

  // Clear all results
  Future<void> clearResults() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_resultsKey);
  }

  // Save dark mode preference
  Future<void> setDarkMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isDarkModeKey, isDark);
  }

  // Get dark mode preference
  Future<bool> getDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isDarkModeKey) ?? false;
  }

  // Get user's best score for a subject
  Future<int> getBestScore(String subject) async {
    final results = await getQuizResults();
    final subjectResults = results.where((r) => r.subject == subject).toList();
    if (subjectResults.isEmpty) return 0;
    return subjectResults.map((r) => r.score).reduce((a, b) => a > b ? a : b);
  }
}
