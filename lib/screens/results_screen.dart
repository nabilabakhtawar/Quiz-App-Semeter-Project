import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

import '../providers/quiz_provider.dart';
import '../config/theme.dart';
import 'home_screen.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  bool _showAnswers = false;

  @override
  Widget build(BuildContext context) {
    final quizProvider = Provider.of<QuizProvider>(context);
    final result = quizProvider.lastResult;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subjectColor = quizProvider.getSubjectColor(quizProvider.selectedSubject);

    if (result == null) {
      return const Scaffold(
        body: Center(child: Text('No results available')),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: _showAnswers
            ? _buildAnswersReview(context, quizProvider, result, isDark, subjectColor)
            : _buildResultsSummary(context, quizProvider, result, isDark, subjectColor),
      ),
    );
  }

  Widget _buildResultsSummary(
      BuildContext context,
      QuizProvider quizProvider,
      result,
      bool isDark,
      Color subjectColor,
      ) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 20),

                // Trophy/Badge Animation
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: result.scorePercentage >= 50
                        ? AppTheme.successGradient
                        : AppTheme.errorGradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (result.scorePercentage >= 50
                            ? AppTheme.secondaryColor
                            : AppTheme.accentColor).withOpacity(0.4),
                        blurRadius: 30,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Icon(
                    result.scorePercentage >= 80
                        ? Icons.emoji_events_rounded
                        : result.scorePercentage >= 50
                        ? Icons.thumb_up_rounded
                        : Icons.sentiment_dissatisfied_rounded,
                    size: 50,
                    color: Colors.white,
                  ),
                ).animate().scale(
                  duration: 600.ms,
                  curve: Curves.elasticOut,
                ),

                const SizedBox(height: 24),

                // Performance Message
                Text(
                  result.performanceMessage,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : AppTheme.lightText,
                  ),
                ).animate().fadeIn(duration: 400.ms, delay: 200.ms),

                const SizedBox(height: 40),

                // Score Circle
                CircularPercentIndicator(
                  radius: 80,
                  lineWidth: 12,
                  percent: result.scorePercentage / 100,
                  center: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${result.scorePercentage.toInt()}%',
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: subjectColor,
                        ),
                      ),
                      Text(
                        'Score',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                        ),
                      ),
                    ],
                  ),
                  progressColor: subjectColor,
                  backgroundColor: isDark
                      ? Colors.white.withOpacity(0.1)
                      : Colors.grey.withOpacity(0.2),
                  circularStrokeCap: CircularStrokeCap.round,
                  animation: true,
                  animationDuration: 1500,
                ).animate().fadeIn(duration: 400.ms, delay: 400.ms),

                const SizedBox(height: 40),

                // Stats Row
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Correct',
                        '${result.correctAnswers}',
                        Icons.check_circle_rounded,
                        AppTheme.secondaryColor,
                        isDark,
                      ).animate().fadeIn(duration: 400.ms, delay: 600.ms).slideX(begin: -0.2),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        'Incorrect',
                        '${result.incorrectAnswers}',
                        Icons.cancel_rounded,
                        AppTheme.accentColor,
                        isDark,
                      ).animate().fadeIn(duration: 400.ms, delay: 700.ms).slideY(begin: 0.2),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        'Grade',
                        result.grade,
                        Icons.grade_rounded,
                        AppTheme.warningColor,
                        isDark,
                      ).animate().fadeIn(duration: 400.ms, delay: 800.ms).slideX(begin: 0.2),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Subject & Time Info
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.darkSurface : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: isDark
                        ? null
                        : [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      _buildInfoRow(
                        'Subject',
                        result.subject,
                        quizProvider.getSubjectIcon(result.subject),
                        subjectColor,
                        isDark,
                      ),
                      const SizedBox(height: 16),
                      _buildInfoRow(
                        'Total Questions',
                        '${result.totalQuestions}',
                        Icons.quiz_rounded,
                        AppTheme.primaryColor,
                        isDark,
                      ),
                      const SizedBox(height: 16),
                      _buildInfoRow(
                        'Points Earned',
                        '+${result.correctAnswers * 20}',
                        Icons.stars_rounded,
                        AppTheme.warningColor,
                        isDark,
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 400.ms, delay: 900.ms),
              ],
            ),
          ),
        ),

        // Action Buttons
        Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _showAnswers = true),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withOpacity(0.1)
                          : subjectColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.visibility_rounded, color: subjectColor),
                        const SizedBox(width: 8),
                        Text(
                          'View Answers',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            color: subjectColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    quizProvider.resetQuiz();
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const HomeScreen()),
                          (route) => false,
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [subjectColor, subjectColor.withOpacity(0.8)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: subjectColor.withOpacity(0.4),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.home_rounded, color: Colors.white),
                        const SizedBox(width: 8),
                        Text(
                          'Home',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ).animate().fadeIn(duration: 400.ms, delay: 1000.ms).slideY(begin: 0.2),
        ),
      ],
    );
  }

  Widget _buildAnswersReview(
      BuildContext context,
      QuizProvider quizProvider,
      result,
      bool isDark,
      Color subjectColor,
      ) {
    return Column(
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => setState(() => _showAnswers = false),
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
                'Review Answers',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppTheme.lightText,
                ),
              ),
            ],
          ),
        ),

        // Answers List
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: result.answerRecords.length,
            itemBuilder: (context, index) {
              final record = result.answerRecords[index];

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.darkSurface : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: record.isCorrect
                        ? AppTheme.secondaryColor.withOpacity(0.3)
                        : AppTheme.accentColor.withOpacity(0.3),
                    width: 2,
                  ),
                  boxShadow: isDark
                      ? null
                      : [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Question Header
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: record.isCorrect
                                ? AppTheme.secondaryColor.withOpacity(0.1)
                                : AppTheme.accentColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            record.isCorrect
                                ? Icons.check_circle_rounded
                                : Icons.cancel_rounded,
                            color: record.isCorrect
                                ? AppTheme.secondaryColor
                                : AppTheme.accentColor,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Question ${index + 1}',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: record.isCorrect
                                ? AppTheme.secondaryColor
                                : AppTheme.accentColor,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Question Text
                    Text(
                      record.question,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.white : AppTheme.lightText,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Your Answer
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: record.isCorrect
                            ? AppTheme.secondaryColor.withOpacity(0.1)
                            : AppTheme.accentColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Text(
                            'Your Answer: ',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              record.selectedAnswer,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: record.isCorrect
                                    ? AppTheme.secondaryColor
                                    : AppTheme.accentColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Correct Answer (if wrong)
                    if (!record.isCorrect) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.secondaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Text(
                              'Correct Answer: ',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                record.correctAnswer,
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.secondaryColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Explanation
                    const SizedBox(height: 12),
                    Text(
                      record.explanation,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                        color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(
                duration: 400.ms,
                delay: (index * 100).ms,
              ).slideX(begin: 0.1);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
      String label,
      String value,
      IconData icon,
      Color color,
      bool isDark,
      ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: isDark
            ? null
            : [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.spaceGrotesk(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : AppTheme.lightText,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
      String label,
      String value,
      IconData icon,
      Color color,
      bool isDark,
      ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 16),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : AppTheme.lightText,
          ),
        ),
      ],
    );
  }
}
