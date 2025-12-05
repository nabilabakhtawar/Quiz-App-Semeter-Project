import 'package:flutter/material.dart';
import '../utils/constants.dart';

class OptionButton extends StatelessWidget {
  final String option;
  final String label;
  final bool isSelected;
  final bool showResult;
  final bool isCorrect;
  final VoidCallback onTap;

  const OptionButton({
    Key? key,
    required this.option,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.showResult = false,
    this.isCorrect = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Color? backgroundColor;
    Color? borderColor;
    Color? textColor;

    if (showResult) {
      if (isCorrect) {
        backgroundColor = AppConstants.correctAnswerColor.withOpacity(0.2);
        borderColor = AppConstants.correctAnswerColor;
        textColor = AppConstants.correctAnswerColor;
      } else if (isSelected && !isCorrect) {
        backgroundColor = AppConstants.wrongAnswerColor.withOpacity(0.2);
        borderColor = AppConstants.wrongAnswerColor;
        textColor = AppConstants.wrongAnswerColor;
      }
    } else if (isSelected) {
      backgroundColor = Theme.of(context).colorScheme.primaryContainer;
      borderColor = Theme.of(context).colorScheme.primary;
      textColor = Theme.of(context).colorScheme.onPrimaryContainer;
    }

    return InkWell(
      onTap: showResult ? null : onTap,
      borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        decoration: BoxDecoration(
          color: backgroundColor,
          border: Border.all(
            color: borderColor ??
                Theme.of(context).colorScheme.outline.withOpacity(0.5),
            width: 2,
          ),
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: borderColor?.withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(
                  color: borderColor ?? Colors.grey,
                  width: 2,
                ),
              ),
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppConstants.paddingMedium),
            Expanded(
              child: Text(
                option,
                style: TextStyle(
                  fontSize: 16,
                  color: textColor,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
            if (showResult && isCorrect)
              const Icon(
                Icons.check_circle,
                color: AppConstants.correctAnswerColor,
              ),
            if (showResult && isSelected && !isCorrect)
              const Icon(
                Icons.cancel,
                color: AppConstants.wrongAnswerColor,
              ),
          ],
        ),
      ),
    );
  }
}
