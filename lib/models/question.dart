import 'dart:math';

class Question {
  final String id;
  final String category;
  final String question;
  final List<String> options;
  final int correctAnswerIndex;
  final String correctAnswer;
  final String difficulty;
  final String explanation;
  final List<String> tags;

  Question({
    required this.id,
    required this.category,
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
    required this.correctAnswer,
    this.difficulty = 'medium',
    this.explanation = '',
    this.tags = const [],
  });

  // Parse from The Trivia API format
  factory Question.fromTriviaApi(Map<String, dynamic> json) {
    final correctAnswer = json['correctAnswer'] as String;
    final incorrectAnswers = List<String>.from(json['incorrectAnswers'] ?? []);

    // Combine and shuffle options
    final allOptions = [...incorrectAnswers, correctAnswer];
    allOptions.shuffle(Random());

    // Find the index of correct answer after shuffling
    final correctIndex = allOptions.indexOf(correctAnswer);

    // Get question text
    final questionData = json['question'];
    String questionText;
    if (questionData is Map) {
      questionText = questionData['text'] ?? 'Unknown Question';
    } else if (questionData is String) {
      questionText = questionData;
    } else {
      questionText = 'Unknown Question';
    }

    // Format category name
    final rawCategory = json['category'] as String? ?? 'general_knowledge';
    final formattedCategory = _formatCategory(rawCategory);

    return Question(
      id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      category: formattedCategory,
      question: questionText,
      options: allOptions,
      correctAnswerIndex: correctIndex,
      correctAnswer: correctAnswer,
      difficulty: json['difficulty'] ?? 'medium',
      explanation: 'The correct answer is: $correctAnswer',
      tags: List<String>.from(json['tags'] ?? []),
    );
  }

  // Format category string for display
  static String _formatCategory(String category) {
    return category
        .split('_')
        .map((word) => word.isNotEmpty
        ? '${word[0].toUpperCase()}${word.substring(1)}'
        : '')
        .join(' ');
  }

  // Legacy JSON parser (for backward compatibility)
  factory Question.fromJson(Map<String, dynamic> json, String subject) {
    final body = json['body'] as String? ?? '';
    final options = _parseOptions(body);

    return Question(
      id: (json['id'] ?? 0).toString(),
      category: subject,
      question: json['title'] ?? 'Unknown Question',
      options: options,
      correctAnswerIndex: 0,
      correctAnswer: options.isNotEmpty ? options[0] : '',
      explanation: 'This is the correct answer based on the subject matter.',
    );
  }

  static List<String> _parseOptions(String body) {
    final regex = RegExp(r'[A-D]\)\s*([^A-D\)]+)');
    final matches = regex.allMatches(body);

    if (matches.isNotEmpty) {
      return matches.map((m) => m.group(1)?.trim() ?? '').toList();
    }

    return ['Option A', 'Option B', 'Option C', 'Option D'];
  }

