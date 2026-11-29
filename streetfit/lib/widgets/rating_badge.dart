import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// "★ 4,3 (28)" или "Още няма оценки"
class RatingBadge extends StatelessWidget {
  final double? avgRating;
  final int count;

  const RatingBadge({super.key, required this.avgRating, required this.count});

  @override
  Widget build(BuildContext context) {
    if (avgRating == null || count == 0) {
      return const Text(
        'Още няма оценки',
        style: TextStyle(color: AppColors.textMuted),
      );
    }

    // българска десетична запетая: 4,3 вместо 4.3
    final value = avgRating!.toStringAsFixed(1).replaceAll('.', ',');

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star, size: 20, color: AppColors.acceptable),
        const SizedBox(width: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(width: 4),
        Text('($count)', style: const TextStyle(color: AppColors.textMuted)),
      ],
    );
  }
}