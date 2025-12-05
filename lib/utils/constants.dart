import 'package:flutter/material.dart';

class AppConstants {
  // App Info
  static const String appName = 'Quiz Master';
  static const String appVersion = '1.0.0';

  // Quiz Settings
  static const int questionsPerQuiz = 10;
  static const int secondsPerQuestion = 30;
  static const int minPassingScore = 70; // percentage

  // Colors
  static const Color correctAnswerColor = Color(0xFF4CAF50);
  static const Color wrongAnswerColor = Color(0xFFF44336);
  static const Color primaryColor = Color(0xFF2196F3);
  static const Color accentColor = Color(0xFFFF9800);

  // Animations
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration timerUpdateDuration = Duration(seconds: 1);

  // Subjects
  static const List<String> subjects = [
    'All',
    'Math',
    'Science',
    'History',
    'Geography',
    'Literature',
  ];

  // Subject Icons
  static const Map<String, IconData> subjectIcons = {
    'All': Icons.apps,
    'Math': Icons.calculate,
    'Science': Icons.science,
    'History': Icons.history_edu,
    'Geography': Icons.public,
    'Literature': Icons.book,
  };

  // Subject Colors
  static const Map<String, Color> subjectColors = {
    'All': Color(0xFF9C27B0),
    'Math': Color(0xFF2196F3),
    'Science': Color(0xFF4CAF50),
    'History': Color(0xFFFF9800),
    'Geography': Color(0xFF00BCD4),
    'Literature': Color(0xFFE91E63),
  };

  // Padding & Spacing
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingExtraLarge = 32.0;

  // Border Radius
  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusMedium = 12.0;
  static const double borderRadiusLarge = 16.0;

  // Messages
  static const String loadingMessage = 'Loading questions...';
  static const String errorMessage = 'Something went wrong. Please try again.';
  static const String noQuestionsMessage = 'No questions available for this subject.';
  static const String congratsMessage = 'Congratulations!';
  static const String tryAgainMessage = 'Keep trying!';
}
