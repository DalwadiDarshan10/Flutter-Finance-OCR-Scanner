import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class ConfidenceBadge extends StatelessWidget {
  final double confidence;

  const ConfidenceBadge({super.key, required this.confidence});

  @override
  Widget build(BuildContext context) {
    Color badgeColor;
    String text;

    if (confidence >= 0.90) {
      badgeColor = AppColors.success;
      text = 'Excellent';
    } else if (confidence >= 0.70) {
      badgeColor = AppColors.warning;
      text = 'Good';
    } else if (confidence > 0.0) {
      badgeColor = AppColors.error;
      text = 'Low';
    } else {
      badgeColor = AppColors.textSecondary;
      text = 'Failed';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: badgeColor.withValues(alpha: 0.5)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: badgeColor,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
