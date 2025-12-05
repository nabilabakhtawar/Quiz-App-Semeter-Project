class User {
  final int id;
  final String name;
  final String username;
  final String email;
  final int totalScore;
  final int quizzesTaken;
  final String avatarUrl;

  User({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    this.totalScore = 0,
    this.quizzesTaken = 0,
    this.avatarUrl = '',
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Unknown',
      username: json['username'] ?? 'user',
      email: json['email'] ?? 'user@example.com',
      totalScore: json['totalScore'] ?? (json['id'] ?? 1) * 100, // Fake score
      quizzesTaken: json['quizzesTaken'] ?? (json['id'] ?? 1) * 5, // Fake quizzes
      avatarUrl: json['avatarUrl'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'username': username,
      'email': email,
      'totalScore': totalScore,
      'quizzesTaken': quizzesTaken,
      'avatarUrl': avatarUrl,
    };
  }

  double get averageScore => quizzesTaken > 0 ? totalScore / quizzesTaken : 0;

  String get rank {
    if (totalScore >= 1000) return 'Master';
    if (totalScore >= 500) return 'Expert';
    if (totalScore >= 250) return 'Advanced';
    if (totalScore >= 100) return 'Intermediate';
    return 'Beginner';
  }

  // Sample users for leaderboard
  static List<User> getSampleLeaderboard() {
    return [
      User(
        id: 1,
        name: 'Alex Champion',
        username: 'alexchamp',
        email: 'alex@quiz.com',
        totalScore: 2850,
        quizzesTaken: 45,
      ),
      User(
        id: 2,
        name: 'Sarah Brainiac',
        username: 'sarahb',
        email: 'sarah@quiz.com',
        totalScore: 2650,
        quizzesTaken: 42,
      )
      User(
        id: 3,
        name: 'Mike Genius',
        username: 'mikegenius',
        email: 'mike@quiz.com',
        totalScore: 2400,
        quizzesTaken: 38,
      ),
      User(
        id: 4,
        name: 'Emma Scholar',
        username: 'emmaschlr',
        email: 'emma@quiz.com',
        totalScore: 2200,
        quizzesTaken: 35,
      ),
      User(
        id: 5,
        name: 'David Pro',
        username: 'davidpro',
        email: 'david@quiz.com',
        totalScore: 2000,
        quizzesTaken: 32,
      ),
      User(
        id: 6,
        name: 'Lisa Smart',
        username: 'lisasmart',
        email: 'lisa@quiz.com',
        totalScore: 1850,
        quizzesTaken: 30,
      ),
      User(
        id: 7,
        name: 'James Quick',
        username: 'jamesq',
        email: 'james@quiz.com',
        totalScore: 1700,
        quizzesTaken: 28,
      ),
      User(
        id: 8,
        name: 'Anna Star',
        username: 'annastar',
        email: 'anna@quiz.com',
        totalScore: 1550,
        quizzesTaken: 25,
      ),
      User(
        id: 9,
        name: 'Tom Elite',
        username: 'tomelite',
        email: 'tom@quiz.com',
        totalScore: 1400,
        quizzesTaken: 23,
      ),
      User(
        id: 10,
        name: 'You',
        username: 'player',
        email: 'player@quiz.com',
        totalScore: 0,
        quizzesTaken: 0,
      ),
    ];
  }
}