  // Get difficulty color hint
  String get difficultyEmoji {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return '🟢';
      case 'medium':
        return '🟡';
      case 'hard':
        return '🔴';
      default:
        return '⚪';
    }
  }

  // Create sample questions for different subjects (fallback)
  static List<Question> getSampleQuestions(String subject) {
    switch (subject.toLowerCase()) {
      case 'science':
        return _scienceQuestions;
      case 'geography':
        return _geographyQuestions;
      case 'history':
        return _historyQuestions;
      case 'music':
        return _musicQuestions;
      case 'food & drink':
        return _foodQuestions;
      case 'film & tv':
        return _filmQuestions;
      default:
        return _generalQuestions;
    }
  }

  static final List<Question> _scienceQuestions = [
    Question(
      id: '1',
      category: 'Science',
      question: 'What is the chemical symbol for gold?',
      options: ['Au', 'Ag', 'Fe', 'Cu'],
      correctAnswerIndex: 0,
      correctAnswer: 'Au',
      difficulty: 'easy',
      explanation: 'Au comes from the Latin word "aurum" meaning gold.',
    ),
    Question(
      id: '2',
      category: 'Science',
      question: 'What planet is known as the Red Planet?',
      options: ['Mars', 'Venus', 'Jupiter', 'Saturn'],
      correctAnswerIndex: 0,
      correctAnswer: 'Mars',
      difficulty: 'easy',
      explanation: 'Mars appears red due to iron oxide (rust) on its surface.',
    ),
    Question(
      id: '3',
      category: 'Science',
      question: 'What is the powerhouse of the cell?',
      options: ['Mitochondria', 'Nucleus', 'Ribosome', 'Golgi Body'],
      correctAnswerIndex: 0,
      correctAnswer: 'Mitochondria',
      difficulty: 'medium',
      explanation: 'Mitochondria produce ATP, the energy currency of cells.',
    ),
    Question(
      id: '4',
      category: 'Science',
      question: 'What is the speed of light in vacuum?',
      options: ['299,792 km/s', '150,000 km/s', '500,000 km/s', '100,000 km/s'],
      correctAnswerIndex: 0,
      correctAnswer: '299,792 km/s',
      difficulty: 'hard',
      explanation: 'Light travels at approximately 299,792 kilometers per second.',
    ),
    Question(
      id: '5',
      category: 'Science',
      question: 'Which gas do plants absorb from the atmosphere?',
      options: ['Carbon Dioxide', 'Oxygen', 'Nitrogen', 'Hydrogen'],
      correctAnswerIndex: 0,
      correctAnswer: 'Carbon Dioxide',
      difficulty: 'easy',
      explanation: 'Plants use CO2 in photosynthesis to produce glucose.',
    ),
  ];

  static final List<Question> _geographyQuestions = [
    Question(
      id: '1',
      category: 'Geography',
      question: 'What is the largest ocean on Earth?',
      options: ['Pacific Ocean', 'Atlantic Ocean', 'Indian Ocean', 'Arctic Ocean'],
      correctAnswerIndex: 0,
      correctAnswer: 'Pacific Ocean',
      difficulty: 'easy',
      explanation: 'The Pacific Ocean covers about 63 million square miles.',
    ),
    Question(
      id: '2',
      category: 'Geography',
      question: 'What is the capital of Japan?',
      options: ['Tokyo', 'Osaka', 'Kyoto', 'Nagoya'],
      correctAnswerIndex: 0,
      correctAnswer: 'Tokyo',
      difficulty: 'easy',
      explanation: 'Tokyo has been Japan\'s capital since 1868.',
    ),
    Question(
      id: '3',
      category: 'Geography',
      question: 'What is the largest island in the Caribbean?',
      options: ['Cuba', 'Jamaica', 'Haiti', 'Dominican Republic'],
      correctAnswerIndex: 0,
      correctAnswer: 'Cuba',
      difficulty: 'medium',
      explanation: 'Cuba is the largest Caribbean island at about 110,860 km².',
    ),
    Question(
      id: '4',
      category: 'Geography',
      question: 'What is the smallest country in the world?',
      options: ['Vatican City', 'Monaco', 'San Marino', 'Liechtenstein'],
      correctAnswerIndex: 0,
      correctAnswer: 'Vatican City',
      difficulty: 'medium',
      explanation: 'Vatican City is only about 0.44 sq km.',
    ),
    Question(
      id: '5',
      category: 'Geography',
      question: 'In which country would you find the UNESCO World Heritage site of Delphi?',
      options: ['Greece', 'Jordan', 'Turkey', 'Belgium'],
      correctAnswerIndex: 0,
      correctAnswer: 'Greece',
      difficulty: 'medium',
      explanation: 'Delphi was an ancient Greek sanctuary dedicated to Apollo.',
    ),
  ];

  static final List<Question> _historyQuestions = [
    Question(
      id: '1',
      category: 'History',
      question: 'In which year did World War II end?',
      options: ['1945', '1944', '1946', '1943'],
      correctAnswerIndex: 0,
      correctAnswer: '1945',
      difficulty: 'easy',
      explanation: 'WWII ended in 1945 with the surrender of Japan.',
    ),
    Question(
      id: '2',
      category: 'History',
      question: 'Who was the first President of the United States?',
      options: ['George Washington', 'Thomas Jefferson', 'John Adams', 'Benjamin Franklin'],
      correctAnswerIndex: 0,
      correctAnswer: 'George Washington',
      difficulty: 'easy',
      explanation: 'George Washington served as the first US President from 1789-1797.',
    ),
    Question(
      id: '3',
      category: 'History',
      question: 'Which empire built the Colosseum in Rome?',
      options: ['Roman Empire', 'Greek Empire', 'Byzantine Empire', 'Ottoman Empire'],
      correctAnswerIndex: 0,
      correctAnswer: 'Roman Empire',
      difficulty: 'easy',
      explanation: 'The Colosseum was built under the Roman emperors Vespasian and Titus.',
    ),
    Question(
      id: '4',
      category: 'History',
      question: 'When was the Declaration of Independence signed?',
      options: ['1776', '1775', '1777', '1780'],
      correctAnswerIndex: 0,
      correctAnswer: '1776',
      difficulty: 'medium',
      explanation: 'The Declaration was signed on July 4, 1776.',
    ),
    Question(
      id: '5',
      category: 'History',
      question: 'Who discovered America in 1492?',
      options: ['Christopher Columbus', 'Amerigo Vespucci', 'Ferdinand Magellan', 'Vasco da Gama'],
      correctAnswerIndex: 0,
      correctAnswer: 'Christopher Columbus',
      difficulty: 'easy',
      explanation: 'Columbus reached the Americas in 1492 while seeking a route to Asia.',
    ),
  ];

  static final List<Question> _musicQuestions = [
    Question(
      id: '1',
      category: 'Music',
      question: 'Which band includes \'will.i.am\'?',
      options: ['Black Eyed Peas', 'MercyMe', 'Three 6 Mafia', 'The Velvet Underground'],
      correctAnswerIndex: 0,
      correctAnswer: 'Black Eyed Peas',
      difficulty: 'easy',
      explanation: 'will.i.am is a founding member of the Black Eyed Peas.',
    ),
    Question(
      id: '2',
      category: 'Music',
      question: 'Who is known as the "King of Pop"?',
      options: ['Michael Jackson', 'Elvis Presley', 'Prince', 'Freddie Mercury'],
      correctAnswerIndex: 0,
      correctAnswer: 'Michael Jackson',
      difficulty: 'easy',
      explanation: 'Michael Jackson earned this title for his contributions to music and dance.',
    ),
    Question(
      id: '3',
      category: 'Music',
      question: 'Which instrument has 88 keys?',
      options: ['Piano', 'Guitar', 'Violin', 'Flute'],
      correctAnswerIndex: 0,
      correctAnswer: 'Piano',
      difficulty: 'easy',
      explanation: 'A standard piano has 88 keys (52 white and 36 black).',
    ),
    Question(
      id: '4',
      category: 'Music',
      question: 'What band was Freddie Mercury the lead singer of?',
      options: ['Queen', 'The Beatles', 'Led Zeppelin', 'Pink Floyd'],
      correctAnswerIndex: 0,
      correctAnswer: 'Queen',
      difficulty: 'easy',
      explanation: 'Freddie Mercury was the legendary frontman of Queen.',
    ),
    Question(
      id: '5',
      category: 'Music',
      question: 'Which country is K-Pop originally from?',
      options: ['South Korea', 'Japan', 'China', 'Thailand'],
      correctAnswerIndex: 0,
      correctAnswer: 'South Korea',
      difficulty: 'easy',
      explanation: 'K-Pop (Korean Pop) originated in South Korea.',
    ),
  ];

  static final List<Question> _foodQuestions = [
    Question(
      id: '1',
      category: 'Food & Drink',
      question: 'Which Is The Main Ingredient Of Guacamole?',
      options: ['Avocado', 'Cucumber', 'Tomato', 'Mango'],
      correctAnswerIndex: 0,
      correctAnswer: 'Avocado',
      difficulty: 'easy',
      explanation: 'Guacamole is primarily made from mashed avocados.',
    ),
    Question(
      id: '2',
      category: 'Food & Drink',
      question: 'Which of these fruits is native to Central America?',
      options: ['Papaya', 'Mango', 'Kiwi', 'Banana'],
      correctAnswerIndex: 0,
      correctAnswer: 'Papaya',
      difficulty: 'hard',
      explanation: 'Papaya is native to Central America and southern Mexico.',
    ),
    Question(
      id: '3',
      category: 'Food & Drink',
      question: 'Where in the world would you most expect to be served Paella?',
      options: ['Spain', 'Denmark', 'Cambodia', 'Costa Rica'],
      correctAnswerIndex: 0,
      correctAnswer: 'Spain',
      difficulty: 'easy',
      explanation: 'Paella is a traditional Spanish rice dish from Valencia.',
    ),
    Question(
      id: '4',
      category: 'Food & Drink',
      question: 'What is sushi traditionally wrapped in?',
      options: ['Seaweed', 'Rice Paper', 'Lettuce', 'Banana Leaf'],
      correctAnswerIndex: 0,
      correctAnswer: 'Seaweed',
      difficulty: 'easy',
      explanation: 'Sushi is commonly wrapped in nori (dried seaweed).',
    ),
    Question(
      id: '5',
      category: 'Food & Drink',
      question: 'What country is the origin of the croissant?',
      options: ['Austria', 'France', 'Italy', 'Belgium'],
      correctAnswerIndex: 0,
      correctAnswer: 'Austria',
      difficulty: 'hard',
      explanation: 'The croissant originated in Austria as the kipferl.',
    ),
  ];

  static final List<Question> _filmQuestions = [
    Question(
      id: '1',
      category: 'Film & TV',
      question: 'Who directed the movie "Titanic"?',
      options: ['James Cameron', 'Steven Spielberg', 'Christopher Nolan', 'Martin Scorsese'],
      correctAnswerIndex: 0,
      correctAnswer: 'James Cameron',
      difficulty: 'medium',
      explanation: 'James Cameron directed Titanic, released in 1997.',
    ),
    Question(
      id: '2',
      category: 'Film & TV',
      question: 'What is the highest-grossing film of all time?',
      options: ['Avatar', 'Avengers: Endgame', 'Titanic', 'Star Wars: The Force Awakens'],
      correctAnswerIndex: 0,
      correctAnswer: 'Avatar',
      difficulty: 'medium',
      explanation: 'Avatar (2009) is the highest-grossing film worldwide.',
    ),
    Question(
      id: '3',
      category: 'Film & TV',
      question: 'Which TV series features a character named Walter White?',
      options: ['Breaking Bad', 'The Wire', 'Dexter', 'House'],
      correctAnswerIndex: 0,
      correctAnswer: 'Breaking Bad',
      difficulty: 'easy',
      explanation: 'Walter White is the main protagonist of Breaking Bad.',
    ),
    Question(
      id: '4',
      category: 'Film & TV',
      question: 'What year was the first Star Wars movie released?',
      options: ['1977', '1980', '1975', '1983'],
      correctAnswerIndex: 0,
      correctAnswer: '1977',
      difficulty: 'medium',
      explanation: 'Star Wars: A New Hope was released on May 25, 1977.',
    ),
    Question(
      id: '5',
      category: 'Film & TV',
      question: 'Which actor played Iron Man in the Marvel Cinematic Universe?',
      options: ['Robert Downey Jr.', 'Chris Evans', 'Chris Hemsworth', 'Mark Ruffalo'],
      correctAnswerIndex: 0,
      correctAnswer: 'Robert Downey Jr.',
      difficulty: 'easy',
      explanation: 'Robert Downey Jr. played Tony Stark/Iron Man from 2008-2019.',
    ),
  ];

  static final List<Question> _generalQuestions = [
    Question(
      id: '1',
      category: 'General',
      question: 'How many continents are there on Earth?',
      options: ['7', '6', '5', '8'],
      correctAnswerIndex: 0,
      correctAnswer: '7',
      difficulty: 'easy',
      explanation: 'The 7 continents are: Africa, Antarctica, Asia, Australia, Europe, North America, and South America.',
    ),
    Question(
      id: '2',
      category: 'General',
      question: 'What is the largest mammal in the world?',
      options: ['Blue Whale', 'Elephant', 'Giraffe', 'Hippopotamus'],
      correctAnswerIndex: 0,
      correctAnswer: 'Blue Whale',
      difficulty: 'easy',
      explanation: 'Blue whales can grow up to 100 feet long.',
    ),
    Question(
      id: '3',
      category: 'General',
      question: 'How many days are in a leap year?',
      options: ['366', '365', '364', '367'],
      correctAnswerIndex: 0,
      correctAnswer: '366',
      difficulty: 'easy',
      explanation: 'Leap years have an extra day in February.',
    ),
    Question(
      id: '4',
      category: 'General',
      question: 'What is the hardest natural substance on Earth?',
      options: ['Diamond', 'Gold', 'Iron', 'Platinum'],
      correctAnswerIndex: 0,
      correctAnswer: 'Diamond',
      difficulty: 'easy',
      explanation: 'Diamond ranks 10 on the Mohs hardness scale.',
    ),
    Question(
      id: '5',
      category: 'General',
      question: 'What is a female rabbit known as?',
      options: ['A Doe', 'A Jenny', 'A Soar', 'A Vixen'],
      correctAnswerIndex: 0,
      correctAnswer: 'A Doe',
      difficulty: 'hard',
      explanation: 'Female rabbits are called does, males are called bucks.',
    ),
  ];
}
