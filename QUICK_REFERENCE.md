# Quiz Master - Quick Reference Guide

## 📋 File Structure Overview

```
quiz_app/
│
├── 📄 pubspec.yaml                 # Project configuration & dependencies
├── 📄 README.md                    # Main documentation
├── 📄 SETUP_GUIDE.md               # Detailed setup instructions
├── 📄 FEATURES.md                  # Complete features documentation
│
├── 📁 lib/                         # Main application code
│   │
│   ├── 📄 main.dart                # App entry point (550 lines)
│   │   ├── MyApp                   # Root widget with providers
│   │   ├── SplashScreen            # Animated splash screen
│   │   └── LoginScreen             # User authentication
│   │
│   ├── 📁 models/                  # Data structures
│   │   ├── question.dart           # Question model with JSON parsing
│   │   ├── quiz_result.dart        # Quiz result storage
│   │   └── user.dart               # User data model
│   │
│   ├── 📁 providers/               # State management
│   │   ├── quiz_provider.dart      # Quiz logic & timer (180 lines)
│   │   ├── theme_provider.dart     # Theme switching (80 lines)
│   │   └── user_provider.dart      # User auth & leaderboard (90 lines)
│   │
│   ├── 📁 screens/                 # UI screens
│   │   ├── home_screen.dart        # Main menu (400 lines)
│   │   ├── quiz_screen.dart        # Active quiz (250 lines)
│   │   ├── result_screen.dart      # Results display (350 lines)
│   │   └── leaderboard_screen.dart # Rankings (280 lines)
│   │
│   ├── 📁 services/                # Business logic
│   │   ├── api_service.dart        # HTTP requests (120 lines)
│   │   └── storage_service.dart    # Local persistence (100 lines)
│   │
│   ├── 📁 widgets/                 # Reusable components
│   │   ├── navigation_drawer.dart  # App drawer (220 lines)
│   │   ├── question_card.dart      # Question display (100 lines)
│   │   ├── option_button.dart      # Answer option (100 lines)
│   │   └── progress_bar.dart       # Progress indicator (30 lines)
│   │
│   └── 📁 utils/                   # Utilities
│       └── constants.dart          # App constants (80 lines)
│
└── 📁 assets/                      # App assets
    └── images/                     # Images folder

Total: ~2,700 lines of code
```

---

## 🚀 Quick Start Commands

```bash
# Setup
flutter pub get

# Run on device
flutter run

# Run on specific device
flutter devices
flutter run -d <device-id>

# Build release
flutter build apk --release        # Android
flutter build ios --release        # iOS
flutter build web --release        # Web

# Clean build
flutter clean && flutter pub get

# Check issues
flutter doctor
```

---

## 📦 Dependencies Summary

| Package | Version | Purpose |
|---------|---------|---------|
| provider | ^6.1.1 | State management |
| http | ^1.1.0 | API requests |
| google_fonts | ^6.1.0 | Custom fonts |
| flutter_spinkit | ^5.2.0 | Loading animations |
| shared_preferences | ^2.2.2 | Local storage |

---

## 🎨 Key Classes & Their Roles

### Models
```dart
Question        → Quiz question data
QuizResult      → Quiz completion data
User            → User profile data
```

### Providers
```dart
QuizProvider    → Quiz state, timer, scoring
ThemeProvider   → Dark/light mode
UserProvider    → Authentication, leaderboard
```

### Services
```dart
ApiService      → Fetch questions, submit results
StorageService  → Save/load local data
```

### Screens
```dart
HomeScreen      → Subject selection, start quiz
QuizScreen      → Question display, answer
ResultScreen    → Score display, review
LeaderboardScreen → Rankings display
```

---

## 🔧 Common Customization Points

### Change App Name
**File**: `pubspec.yaml` & `lib/utils/constants.dart`
```yaml
name: your_app_name  # pubspec.yaml
```
```dart
static const String appName = 'Your Name';  // constants.dart
```

### Change Timer Duration
**File**: `lib/utils/constants.dart`
```dart
static const int secondsPerQuestion = 45;  // Change from 30
```

### Change Theme Colors
**File**: `lib/providers/theme_provider.dart`
```dart
seedColor: Colors.purple,  // Change from blue
```

### Add New Subject
**File**: `lib/utils/constants.dart`
```dart
// 1. Add to subjects list
static const List<String> subjects = ['Math', 'Physics'];

// 2. Add icon
static const Map<String, IconData> subjectIcons = {
  'Physics': Icons.science,
};

// 3. Add color
static const Map<String, Color> subjectColors = {
  'Physics': Color(0xFF00BCD4),
};
```

### Change API Endpoint
**File**: `lib/services/api_service.dart`
```dart
static const String baseUrl = 'https://your-api.com';
```

---

## 🎯 Core Features at a Glance

| Feature | Location | Lines |
|---------|----------|-------|
| Login | main.dart → LoginScreen | 150 |
| Subject Selection | home_screen.dart | 100 |
| Quiz Timer | quiz_provider.dart | 50 |
| Answer Validation | quiz_provider.dart | 30 |
| Score Calculation | quiz_provider.dart | 20 |
| Results Display | result_screen.dart | 200 |
| Leaderboard | leaderboard_screen.dart | 150 |
| Dark Mode | theme_provider.dart | 80 |
| Local Storage | storage_service.dart | 100 |

---

## 📱 Screen Flow

```
Splash Screen (3s)
    ↓
Login Screen
    ↓
Home Screen ←→ Navigation Drawer
    ↓              ├── Subjects
Quiz Screen        ├── Leaderboard
    ↓              ├── Dark Mode
Result Screen      └── Logout
    ↓
[Home or Retry]
```

