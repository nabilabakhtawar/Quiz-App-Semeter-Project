# API Integration Guide - Quiz Master

## Overview

This guide explains how the Quiz Master app integrates with JSONPlaceholder API and how to replace it with your own backend.

---

## Current Setup: JSONPlaceholder

### Base URL
```
https://jsonplaceholder.typicode.com
```

### Endpoints Used

#### 1. GET /posts - Fetch Questions
**Purpose**: Retrieve quiz questions

**Request:**
```http
GET https://jsonplaceholder.typicode.com/posts
```

**Response:**
```json
[
  {
    "userId": 1,
    "id": 1,
    "title": "What is the capital of France?",
    "body": "A) Paris B) London C) Berlin D) Madrid"
  },
  {
    "userId": 1,
    "id": 2,
    "title": "What is 2 + 2?",
    "body": "A) 3 B) 4 C) 5 D) 6"
  }
]
```

**How We Parse It:**
```dart
factory Question.fromJson(Map<String, dynamic> json) {
  // Extract question from 'title'
  String question = json['title'];
  
  // Parse options from 'body'
  RegExp exp = RegExp(r'[A-D]\)\s*([^A-D]+)');
  List<String> options = exp.allMatches(json['body'])
      .map((match) => match.group(1)!.trim())
      .toList();
  
  return Question(
    id: json['id'],
    question: question,
    options: options,
    correctOptionIndex: (json['userId'] % 4), // Random for demo
    subject: _determineSubject(json['id']),
  );
}
```

#### 2. GET /users - Fetch Users
**Purpose**: Get user data for leaderboard

**Request:**
```http
GET https://jsonplaceholder.typicode.com/users
```

**Response:**
```json
[
  {
    "id": 1,
    "name": "Leanne Graham",
    "username": "Bret",
    "email": "Sincere@april.biz",
    "address": {...},
    "phone": "1-770-736-8031 x56442",
    "website": "hildegard.org",
    "company": {...}
  }
]
```

**How We Use It:**
```dart
Future<List<User>> fetchUsers() async {
  final response = await http.get(Uri.parse('$baseUrl/users'));
  List<dynamic> data = json.decode(response.body);
  
  return data.map((json) {
    var user = User.fromJson(json);
    // Add random scores for demo
    return user.copyWith(
      totalScore: (user.id.hashCode % 1000).abs(),
      quizzesTaken: (user.id.hashCode % 50).abs(),
    );
  }).toList();
}
```

#### 3. POST /comments - Submit Results
**Purpose**: Submit quiz results

**Request:**
```http
POST https://jsonplaceholder.typicode.com/comments
Content-Type: application/json

{
  "postId": 1,
  "name": "User1",
  "email": "user1@example.com",
  "body": "{\"score\": 8, \"total\": 10, \"subject\": \"Math\"}"
}
```

**Response:**
```json
{
  "id": 501,
  ...submitted data
}
```

**How We Submit:**
```dart
Future<bool> submitQuizResult(Map<String, dynamic> result) async {
  final response = await http.post(
    Uri.parse('$baseUrl/comments'),
    headers: {'Content-Type': 'application/json'},
    body: json.encode(result),
  );
  return response.statusCode == 201;
}
```

---

## Replacing with Your Own API

### Option 1: Custom Backend

#### Step 1: Update Base URL

**File**: `lib/services/api_service.dart`
```dart
class ApiService {
  static const String baseUrl = 'https://your-api.com/api'; // Update this
```

#### Step 2: Define Your API Endpoints

```dart
// Questions endpoint
Future<List<Question>> fetchQuestions({String? subject}) async {
  final url = subject != null
      ? '$baseUrl/questions?subject=$subject'
      : '$baseUrl/questions';
  
  final response = await http.get(
    Uri.parse(url),
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer YOUR_TOKEN', // If needed
    },
  );
  
  if (response.statusCode == 200) {
    List<dynamic> data = json.decode(response.body);
    return data.map((json) => Question.fromJson(json)).toList();
  } else {
    throw Exception('Failed to load questions: ${response.statusCode}');
  }
}
```

#### Step 3: Update Question Model

If your API returns different JSON structure:

