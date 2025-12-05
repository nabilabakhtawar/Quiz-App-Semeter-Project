import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

import '../providers/quiz_provider.dart';
import '../config/theme.dart';
import '../widgets/question_card.dart';
import '../widgets/option_tile.dart';
import 'results_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> with TickerProviderStateMixin {
  bool _showCountdown = true;
  int _countdown = 3;
  late AnimationController _countdownController;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  void _startCountdown() {
    _countdownController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );

    Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 1) {
        setState(() => _countdown--);
        _countdownController.reset();
        _countdownController.forward();
      } else {
        timer.cancel();
        setState(() => _showCountdown = false);

        final quizProvider = Provider.of<QuizProvider>(context, listen: false);
        quizProvider.beginQuiz();
      }
    });
  }

  @override
  void dispose() {
    _countdownController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quizProvider = Provider.of<QuizProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subjectColor = quizProvider.getSubjectColor(quizProvider.selectedSubject);

    if (_showCountdown) {
      return _buildCountdownScreen(isDark, subjectColor);
    }

    if (quizProvider.state == QuizState.finished) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const ResultsScreen()),
        );
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final currentQuestion = quizProvider.currentQuestion;
    if (currentQuestion == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Close button
                  GestureDetector(
                    onTap: () => _showQuitDialog(context, quizProvider),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withOpacity(0.1)
                            : Colors.grey.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        color: isDark ? Colors.white : AppTheme.lightText,
                      ),
                    ),
                  ),

                  // Subject Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: subjectColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          quizProvider.getSubjectIcon(quizProvider.selectedSubject),
                          size: 18,
                          color: subjectColor,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          quizProvider.selectedSubject,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            color: subjectColor,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Timer
                  _buildTimer(quizProvider, isDark),
                ],
              ),
            ),

            // Progress
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Question ${quizProvider.currentQuestionIndex + 1}/${quizProvider.questions.length}',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                        ),
                      ),
                      Text(
                        '${(quizProvider.progress * 100).toInt()}%',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: subjectColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearPercentIndicator(
                    lineHeight: 8,
                    percent: quizProvider.progress,
                    backgroundColor: isDark
                        ? Colors.white.withOpacity(0.1)
                        : Colors.grey.withOpacity(0.2),
                    progressColor: subjectColor,
                    barRadius: const Radius.circular(4),
                    padding: EdgeInsets.zero,
                    animation: true,
                    animationDuration: 300,
                  ),
                ],
              ),
            ),

            // Question
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    QuestionCard(
                      question: currentQuestion.question,
                      questionNumber: quizProvider.currentQuestionIndex + 1,
                      isDark: isDark,
                    ).animate().fadeIn(duration: 300.ms).slideX(begin: 0.1),

                    const SizedBox(height: 24),

                    // Options
                    ...List.generate(
                      currentQuestion.options.length,
                          (index) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: OptionTile(
                          option: currentQuestion.options[index],
                          index: index,
                          isSelected: quizProvider.selectedAnswer == index,
                          isDark: isDark,
                          color: subjectColor,
                          onTap: () => quizProvider.selectAnswer(index),
                        ).animate().fadeIn(
                          duration: 300.ms,
                          delay: (100 + index * 50).ms,
                        ).slideX(begin: 0.1),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Next Button
            Padding(
              padding: const EdgeInsets.all(20),
              child: GestureDetector(
                onTap: quizProvider.selectedAnswer != null
                    ? () {
                  if (quizProvider.isLastQuestion) {
                    quizProvider.finishQuiz();
                  } else {
                    quizProvider.nextQuestion();
                  }
                }
                    : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  decoration: BoxDecoration(
                    gradient: quizProvider.selectedAnswer != null
                        ? LinearGradient(
                      colors: [subjectColor, subjectColor.withOpacity(0.8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                        : null,
                    color: quizProvider.selectedAnswer == null
                        ? (isDark ? Colors.white.withOpacity(0.1) : Colors.grey.withOpacity(0.3))
                        : null,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: quizProvider.selectedAnswer != null
                        ? [
                      BoxShadow(
                        color: subjectColor.withOpacity(0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ]
                        : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        quizProvider.isLastQuestion ? 'Finish Quiz' : 'Next Question',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: quizProvider.selectedAnswer != null
                              ? Colors.white
                              : (isDark ? Colors.white.withOpacity(0.5) : Colors.grey),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        quizProvider.isLastQuestion
                            ? Icons.check_rounded
                            : Icons.arrow_forward_rounded,
                        color: quizProvider.selectedAnswer != null
                            ? Colors.white
                            : (isDark ? Colors.white.withOpacity(0.5) : Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCountdownScreen(bool isDark, Color subjectColor) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              subjectColor,
              subjectColor.withOpacity(0.8),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Get Ready!',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ).animate().fadeIn(duration: 400.ms),
                const SizedBox(height: 40),
                Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '$_countdown',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 72,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ).animate(
                  onPlay: (controller) => controller.repeat(),
                ).scale(
                  duration: 1000.ms,
                  begin: const Offset(0.8, 0.8),
                  end: const Offset(1.0, 1.0),
                ),
                const SizedBox(height: 40),
                Text(
                  'Starting quiz in $_countdown...',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ).animate().fadeIn(duration: 400.ms, delay: 200.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimer(QuizProvider quizProvider, bool isDark) {
    final percentage = quizProvider.remainingTime / 30;
    Color timerColor = AppTheme.secondaryColor;

    if (quizProvider.remainingTime <= 10) {
      timerColor = AppTheme.warningColor;
    }
    if (quizProvider.remainingTime <= 5) {
      timerColor = AppTheme.accentColor;
    }

    return CircularPercentIndicator(
      radius: 28,
      lineWidth: 4,
      percent: percentage.clamp(0.0, 1.0),
      center: Text(
        '${quizProvider.remainingTime}',
        style: GoogleFonts.spaceGrotesk(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: timerColor,
        ),
      ),
      progressColor: timerColor,
      backgroundColor: isDark
          ? Colors.white.withOpacity(0.1)
          : Colors.grey.withOpacity(0.2),
      circularStrokeCap: CircularStrokeCap.round,
    );
  }

  void _showQuitDialog(BuildContext context, QuizProvider quizProvider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppTheme.darkSurface : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          'Quit Quiz?',
          style: GoogleFonts.spaceGrotesk(
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : AppTheme.lightText,
          ),
        ),
        content: Text(
          'Your progress will be lost. Are you sure you want to quit?',
          style: GoogleFonts.poppins(
            color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
              quizProvider.resetQuiz();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Quit',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
