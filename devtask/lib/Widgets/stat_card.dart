import 'package:devtask/theme/app_theme.dart';
import 'package:flutter/material.dart';

class StatusOptionChip extends StatelessWidget{
  final String label;
  final IconData icon;
  final bool isSelected;
  final Color activeBgColor;
  final Color activeBorderColor;
  final Color activeIconColor;
  final VoidCallback onTap;
  const StatusOptionChip({
    super.key,
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.activeBgColor,
    required this.activeBorderColor,
    required this.activeIconColor,
    required this.onTap
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isSelected?activeBgColor:AppColors.lightBackground,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(
            color: isSelected
            ?activeBorderColor
            :AppColors.textMuted.withValues(alpha: 0.25),
          )
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected?activeIconColor:AppColors.textMuted,
            ),
            const SizedBox(width: AppSpacing.xs,),
            Text(
              label,
              style: TextStyle(
                color: isSelected?AppColors.darkSurface:AppColors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w500
              ),
            )
          ],
        ),
      ),
    );
  }
}






class StatCard extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  final Color backgroundColor;
  final Color textColor;
  final Color iconColor;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.backgroundColor,
    required this.textColor,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: iconColor, size: 28),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$value',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  color: textColor.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}