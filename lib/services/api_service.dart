import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/question.dart';
import '../models/user.dart';

class ApiService {
  // The Trivia API base URL
  static const String triviaApiUrl = 'https://the-trivia-api.com/v2/questions';

  // Singleton pattern
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // Map app subjects to API categories
  static const Map<String, String> subjectToCategory = {
    'Science': 'science',
    'Geography': 'geography',
    'History': 'history',
    'Music': 'music',
    'Food & Drink': 'food_and_drink',
    'Arts & Literature': 'arts_and_literature',
    'Film & TV': 'film_and_tv',
    'Sport & Leisure': 'sport_and_leisure',
    'General': 'general_knowledge',
    'Society & Culture': 'society_and_culture',
  };

  // Fetch questions from The Trivia API
  Future<List<Question>> fetchQuestionsFromApi(String subject, {int limit = 10}) async {
    try {
      // Build the API URL with category filter
      String url = '$triviaApiUrl?limit=$limit';

      // Add category filter if not "General"
      final category = subjectToCategory[subject];
      if (category != null && category != 'general_knowledge') {
        url += '&categories=$category';
      }

      print('Fetching questions from: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Question.fromTriviaApi(json)).toList();
      } else {
        print('API returned status: ${response.statusCode}');
        throw Exception('Failed to load questions from API');
      }
    } catch (e) {
      print('API Error: $e');
      // Return sample questions as fallback
      return Question.getSampleQuestions(subject);
    }
  }

  // Fetch users for leaderboard (simulated)
  Future<List<User>> fetchLeaderboard() async {
    // Return sample leaderboard (in production, use Firebase or your backend)
    return User.getSampleLeaderboard();
  }

  // Submit quiz results (simulated)
  Future<bool> submitQuizResult({
    required String userId,
    required String subject,
    required int score,
    required int totalQuestions,
  }) async {
    // In production, send to your backend/Firebase
    print('Quiz Result: $subject - Score: $score/$totalQuestions');
    return true;
  }

  // Get questions - fetches from API with fallback
  Future<List<Question>> getQuestions(String subject, {int limit = 10}) async {
    try {
      final questions = await fetchQuestionsFromApi(subject, limit: limit);
      if (questions.isNotEmpty) {
        return questions;
      }
    } catch (e) {
      print('Failed to fetch from API: $e');
    }
    // Fallback to sample questions
    return Question.getSampleQuestions(subject);
  }
}
