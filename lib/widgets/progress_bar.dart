import 'package:flutter/material.dart';

class QuizProgressBar extends StatelessWidget {
  final double progress;
  final Color? color;

  const QuizProgressBar({
    Key? key,
    required this.progress,
    this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        LinearProgressIndicator(
          value: progress,
          backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
          color: color ?? Theme.of(context).colorScheme.primary,
          minHeight: 8,
        ),
        const SizedBox(height: 8),
        Text(
          '${(progress * 100).toInt()}% Complete',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
