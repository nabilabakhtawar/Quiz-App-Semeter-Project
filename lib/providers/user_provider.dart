import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/storage_service.dart';
import '../services/api_service.dart';

class UserProvider with ChangeNotifier {
  final StorageService _storageService = StorageService();
  final ApiService _apiService = ApiService();

  User? _currentUser;
  List<User> _leaderboard = [];
  bool _isLoading = false;

  User? get currentUser => _currentUser;
  List<User> get leaderboard => _leaderboard;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;

  UserProvider() {
    _loadUser();
  }

  Future<void> _loadUser() async {
    _currentUser = await _storageService.getUser();
    notifyListeners();
  }

  Future<void> login(String username) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Fetch users from API
      final users = await _apiService.fetchUsers();
      
      // Find user by username or create a guest user
      _currentUser = users.firstWhere(
        (user) => user.username.toLowerCase() == username.toLowerCase(),
        orElse: () => User(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: username,
          email: '$username@quiz.app',
          username: username,
        ),
      );

      await _storageService.saveUser(_currentUser!);
      notifyListeners();
    } catch (e) {
      print('Error during login: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _storageService.clearUser();
    _currentUser = null;
    notifyListeners();
  }

  Future<void> updateUserScore(int score) async {
    if (_currentUser == null) return;

    _currentUser = _currentUser!.copyWith(
      totalScore: _currentUser!.totalScore + score,
      quizzesTaken: _currentUser!.quizzesTaken + 1,
    );

    await _storageService.saveUser(_currentUser!);
    notifyListeners();
  }

  Future<void> loadLeaderboard() async {
    _isLoading = true;
    notifyListeners();

    try {
      _leaderboard = await _apiService.fetchUsers();
      notifyListeners();
    } catch (e) {
      print('Error loading leaderboard: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
