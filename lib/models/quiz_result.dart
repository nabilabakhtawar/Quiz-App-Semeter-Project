class QuizResult {
  final String id;
  final String subject;
  final int totalQuestions;
  final int correctAnswers;
  final int timeTaken; // in seconds
  final DateTime completedAt;
  final List<AnswerRecord> answerRecords;

  QuizResult({
    required this.id,
    required this.subject,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.timeTaken,
    required this.completedAt,
    required this.answerRecords,
  });

  double get scorePercentage => (correctAnswers / totalQuestions) * 100;

  int get incorrectAnswers => totalQuestions - correctAnswers;

  String get grade {
    if (scorePercentage >= 90) return 'A+';
    if (scorePercentage >= 80) return 'A';
    if (scorePercentage >= 70) return 'B';
    if (scorePercentage >= 60) return 'C';
    if (scorePercentage >= 50) return 'D';
    return 'F';
  }

  String get performanceMessage {
    if (scorePercentage >= 90) return 'Outstanding! You\'re a genius! 🏆';
    if (scorePercentage >= 80) return 'Excellent work! Keep it up! 🌟';
    if (scorePercentage >= 70) return 'Good job! Room for improvement! 👍';
    if (scorePercentage >= 60) return 'Not bad! Practice more! 📚';
    if (scorePercentage >= 50) return 'Keep trying! You can do better! 💪';
    return 'Don\'t give up! Try again! 🎯';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'subject': subject,
      'totalQuestions': totalQuestions,
      'correctAnswers': correctAnswers,
      'timeTaken': timeTaken,
      'completedAt': completedAt.toIso8601String(),
      'scorePercentage': scorePercentage,
    };
  }

  factory QuizResult.fromJson(Map<String, dynamic> json) {
    return QuizResult(
      id: json['id'] ?? '',
      subject: json['subject'] ?? 'General',
      totalQuestions: json['totalQuestions'] ?? 0,
      correctAnswers: json['correctAnswers'] ?? 0,
      timeTaken: json['timeTaken'] ?? 0,
      completedAt: DateTime.parse(json['completedAt'] ?? DateTime.now().toIso8601String()),
      answerRecords: [],
    );
  }
}

class AnswerRecord {
  final int questionIndex;
  final String question;
  final int selectedAnswerIndex;
  final int correctAnswerIndex;
  final List<String> options;
  final bool isCorrect;
  final String explanation;

  AnswerRecord({
    required this.questionIndex,
    required this.question,
    required this.selectedAnswerIndex,
    required this.correctAnswerIndex,
    required this.options,
    required this.explanation,
  }) : isCorrect = selectedAnswerIndex == correctAnswerIndex;

  String get selectedAnswer =>
      selectedAnswerIndex >= 0 && selectedAnswerIndex < options.length
          ? options[selectedAnswerIndex]
          : 'Not answered';

  String get correctAnswer => options[correctAnswerIndex];
}