```dart
// Your API returns:
{
  "question_id": 1,
  "question_text": "What is 2+2?",
  "choices": ["2", "3", "4", "5"],
  "correct_answer": 2,
  "category": "Math",
  "difficulty": "easy"
}

// Update fromJson:
factory Question.fromJson(Map<String, dynamic> json) {
  return Question(
    id: json['question_id'],
    question: json['question_text'],
    options: List<String>.from(json['choices']),
    correctOptionIndex: json['correct_answer'],
    subject: json['category'],
    difficulty: json['difficulty'],
  );
}
```

#### Step 4: Add Authentication (Optional)

```dart
class ApiService {
  String? _authToken;
  
  // Login
  Future<void> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      body: json.encode({
        'username': username,
        'password': password,
      }),
    );
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      _authToken = data['token'];
      // Save token to secure storage
    }
  }
  
  // Add token to all requests
  Future<http.Response> _authenticatedGet(String url) async {
    return await http.get(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_authToken',
      },
    );
  }
}
```

---

### Option 2: Firebase Integration

#### Step 1: Setup Firebase

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Login to Firebase
firebase login

# Configure Firebase for your project
flutterfire configure
```

#### Step 2: Add Dependencies

**pubspec.yaml**
```yaml
dependencies:
  firebase_core: ^2.24.2
  cloud_firestore: ^4.13.6
  firebase_auth: ^4.15.3
```

#### Step 3: Initialize Firebase

**main.dart**
```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(MyApp());
}
```

#### Step 4: Create Firestore Service

```dart
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  
  // Fetch questions
  Future<List<Question>> fetchQuestions(String subject) async {
    Query query = _db.collection('questions');
    
    if (subject != 'All') {
      query = query.where('subject', isEqualTo: subject);
    }
    
    final snapshot = await query.get();
    return snapshot.docs
        .map((doc) => Question.fromJson(doc.data() as Map<String, dynamic>))
        .toList();
  }
  
  // Save quiz result
  Future<void> saveQuizResult(QuizResult result) async {
    await _db.collection('quiz_results').add(result.toJson());
  }
  
  // Get leaderboard
  Future<List<User>> getLeaderboard() async {
    final snapshot = await _db
        .collection('users')
        .orderBy('totalScore', descending: true)
        .limit(50)
        .get();
    
    return snapshot.docs
        .map((doc) => User.fromJson(doc.data()))
        .toList();
  }
}
```

#### Step 5: Firestore Data Structure

```
quiz_app/
├── questions/
│   ├── {questionId}
│   │   ├── question: "What is 2+2?"
│   │   ├── options: ["2", "3", "4", "5"]
│   │   ├── correctOptionIndex: 2
│   │   ├── subject: "Math"
│   │   └── difficulty: "easy"
│   │
├── users/
│   ├── {userId}
│   │   ├── name: "John Doe"
│   │   ├── email: "john@example.com"
│   │   ├── totalScore: 450
│   │   └── quizzesTaken: 15
│   │
└── quiz_results/
    ├── {resultId}
    │   ├── userId: "user123"
    │   ├── subject: "Math"
    │   ├── score: 8
    │   ├── totalQuestions: 10
    │   └── timestamp: Timestamp
```

---

### Option 3: Local JSON Files

For offline mode or testing without backend:

#### Step 1: Create JSON File

**assets/data/questions.json**
```json
[
  {
    "id": 1,
    "question": "What is 2+2?",
    "options": ["2", "3", "4", "5"],
    "correctOptionIndex": 2,
    "subject": "Math",
    "difficulty": "easy"
  },
  {
    "id": 2,
    "question": "Capital of France?",
    "options": ["London", "Paris", "Berlin", "Madrid"],
    "correctOptionIndex": 1,
    "subject": "Geography",
    "difficulty": "easy"
  }
]
```

#### Step 2: Update pubspec.yaml

```yaml
flutter:
  assets:
    - assets/data/questions.json
```

#### Step 3: Load JSON

```dart
import 'dart:convert';
import 'package:flutter/services.dart';

