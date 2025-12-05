import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../providers/quiz_provider.dart';
import '../config/theme.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<QuizProvider>(context, listen: false).loadLeaderboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    final quizProvider = Provider.of<QuizProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final leaderboard = quizProvider.leaderboard;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withOpacity(0.1)
                            : Colors.grey.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.arrow_back_rounded,
                        color: isDark ? Colors.white : AppTheme.lightText,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    'Leaderboard',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppTheme.lightText,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => quizProvider.loadLeaderboard(),
                    icon: Icon(
                      Icons.refresh_rounded,
                      color: isDark ? Colors.white : AppTheme.lightText,
                    ),
                  ),
                ],
              ),
            ),

            // Top 3 Podium
            if (leaderboard.length >= 3)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryColor.withOpacity(0.1),
                      isDark ? AppTheme.darkBackground : AppTheme.lightBackground,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // 2nd Place
                    _buildPodiumItem(
                      leaderboard[1],
                      2,
                      const Color(0xFFC0C0C0),
                      100,
                      isDark,
                    ).animate().fadeIn(duration: 400.ms, delay: 200.ms).slideY(begin: 0.2),

                    const SizedBox(width: 16),

                    // 1st Place
                    _buildPodiumItem(
                      leaderboard[0],
                      1,
                      const Color(0xFFFFD700),
                      130,
                      isDark,
                    ).animate().fadeIn(duration: 400.ms, delay: 100.ms).slideY(begin: 0.2),

                    const SizedBox(width: 16),

                    // 3rd Place
                    _buildPodiumItem(
                      leaderboard[2],
                      3,
                      const Color(0xFFCD7F32),
                      80,
                      isDark,
                    ).animate().fadeIn(duration: 400.ms, delay: 300.ms).slideY(begin: 0.2),
                  ],
                ),
              ),

            // Rest of Leaderboard
            Expanded(
              child: Container(
                margin: const EdgeInsets.only(top: 20),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ListView.builder(
                  itemCount: leaderboard.length > 3 ? leaderboard.length - 3 : 0,
                  itemBuilder: (context, index) {
                    final user = leaderboard[index + 3];
                    final rank = index + 4;
                    final isYou = user.username == 'player';

                    return _buildLeaderboardItem(
                      user,
                      rank,
                      isDark,
                      isYou,
                    ).animate().fadeIn(
                      duration: 400.ms,
                      delay: (400 + index * 50).ms,
                    ).slideX(begin: 0.1);
                  },
                ),
              ),
            ),

            // Your Stats Banner
            Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your Stats',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                      Text(
                        '${quizProvider.totalScore} Points',
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Quizzes',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                      Text(
                        '${quizProvider.quizzesTaken}',
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms, delay: 600.ms).slideY(begin: 0.2),
          ],
        ),
      ),
    );
  }

  Widget _buildPodiumItem(
      user,
      int rank,
      Color medalColor,
      double height,
      bool isDark,
      ) {
    final isYou = user.username == 'player';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Avatar
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: rank == 1 ? 80 : 65,
              height: rank == 1 ? 80 : 65,
              decoration: BoxDecoration(
                color: isYou ? AppTheme.primaryColor : medalColor.withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(
                  color: medalColor,
                  width: 3,
                ),
              ),
              child: Center(
                child: Text(
                  user.name.substring(0, 1).toUpperCase(),
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: rank == 1 ? 32 : 26,
                    fontWeight: FontWeight.bold,
                    color: isYou ? Colors.white : (isDark ? Colors.white : AppTheme.lightText),
                  ),
                ),
              ),
            ),
            if (rank == 1)
              Positioned(
                top: -5,
                child: Icon(
                  Icons.workspace_premium_rounded,
                  color: medalColor,
                  size: 28,
                ),
              ),
          ],
        ),

        const SizedBox(height: 8),

        // Name
        SizedBox(
          width: 80,
          child: Text(
            isYou ? 'You' : user.name.split(' ').first,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isYou ? AppTheme.primaryColor : (isDark ? Colors.white : AppTheme.lightText),
            ),
          ),
        ),

        // Score
        Text(
          '${user.totalScore}',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: medalColor,
          ),
        ),

        const SizedBox(height: 8),

        // Podium
        Container(
          width: 70,
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                medalColor,
                medalColor.withOpacity(0.7),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(8),
              topRight: Radius.circular(8),
            ),
          ),
          child: Center(
            child: Text(
              '$rank',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLeaderboardItem(
      user,
      int rank,
      bool isDark,
      bool isYou,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isYou
            ? AppTheme.primaryColor.withOpacity(0.1)
            : (isDark ? AppTheme.darkSurface : Colors.white),
        borderRadius: BorderRadius.circular(16),
        border: isYou
            ? Border.all(color: AppTheme.primaryColor.withOpacity(0.3), width: 2)
            : null,
        boxShadow: isDark || isYou
            ? null
            : [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Rank
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isYou
                  ? AppTheme.primaryColor
                  : (isDark ? Colors.white.withOpacity(0.1) : Colors.grey.withOpacity(0.1)),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                '$rank',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isYou
                      ? Colors.white
                      : (isDark ? Colors.white : AppTheme.lightText),
                ),
              ),
            ),
          ),

          const SizedBox(width: 16),

          // Avatar
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isYou
                  ? AppTheme.primaryColor
                  : AppTheme.secondaryColor.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                user.name.substring(0, 1).toUpperCase(),
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isYou ? Colors.white : AppTheme.secondaryColor,
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Name & Username
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isYou ? 'You' : user.name,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: isYou
                        ? AppTheme.primaryColor
                        : (isDark ? Colors.white : AppTheme.lightText),
                  ),
                ),
                Text(
                  '@${user.username}',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),

          // Score
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${user.totalScore}',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isYou
                      ? AppTheme.primaryColor
                      : (isDark ? Colors.white : AppTheme.lightText),
                ),
              ),
              Text(
                'points',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
