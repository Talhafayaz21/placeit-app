import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';

/// RatingBar — "★ 4.9 (312)" pattern shown under product card titles.
class RatingBar extends StatelessWidget {
  final double rating;
  final int reviewCount;

  const RatingBar({super.key, required this.rating, required this.reviewCount});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.star_rounded, size: 14, color: AppColors.gold),
        const SizedBox(width: 3),
        Text(
          rating.toStringAsFixed(1),
          style: AppTypography.caption.copyWith(color: AppColors.textPrimary),
        ),
        const SizedBox(width: 3),
        Text(
          '($reviewCount)',
          style: AppTypography.caption,
        ),
      ],
    );
  }
}
