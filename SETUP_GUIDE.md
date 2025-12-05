# Quiz Master - Complete Setup & Development Guide

## Table of Contents
1. [Quick Start](#quick-start)
2. [Detailed Setup](#detailed-setup)
3. [Understanding the Architecture](#understanding-the-architecture)
4. [Code Explanation](#code-explanation)
5. [Customization Guide](#customization-guide)
6. [Testing](#testing)
7. [Deployment](#deployment)

---

## Quick Start

```bash
# 1. Navigate to project directory
cd quiz_app

# 2. Get dependencies
flutter pub get

# 3. Run the app
flutter run
```

---

## Detailed Setup

### 1. Install Flutter

**For Windows:**
- Download Flutter SDK from https://flutter.dev/docs/get-started/install
- Extract to C:\src\flutter
- Add to PATH: C:\src\flutter\bin
- Run `flutter doctor` to verify

**For macOS:**
```bash
brew install flutter
flutter doctor
```

**For Linux:**
```bash
sudo snap install flutter --classic
flutter doctor
```

### 2. Install IDE

**Android Studio:**
- Download from https://developer.android.com/studio
- Install Flutter plugin
- Install Dart plugin

**VS Code:**
- Download from https://code.visualstudio.com/
- Install Flutter extension
- Install Dart extension

### 3. Setup Emulator

**Android:**
```bash
# Open Android Studio
# Tools > AVD Manager > Create Virtual Device
# Select a device (e.g., Pixel 4)
# Select system image (API 30+)
# Finish setup
```

**iOS (macOS only):**
```bash
xcode-select --install
open -a Simulator
```

### 4. Project Setup

```bash
# Clone/Extract project
cd quiz_app

# Install dependencies
flutter pub get

# Check for issues
flutter doctor

# Run app
flutter run
```

---

## Understanding the Architecture

### State Management (Provider Pattern)

The app uses Provider for state management. Here's how it works:

```dart
// 1. Create a ChangeNotifier class
class QuizProvider with ChangeNotifier {
  int _score = 0;
  
  void updateScore(int newScore) {
    _score = newScore;
    notifyListeners(); // This rebuilds all listeners
  }
}

// 2. Provide it at the top level (main.dart)
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => QuizProvider()),
  ],
  child: MyApp(),
)

// 3. Consume it in widgets
Consumer<QuizProvider>(
  builder: (context, quizProvider, child) {
    return Text('Score: ${quizProvider._score}');
  },
)

// OR

final quizProvider = Provider.of<QuizProvider>(context);
```

### Data Flow

```
User Action → Widget → Provider → API/Storage → Provider → Widget Update
```

**Example: Starting a Quiz**
1. User taps "Start Quiz" button
2. `HomeScreen` calls `quizProvider.startQuiz()`
3. `QuizProvider` shuffles questions and starts timer
4. `notifyListeners()` is called
5. `QuizScreen` rebuilds with new data

---

## Code Explanation

### 1. Models

**question.dart**
```dart
class Question {
  final int id;
  final String question;
  final List<String> options;
  final int correctOptionIndex;
  
  // Factory constructor to create from JSON
  factory Question.fromJson(Map<String, dynamic> json) {
    // Parses API response into Question object
  }
}
```

**Purpose**: Represents a quiz question with its options and correct answer.

### 2. Services

**api_service.dart**
```dart
class ApiService {
  // Fetches questions from API
  Future<List<Question>> fetchQuestions() async {
    final response = await http.get(Uri.parse('$baseUrl/posts'));
    // Convert JSON to Question objects
  }
}
```

**Purpose**: Handles all API communication with JSONPlaceholder.

**storage_service.dart**
```dart
class StorageService {
  // Save data locally
  Future<void> saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user', json.encode(user.toJson()));
  }
}
```

**Purpose**: Manages local data persistence using SharedPreferences.

### 3. Providers

**quiz_provider.dart**
```dart
class QuizProvider with ChangeNotifier {
  // Manages quiz state
  List<Question> _questions = [];
  int _currentIndex = 0;
  Timer? _timer;
  
  void startQuiz() {
    _questions.shuffle(); // Randomize questions
    _startTimer();        // Start countdown
    notifyListeners();    // Update UI
  }
  
  void submitAnswer(int answer) {
    _userAnswers[_currentIndex] = answer;
    _currentIndex++;
    notifyListeners();
  }
}
```

**Purpose**: Central hub for quiz logic, state, and timer management.

### 4. Screens

**home_screen.dart**
- Displays subject selection
- Configures quiz settings
- Navigates to quiz

**quiz_screen.dart**
- Shows current question
- Displays timer
- Handles answer submission
- Progress bar

**result_screen.dart**
- Calculates and displays score
- Shows answer review
- Provides retry option

### 5. Widgets

**option_button.dart**
```dart
Widget build(BuildContext context) {
  return InkWell(
    onTap: onTap,
    child: Container(
      decoration: BoxDecoration(
        color: isSelected ? primaryColor : null,
        border: Border.all(...),
      ),
      child: Row(
        children: [
          CircleAvatar(child: Text(label)), // A, B, C, D
          Text(option),                      // Option text
          if (showResult) Icon(...),         // Check/X icon
        ],
      ),
    ),
  );
}
```

**Purpose**: Reusable button for quiz options with visual feedback.

---

## Customization Guide

### 1. Change App Name

**pubspec.yaml**
```yaml
name: your_app_name
```

**lib/utils/constants.dart**
```dart
static const String appName = 'Your App Name';
```

### 2. Modify Timer Duration

**lib/utils/constants.dart**
```dart
static const int secondsPerQuestion = 45; // Change from 30 to 45
```

### 3. Add New Subjects

**lib/utils/constants.dart**
```dart
static const List<String> subjects = [
  'All',
  'Math',
  'Science',
  'Programming', // NEW
];

static const Map<String, IconData> subjectIcons = {
  'Programming': Icons.code, // NEW
};

static const Map<String, Color> subjectColors = {
  'Programming': Color(0xFF9C27B0), // NEW
};
```

### 4. Use Real Backend

**lib/services/api_service.dart**
```dart
class ApiService {
  static const String baseUrl = 'https://your-api.com'; // Change this
  
  Future<List<Question>> fetchQuestions() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/questions'), // Your endpoint
      headers: {
        'Authorization': 'Bearer YOUR_TOKEN', // If needed
      },
    );
    
    // Parse your API response format
    List<dynamic> data = json.decode(response.body);
    return data.map((json) => Question.fromJson(json)).toList();
  }
}
```

### 5. Change Theme Colors

**lib/providers/theme_provider.dart**
```dart
final ThemeData _lightTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.purple, // Change this
    brightness: Brightness.light,
  ),
);
```

### 6. Add App Icon

1. Generate icons at https://appicon.co/
2. Place in `android/app/src/main/res/` (Android)
3. Place in `ios/Runner/Assets.xcassets/` (iOS)

OR use flutter_launcher_icons package:

```yaml
dev_dependencies:
  flutter_launcher_icons: ^0.13.1

flutter_icons:
  android: true
  ios: true
  image_path: "assets/icon/icon.png"
```

```bash
flutter pub run flutter_launcher_icons
```

### 7. Modify Question Format

If your API returns different JSON:

**lib/models/question.dart**
```dart
factory Question.fromJson(Map<String, dynamic> json) {
  return Question(
    id: json['question_id'],           // Your field names
    question: json['question_text'],
    options: List<String>.from(json['choices']),
    correctOptionIndex: json['correct_index'],
    subject: json['category'],
    difficulty: json['level'],
  );
}
```

---

## Testing

### Unit Testing

**test/models/question_test.dart**
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/models/question.dart';

void main() {
  test('Question fromJson creates valid object', () {
    final json = {
      'id': 1,
      'title': 'Test question?',
      'body': 'A) Option1 B) Option2',
    };
    
    final question = Question.fromJson(json);
    
    expect(question.id, 1);
    expect(question.question, 'Test question?');
    expect(question.options.length, greaterThan(0));
  });
}
```

Run tests:
```bash
flutter test
```

### Widget Testing

**test/widgets/option_button_test.dart**
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/widgets/option_button.dart';

void main() {
  testWidgets('OptionButton displays correctly', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OptionButton(
            option: 'Test Option',
            label: 'A',
            isSelected: false,
            onTap: () {},
          ),
        ),
      ),
    );
    
    expect(find.text('Test Option'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
  });
}
```

### Integration Testing

Create `integration_test/app_test.dart`:
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:quiz_app/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  
  testWidgets('Complete quiz flow', (tester) async {
    await tester.pumpWidget(MyApp());
    
    // Wait for splash screen
    await tester.pumpAndSettle(Duration(seconds: 3));
    
    // Enter username
    await tester.enterText(find.byType(TextField), 'TestUser');
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    
    // Start quiz
    await tester.tap(find.text('Start Quiz'));
    await tester.pumpAndSettle();
    
    // Answer question
    await tester.tap(find.byType(OptionButton).first);
    await tester.tap(find.text('Submit Answer'));
    await tester.pumpAndSettle();
    
    // Verify navigation to next question
    expect(find.byType(QuizScreen), findsOneWidget);
  });
}
```

Run integration tests:
```bash
flutter test integration_test
```

---

## Deployment

### Android (APK)

```bash
# Build APK
flutter build apk --release

# Output location:
# build/app/outputs/flutter-apk/app-release.apk

# Build App Bundle (for Play Store)
flutter build appbundle --release

# Output location:
# build/app/outputs/bundle/release/app-release.aab
```

### iOS (IPA)

```bash
# Open Xcode
open ios/Runner.xcworkspace

# In Xcode:
# 1. Select "Any iOS Device"
# 2. Product > Archive
# 3. Distribute App > App Store Connect

# OR via command line:
flutter build ios --release
```

### Web

```bash
# Build for web
flutter build web --release

# Output location:
# build/web/

# Deploy to hosting (Firebase, Netlify, etc.)
firebase deploy
```

---

## Performance Optimization

### 1. Use const Constructors
```dart
const Text('Hello') // Prevents unnecessary rebuilds
```

### 2. Lazy Loading
```dart
ListView.builder( // Only builds visible items
  itemCount: items.length,
  itemBuilder: (context, index) => ItemWidget(items[index]),
)
```

### 3. Image Optimization
- Use WebP format
- Compress images
- Use cached_network_image package

### 4. Reduce Provider Rebuilds
```dart
// Only rebuild when needed
Consumer<QuizProvider>(
  builder: (context, provider, child) {
    // This rebuilds
  },
)

// Use selector for specific values
Selector<QuizProvider, int>(
  selector: (context, provider) => provider.score,
  builder: (context, score, child) {
    // Only rebuilds when score changes
  },
)
```

---

## Common Issues & Solutions

### Issue: White screen on startup
**Solution**: Check console for errors, ensure all assets are included in pubspec.yaml

### Issue: Timer not updating
**Solution**: Ensure notifyListeners() is called in provider

### Issue: Questions not loading
**Solution**: Check API endpoint, internet connection, and JSON parsing

### Issue: Dark mode not working
**Solution**: Clear app data, verify ThemeProvider implementation

### Issue: Build fails
**Solution**: 
```bash
flutter clean
flutter pub get
flutter run
```

---

## Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Provider Package](https://pub.dev/packages/provider)
- [JSONPlaceholder API](https://jsonplaceholder.typicode.com/)
- [Material Design 3](https://m3.material.io/)
- [Google Fonts](https://fonts.google.com/)

---

## Next Steps

1. **Run the app** and test all features
2. **Customize** colors, themes, and branding
3. **Replace fake API** with your backend
4. **Add tests** for critical features
5. **Deploy** to app stores

Happy Coding! 🚀