---

## 🔄 State Management Flow

```
User Action → Widget
    ↓
Provider Method Called
    ↓
State Updated
    ↓
notifyListeners()
    ↓
Widgets Rebuild
    ↓
UI Updated
```

**Example:**
```dart
// 1. User taps Start Quiz
onPressed: () => quizProvider.startQuiz()

// 2. Provider updates state
void startQuiz() {
  _currentIndex = 0;
  _questions.shuffle();
  notifyListeners();  // ← Triggers rebuild
}

// 3. Widget rebuilds with new data
Consumer<QuizProvider>(
  builder: (context, provider, child) {
    return Text(provider.currentQuestion.question);
  },
)
```

---

## 🎨 Design System

### Colors
```dart
Primary (Blue):     #2196F3
Secondary (Orange): #FF9800
Success (Green):    #4CAF50
Error (Red):        #F44336
Background (Light): #FFFFFF
Background (Dark):  #121212
```

### Typography
```dart
Font Family: Poppins (Google Fonts)

Headline Large:  32px, Bold
Headline Small:  24px, Bold
Title Large:     20px, Bold
Title Medium:    16px, Bold
Body Large:      16px, Regular
Body Medium:     14px, Regular
Body Small:      12px, Regular
```

### Spacing
```dart
Small:       8px
Medium:      16px
Large:       24px
Extra Large: 32px
```

### Border Radius
```dart
Small:  8px
Medium: 12px
Large:  16px
```

---

## 🔍 Debugging Tips

### Check Provider State
```dart
// Add print statements in provider
void updateScore(int score) {
  print('Score before: $_score');
  _score = score;
  print('Score after: $_score');
  notifyListeners();
}
```

### Monitor API Calls
```dart
// In api_service.dart
Future<List<Question>> fetchQuestions() async {
  print('Fetching questions...');
  final response = await http.get(...);
  print('Response: ${response.body}');
  return ...;
}
```

### Check Local Storage
```dart
// View saved data
final prefs = await SharedPreferences.getInstance();
print('Saved user: ${prefs.getString('current_user')}');
```

### Flutter DevTools
```bash
# Open DevTools
flutter run --debug
# Then press 'v' in terminal to open DevTools
```

---

## 🐛 Common Issues & Quick Fixes

| Issue | Quick Fix |
|-------|-----------|
| White screen | `flutter clean && flutter pub get` |
| Timer not working | Check notifyListeners() calls |
| API not loading | Verify internet, check console |
| Dark mode not saving | Clear app data |
| Build fails | `flutter clean` then rebuild |
| Hot reload not working | Full restart app |

---

## 📊 Performance Checklist

- [ ] Use const constructors where possible
- [ ] Implement lazy loading (ListView.builder)
- [ ] Optimize images (compress, use WebP)
- [ ] Use Selector instead of Consumer when possible
- [ ] Dispose controllers and timers
- [ ] Avoid unnecessary rebuilds
- [ ] Profile with Flutter DevTools

---

## 🧪 Testing Commands

```bash
# Unit tests
flutter test

# Widget tests
flutter test test/widgets/

# Integration tests
flutter test integration_test/

# Test coverage
flutter test --coverage

# View coverage
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

---

## 📚 Useful Resources

- **Flutter Docs**: https://flutter.dev/docs
- **Provider Docs**: https://pub.dev/packages/provider
- **Material Design**: https://m3.material.io/
- **Google Fonts**: https://fonts.google.com/
- **JSONPlaceholder**: https://jsonplaceholder.typicode.com/

---

## 🔐 Environment Variables (Optional)

Create `.env` file:
```env
API_BASE_URL=https://your-api.com
API_KEY=your_api_key_here
```

Add to `.gitignore`:
```
.env
```

Use with flutter_dotenv:
```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

await dotenv.load();
String apiUrl = dotenv.env['API_BASE_URL'];
```

---

## 📝 Git Workflow

```bash
# Initialize
git init
git add .
git commit -m "Initial commit: Quiz Master app"

# Create remote repo on GitHub
git remote add origin https://github.com/username/quiz-app.git
git push -u origin main

# Daily workflow
git add .
git commit -m "Description of changes"
git push
```

---

## 🚢 Deployment Checklist

- [ ] Update app version in pubspec.yaml
- [ ] Update app icon
- [ ] Update splash screen
- [ ] Test on multiple devices
- [ ] Test both light and dark modes
- [ ] Check all API endpoints
- [ ] Remove debug prints
- [ ] Run flutter analyze
- [ ] Build release version
- [ ] Test release build
- [ ] Prepare store listings
- [ ] Submit to stores

---

## 💡 Pro Tips

1. **Use Shortcuts**: Learn Flutter/Dart shortcuts in your IDE
2. **Hot Reload**: Use `r` for hot reload, `R` for hot restart
3. **Widget Inspector**: Essential for debugging UI
4. **Code Snippets**: Create snippets for common patterns
5. **Extensions**: Install Flutter extensions for your IDE
6. **Documentation**: Comment complex logic
7. **Version Control**: Commit often with clear messages
8. **Testing**: Write tests as you code
9. **Code Review**: Review your own code before committing
10. **Stay Updated**: Keep Flutter and dependencies updated

---

## 📞 Support

For questions or issues:
1. Check documentation files
2. Search existing issues on GitHub
3. Create new issue with details
4. Include error messages and logs

---

## 🎉 Congratulations!

You now have a complete, professional quiz application. Customize it, expand it, and make it your own!

Happy Coding! 🚀
