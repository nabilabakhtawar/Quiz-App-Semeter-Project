# QuizMaster Pro - Flutter Quiz App

A professional and polished quiz app built with Flutter that supports multiple subjects, featuring a modern UI, timer functionality, leaderboard, and dark mode support.

## 📱 Features

### Core Features
- ✅ **Multi-Subject Support** - Science, Mathematics, History, Geography, Technology, and General Knowledge
- ✅ **Timer System** - 30 seconds per question with visual countdown
- ✅ **No Going Back** - Users cannot return to previous questions
- ✅ **Randomized Questions** - Questions are shuffled for each quiz session
- ✅ **Progress Indicator** - Visual progress bar showing quiz completion
- ✅ **Results Screen** - Comprehensive score display with grade and performance message
- ✅ **Answer Review** - View correct answers with explanations after completing the quiz
- ✅ **Leaderboard** - Track top scores with animated podium display

### UI/UX Features
- ✅ **Modern Clean Design** - Intuitive and visually appealing interface
- ✅ **Navigation Drawer** - Easy subject selection and navigation
- ✅ **Dark Mode Support** - Toggle between light and dark themes
- ✅ **Smooth Animations** - Engaging transitions and micro-interactions
- ✅ **Responsive Layout** - Optimized for both iOS and Android

### Backend Integration
- ✅ **JSONPlaceholder API** - Simulated backend for fetching data
- ✅ **Local Storage** - Persistent user stats using SharedPreferences

## 📁 Project Structure

```
quiz_app/
├── lib/
│   ├── main.dart                      # App entry point
│   │
│   ├── config/
│   │   └── theme.dart                 # Theme configuration (light/dark)
│   │
│   ├── models/
│   │   ├── question.dart              # Question model with sample data
│   │   ├── quiz_result.dart           # Quiz result and answer record models
│   │   └── user.dart                  # User model for leaderboard
│   │
│   ├── providers/
│   │   ├── quiz_provider.dart         # Main quiz state management
│   │   └── theme_provider.dart        # Theme state management
│   │
│   ├── screens/
│   │   ├── home_screen.dart           # Main home screen with subjects
│   │   ├── quiz_screen.dart           # Quiz taking screen with timer
│   │   ├── results_screen.dart        # Results and answer review
│   │   └── leaderboard_screen.dart    # Leaderboard display
│   │
│   ├── services/
│   │   └── api_service.dart           # JSONPlaceholder API integration
│   │
│   └── widgets/
│       ├── question_card.dart         # Question display widget
│       └── option_tile.dart           # Answer option widget
│
├── pubspec.yaml                        # Dependencies configuration
└── README.md                           # This file
```

## 🔧 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.1          # State management
  http: ^1.1.0              # HTTP requests for API
  google_fonts: ^6.1.0      # Custom fonts
  shared_preferences: ^2.2.2 # Local storage
  percent_indicator: ^4.2.3  # Progress indicators
  flutter_animate: ^4.3.0    # Animations
  cupertino_icons: ^1.0.6
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.0.0 or higher)
- Dart SDK (3.0.0 or higher)
- Android Studio / VS Code with Flutter extensions
- iOS Simulator / Android Emulator

### Installation

1. **Clone or create the project**
   ```bash
   flutter create quiz_app
   cd quiz_app
   ```

2. **Replace the lib folder** with the provided code files

3. **Install dependencies**
   ```bash
   flutter pub get
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

## 🎮 How to Use

1. **Select a Subject** - Choose from 6 available subjects on the home screen
2. **Start Quiz** - Tap the "Start Quiz" button
3. **Answer Questions** - Select your answer within 30 seconds
4. **Progress Through** - Tap "Next Question" to proceed (cannot go back!)
5. **View Results** - See your score, grade, and performance message
6. **Review Answers** - Check correct answers with explanations
7. **Track Progress** - View your ranking on the leaderboard

## 🌐 API Integration

The app uses **The Trivia API** (https://the-trivia-api.com) for real quiz questions:

### API Endpoint
```
GET https://the-trivia-api.com/v2/questions
```

### Query Parameters
- `limit` - Number of questions (default: 10)
- `categories` - Filter by category (e.g., science, geography, history)

### Response Format
```json
{
  "category": "science",
  "id": "6243350ecfaae40c12961481",
  "correctAnswer": "A Doe",
  "incorrectAnswers": ["A Jenny", "A Soar", "A Vixen"],
  "question": {
    "text": "What is a female rabbit known as?"
  },
  "difficulty": "hard",
  "tags": ["names", "animals", "science"]
}
```

### Available Categories
| App Subject | API Category |
|-------------|--------------|
| Science | science |
| Geography | geography |
| History | history |
| Music | music |
| Food & Drink | food_and_drink |
| Film & TV | film_and_tv |
| Sport & Leisure | sport_and_leisure |
| Arts & Literature | arts_and_literature |
| Society & Culture | society_and_culture |
| General | general_knowledge |

### Fallback
If the API is unavailable, the app falls back to locally stored sample questions.

## 🎨 Theme Customization

### Color Palette
```dart
// Primary Colors
primaryColor: Color(0xFF6C63FF)    // Purple
secondaryColor: Color(0xFF00D9A5)  // Green
accentColor: Color(0xFFFF6B6B)     // Red
warningColor: Color(0xFFFFBE0B)    // Yellow

// Light Theme
lightBackground: Color(0xFFF8F9FE)
lightSurface: Colors.white
lightText: Color(0xFF1A1D26)

// Dark Theme
darkBackground: Color(0xFF0D0D1A)
darkSurface: Color(0xFF1A1D2E)
darkText: Color(0xFFF8F9FE)
```

### Fonts Used
- **Space Grotesk** - Headlines and numbers
- **Poppins** - Body text and UI elements

## 📊 Scoring System

- **Points per correct answer**: 20 points
- **Grade Calculation**:
   - A+ : 90-100%
   - A  : 80-89%
   - B  : 70-79%
   - C  : 60-69%
   - D  : 50-59%
   - F  : Below 50%

## 🔒 State Management

The app uses **Provider** for state management:

### QuizProvider
Manages:
- Current quiz state (initial, loading, ready, inProgress, finished)
- Selected subject
- Questions and current question index
- Timer countdown
- Selected answers
- Quiz results and history
- Leaderboard data

### ThemeProvider
Manages:
- Current theme mode (light/dark/system)
- Theme persistence

## 📝 Adding New Questions

To add more questions, edit the static lists in `lib/models/question.dart`:

```dart
static final List<Question> _scienceQuestions = [
  Question(
    id: 1,
    subject: 'Science',
    question: 'Your question here?',
    options: ['Option A', 'Option B', 'Option C', 'Option D'],
    correctAnswerIndex: 0, // Index of correct option (0-3)
    explanation: 'Explanation for the correct answer.',
  ),
  // Add more questions...
];
```

## 🔄 Future Enhancements

- [ ] Firebase integration for real backend
- [ ] User authentication
- [ ] More subjects and questions
- [ ] Difficulty levels
- [ ] Multiplayer mode
- [ ] Push notifications for daily challenges
- [ ] Achievement system
- [ ] Social sharing

## 📄 License

This project is for educational purposes.

## 👨‍💻 Author

Created with Flutter and ❤️

---

**Happy Quizzing! 🎯**
