import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/question.dart';
import '../models/quiz_result.dart';
import '../models/user.dart';
import '../services/api_service.dart';

enum QuizState { initial, loading, ready, inProgress, finished }

class QuizProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  // Quiz State
  QuizState _state = QuizState.initial;
  String _selectedSubject = 'Science';
  List<Question> _questions = [];
  int _currentQuestionIndex = 0;
  List<int> _selectedAnswers = [];

  // Timer
  int _timePerQuestion = 30; // seconds
  int _remainingTime = 30;
  Timer? _timer;

  // Results
  QuizResult? _lastResult;
  List<QuizResult> _quizHistory = [];

  // Leaderboard
  List<User> _leaderboard = [];

  // User
  int _totalScore = 0;
  int _quizzesTaken = 0;

  // Available Subjects (matching The Trivia API categories)
  final List<Map<String, dynamic>> subjects = [
    {'name': 'Science', 'icon': Icons.science, 'color': Color(0xFF6C63FF)},
    {'name': 'Geography', 'icon': Icons.public, 'color': Color(0xFF00D9A5)},
    {'name': 'History', 'icon': Icons.history_edu, 'color': Color(0xFFFF6B6B)},
    {'name': 'Music', 'icon': Icons.music_note, 'color': Color(0xFFFFBE0B)},
    {'name': 'Food & Drink', 'icon': Icons.restaurant, 'color': Color(0xFF00B4D8)},
    {'name': 'Film & TV', 'icon': Icons.movie, 'color': Color(0xFFE040FB)},
    {'name': 'Sport & Leisure', 'icon': Icons.sports_soccer, 'color': Color(0xFFFF9F1C)},
    {'name': 'Arts & Literature', 'icon': Icons.palette, 'color': Color(0xFF2EC4B6)},
    {'name': 'Society & Culture', 'icon': Icons.groups, 'color': Color(0xFFE71D36)},
    {'name': 'General', 'icon': Icons.lightbulb, 'color': Color(0xFF7209B7)},
  ];

  // Getters
  QuizState get state => _state;
  String get selectedSubject => _selectedSubject;
  List<Question> get questions => _questions;
  int get currentQuestionIndex => _currentQuestionIndex;
  Question? get currentQuestion =>
      _currentQuestionIndex < _questions.length ? _questions[_currentQuestionIndex] : null;
  int get remainingTime => _remainingTime;
  double get progress => _questions.isEmpty ? 0 : (_currentQuestionIndex + 1) / _questions.length;
  QuizResult? get lastResult => _lastResult;
  List<QuizResult> get quizHistory => _quizHistory;
  List<User> get leaderboard => _leaderboard;
  int get totalScore => _totalScore;
  int get quizzesTaken => _quizzesTaken;
  int? get selectedAnswer =>
      _currentQuestionIndex < _selectedAnswers.length
          ? _selectedAnswers[_currentQuestionIndex]
          : null;
  bool get isLastQuestion => _currentQuestionIndex >= _questions.length - 1;

  QuizProvider() {
    _loadUserStats();
    loadLeaderboard();
  }

  // Load user stats from local storage
  Future<void> _loadUserStats() async {
    final prefs = await SharedPreferences.getInstance();
    _totalScore = prefs.getInt('total_score') ?? 0;
    _quizzesTaken = prefs.getInt('quizzes_taken') ?? 0;
    notifyListeners();
  }

  // Save user stats
  Future<void> _saveUserStats() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('total_score', _totalScore);
    await prefs.setInt('quizzes_taken', _quizzesTaken);
  }

  // Set selected subject
  void selectSubject(String subject) {
    _selectedSubject = subject;
    notifyListeners();
  }

  // Load questions and start quiz
  Future<void> startQuiz() async {
    _state = QuizState.loading;
    notifyListeners();

    try {
      // Fetch 10 questions from the Trivia API
      _questions = await _apiService.getQuestions(_selectedSubject, limit: 10);

      // Randomize question order
      _questions.shuffle(Random());

      _currentQuestionIndex = 0;
      _selectedAnswers = List.filled(_questions.length, -1);
      _remainingTime = _timePerQuestion;

      _state = QuizState.ready;
      notifyListeners();
    } catch (e) {
      print('Error starting quiz: $e');
      _state = QuizState.initial;
      notifyListeners();
    }
  }

  // Begin quiz (after countdown)
  void beginQuiz() {
    _state = QuizState.inProgress;
    _startTimer();
    notifyListeners();
  }

  // Start timer for current question
  void _startTimer() {
    _timer?.cancel();
    _remainingTime = _timePerQuestion;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingTime > 0) {
        _remainingTime--;
        notifyListeners();
      } else {
        // Time's up - move to next question or finish
        _handleTimeUp();
      }
    });
  }

  void _handleTimeUp() {
    if (_currentQuestionIndex < _questions.length - 1) {
      nextQuestion();
    } else {
      finishQuiz();
    }
  }

  // Select an answer
  void selectAnswer(int answerIndex) {
    if (_state != QuizState.inProgress) return;

    _selectedAnswers[_currentQuestionIndex] = answerIndex;
    notifyListeners();
  }

  // Move to next question
  void nextQuestion() {
    _timer?.cancel();

    if (_currentQuestionIndex < _questions.length - 1) {
      _currentQuestionIndex++;
      _startTimer();
      notifyListeners();
    } else {
      finishQuiz();
    }
  }

  // Finish quiz and calculate results
  void finishQuiz() {
    _timer?.cancel();

    int correctAnswers = 0;
    List<AnswerRecord> records = [];

    for (int i = 0; i < _questions.length; i++) {
      final question = _questions[i];
      final selectedAnswer = _selectedAnswers[i];
      final isCorrect = selectedAnswer == question.correctAnswerIndex;

      if (isCorrect) correctAnswers++;

      records.add(AnswerRecord(
        questionIndex: i,
        question: question.question,
        selectedAnswerIndex: selectedAnswer,
        correctAnswerIndex: question.correctAnswerIndex,
        options: question.options,
        explanation: question.explanation,
      ));
    }

    // Calculate score (20 points per correct answer)
    final scoreEarned = correctAnswers * 20;
    _totalScore += scoreEarned;
    _quizzesTaken++;
    _saveUserStats();

    _lastResult = QuizResult(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      subject: _selectedSubject,
      totalQuestions: _questions.length,
      correctAnswers: correctAnswers,
      timeTaken: (_questions.length * _timePerQuestion) -
          (_remainingTime + (_questions.length - _currentQuestionIndex - 1) * _timePerQuestion),
      completedAt: DateTime.now(),
      answerRecords: records,
    );

    _quizHistory.add(_lastResult!);

    // Submit to API
    _apiService.submitQuizResult(
      userId: 'user_${DateTime.now().millisecondsSinceEpoch}',
      subject: _selectedSubject,
      score: correctAnswers,
      totalQuestions: _questions.length,
    );

    _state = QuizState.finished;
    notifyListeners();
  }

  // Load leaderboard
  Future<void> loadLeaderboard() async {
    try {
      _leaderboard = await _apiService.fetchLeaderboard();

      // Update "You" entry with current score
      final youIndex = _leaderboard.indexWhere((u) => u.username == 'player');
      if (youIndex != -1) {
        _leaderboard[youIndex] = User(
          id: _leaderboard[youIndex].id,
          name: 'You',
          username: 'player',
          email: 'player@quiz.com',
          totalScore: _totalScore,
          quizzesTaken: _quizzesTaken,
        );

        // Re-sort leaderboard
        _leaderboard.sort((a, b) => b.totalScore.compareTo(a.totalScore));
      }

      notifyListeners();
    } catch (e) {
      print('Error loading leaderboard: $e');
    }
  }

  // Reset quiz
  void resetQuiz() {
    _timer?.cancel();
    _state = QuizState.initial;
    _questions = [];
    _currentQuestionIndex = 0;
    _selectedAnswers = [];
    _remainingTime = _timePerQuestion;
    _lastResult = null;
    notifyListeners();
  }

  // Get subject color
  Color getSubjectColor(String subject) {
    final subjectData = subjects.firstWhere(
          (s) => s['name'] == subject,
      orElse: () => {'color': const Color(0xFF6C63FF)},
    );
    return subjectData['color'] as Color;
  }

  // Get subject icon
  IconData getSubjectIcon(String subject) {
    final subjectData = subjects.firstWhere(
          (s) => s['name'] == subject,
      orElse: () => {'icon': Icons.quiz},
    );
    return subjectData['icon'] as IconData;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
