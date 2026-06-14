import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import 'comic_card.dart';
import 'shake_widget.dart';

enum OptionState { idle, correct, wrong }

class QuizOption extends StatelessWidget {
  final String label;
  final String letter;
  final OptionState optionState;
  final VoidCallback onTap;

  const QuizOption({
    super.key,
    required this.label,
    required this.letter,
    required this.optionState,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isWrong = optionState == OptionState.wrong;
    final isCorrect = optionState == OptionState.correct;

    final bg = isCorrect
        ? const Color(0xFFEDF9F0)
        : isWrong
            ? const Color(0xFFFFF0F0)
            : AppColors.cardCream;

    final borderColor = isCorrect
        ? AppColors.green
        : isWrong
            ? AppColors.red
            : AppColors.border;

    final shadowColor = isCorrect
        ? AppColors.green
        : isWrong
            ? AppColors.red
            : AppColors.ink;

    return ShakeWidget(
      shake: isWrong,
      child: GestureDetector(
        onTap: () {
          if (isCorrect) return;
          HapticFeedback.mediumImpact();
          onTap();
        },
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 5),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: shadowColor,
                offset: const Offset(3, 3),
                blurRadius: 0,
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              // Letter badge
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: isCorrect
                      ? AppColors.green
                      : isWrong
                          ? AppColors.red
                          : AppColors.cream,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: borderColor, width: 2),
                ),
                child: Center(
                  child: Text(
                    isCorrect ? '✓' : isWrong ? '✗' : letter,
                    style: TextStyle(
                      fontFamily: 'Bangers',
                      fontSize: 14,
                      color: (isCorrect || isWrong) ? Colors.white : AppColors.ink,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: isCorrect
                        ? AppColors.green
                        : isWrong
                            ? AppColors.red
                            : AppColors.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}