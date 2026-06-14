import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ComicCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final Color? background;
  final double borderWidth;
  final double borderRadius;

  const ComicCard({
    super.key,
    required this.child,
    this.padding,
    this.background,
    this.borderWidth = 2.5,
    this.borderRadius = 14,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: background ?? AppColors.cardCream,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: AppColors.border,
          width: borderWidth,
        ),
        // Comic offset shadow
        boxShadow: [
          BoxShadow(
            color: AppColors.ink,
            offset: const Offset(3, 3),
            blurRadius: 0,
          ),
        ],
      ),
      padding: padding ?? const EdgeInsets.all(16),
      child: child,
    );
  }
}