class LocalDataService {
  Future<List<Question>> loadQuestions() async {
    final String jsonString = 
        await rootBundle.loadString('assets/data/questions.json');
    final List<dynamic> jsonData = json.decode(jsonString);
    return jsonData.map((json) => Question.fromJson(json)).toList();
  }
}
```

---

## API Error Handling

### Implement Proper Error Handling

```dart
Future<List<Question>> fetchQuestions() async {
  try {
    final response = await http.get(Uri.parse('$baseUrl/questions'))
        .timeout(Duration(seconds: 10));
    
    if (response.statusCode == 200) {
      return _parseQuestions(response.body);
    } else if (response.statusCode == 401) {
      throw UnauthorizedException('Please login again');
    } else if (response.statusCode == 404) {
      throw NotFoundException('Questions not found');
    } else if (response.statusCode >= 500) {
      throw ServerException('Server error. Please try again later');
    } else {
      throw ApiException('Error: ${response.statusCode}');
    }
  } on SocketException {
    throw NetworkException('No internet connection');
  } on TimeoutException {
    throw NetworkException('Request timed out');
  } catch (e) {
    throw ApiException('Unexpected error: $e');
  }
}

// Custom exceptions
class ApiException implements Exception {
  final String message;
  ApiException(this.message);
}

class NetworkException extends ApiException {
  NetworkException(String message) : super(message);
}

class UnauthorizedException extends ApiException {
  UnauthorizedException(String message) : super(message);
}
```

### Display Errors to User

```dart
// In provider
String? _error;
String? get error => _error;

Future<void> loadQuestions() async {
  _isLoading = true;
  _error = null;
  notifyListeners();
  
  try {
    _questions = await _apiService.fetchQuestions();
  } catch (e) {
    _error = e.toString();
  } finally {
    _isLoading = false;
    notifyListeners();
  }
}

// In UI
if (provider.error != null)
  ErrorWidget(
    message: provider.error!,
    onRetry: () => provider.loadQuestions(),
  )
```

---

## API Testing

### Using Postman

1. **Create Collection**: "Quiz App API"
2. **Add Requests**:
   - GET Questions
   - POST Submit Result
   - GET Leaderboard
3. **Set Environment Variables**:
   - `base_url`: https://your-api.com
   - `auth_token`: Your token
4. **Test Each Endpoint**

### Using cURL

```bash
# Get questions
curl -X GET https://your-api.com/api/questions \
  -H "Content-Type: application/json"

# Submit result
curl -X POST https://your-api.com/api/results \
  -H "Content-Type: application/json" \
  -d '{"userId":"123","score":8,"total":10}'
```

---

## Rate Limiting

### Implement Rate Limiting

```dart
class ApiService {
  DateTime? _lastRequestTime;
  static const _minRequestInterval = Duration(seconds: 1);
  
  Future<void> _throttleRequest() async {
    if (_lastRequestTime != null) {
      final timeSinceLastRequest = DateTime.now().difference(_lastRequestTime!);
      if (timeSinceLastRequest < _minRequestInterval) {
        await Future.delayed(_minRequestInterval - timeSinceLastRequest);
      }
    }
    _lastRequestTime = DateTime.now();
  }
  
  Future<List<Question>> fetchQuestions() async {
    await _throttleRequest();
    // ... fetch logic
  }
}
```

---

## Caching Strategy

### Implement Response Caching

```dart
class CachedApiService {
  final Map<String, dynamic> _cache = {};
  final Duration _cacheExpiry = Duration(minutes: 5);
  
  Future<List<Question>> fetchQuestions({bool forceRefresh = false}) async {
    final cacheKey = 'questions';
    
    if (!forceRefresh && _cache.containsKey(cacheKey)) {
      final cachedData = _cache[cacheKey];
      if (DateTime.now().difference(cachedData['timestamp']) < _cacheExpiry) {
        return cachedData['data'] as List<Question>;
      }
    }
    
    final questions = await _apiService.fetchQuestions();
    _cache[cacheKey] = {
      'data': questions,
      'timestamp': DateTime.now(),
    };
    
    return questions;
  }
}
```

---

## Security Best Practices

1. **Use HTTPS**: Always use secure connections
2. **API Keys**: Store in environment variables, not in code
3. **Token Management**: Secure token storage
4. **Input Validation**: Validate all user inputs
5. **Rate Limiting**: Prevent abuse
6. **Error Messages**: Don't expose sensitive information

---

## Summary

- JSONPlaceholder is great for prototyping
- Replace with real backend for production
- Firebase is easiest for quick deployment
- Custom backend gives most control
- Always implement proper error handling
- Cache responses when appropriate
- Secure all API communications

---

Need help? Check the main README.md or create an issue!
