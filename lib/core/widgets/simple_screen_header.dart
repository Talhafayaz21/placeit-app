import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';

/// SimpleScreenHeader — back arrow + title, used by every secondary
/// screen (Cart, Checkout, Orders, Settings, ...) that isn't one of the
/// three primary Figma-designed screens, so navigation always has a way
/// back without adding a full custom AppBar per screen.
class SimpleScreenHeader extends StatelessWidget {
  final String title;
  final List<Widget>? actions;

  const SimpleScreenHeader({super.key, required this.title, this.actions});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenPadding, vertical: AppSpacing.md),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.canPop() ? context.pop() : null,
            child: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  size: 16, color: AppColors.textPrimary),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(title, style: AppTypography.sectionTitle),
          ),
          if (actions != null) ...actions!,
        ],
      ),
    );
  }
}
