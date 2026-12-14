import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ProgressBar extends StatelessWidget {
  final double progress;
  final int doneCount;
  final int totalCount;
  final bool onDark;

  const ProgressBar({
    super.key,
    required this.progress,
    required this.doneCount,
    required this.totalCount,
    this.onDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    final percent = (clamped * 100).round();
    final titleColor = onDark ? Colors.white : AppColors.darkSurface;
    final captionColor =
        onDark ? Colors.white.withValues(alpha: 0.7) : AppColors.textMuted;
    final trackColor = onDark
        ? Colors.white.withValues(alpha: 0.12)
        : AppColors.lightBackground;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Progression',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: titleColor,
              ),
            ),
            Text(
              '$percent %',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.primaryPurple,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: LinearProgressIndicator(
            value: clamped,
            minHeight: 10,
            color: AppColors.primaryPurple,
            backgroundColor: trackColor,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '$doneCount terminé(s) / $totalCount tâche(s)',
          style: TextStyle(
            fontSize: 12,
            color: captionColor,
          ),
        ),
      ],
    );
  }
}
