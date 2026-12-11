import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ProgressBar extends StatelessWidget {
  final double progress;
  final int doneCount;
  final int totalCount;

  const ProgressBar({
    super.key,
    required this.progress,
    required this.doneCount,
    required this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
    final percent = (progress.clamp(0.0, 1.0) * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Progression',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.darkSurface,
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
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            minHeight: 8,
            color: AppColors.primaryPurple,
            backgroundColor: AppColors.lightBackground,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '$doneCount terminé(s) / $totalCount tâche(s)',
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}
