import 'package:flutter/material.dart';
import '../../models/category.dart';
import '../theme/radius.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';

/// CategoryCard — a single circular icon + label chip in the horizontal
/// Categories row ("Living Room", "Bedroom", "Lighting"...).
class CategoryCard extends StatelessWidget {
  final FurnitureCategory category;
  final VoidCallback? onTap;

  const CategoryCard({super.key, required this.category, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 64,
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: category.backgroundColor,
                borderRadius: AppRadius.lgRadius,
              ),
              child: Icon(category.icon, color: Colors.white, size: 24),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              category.name,
              style: AppTypography.caption,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
