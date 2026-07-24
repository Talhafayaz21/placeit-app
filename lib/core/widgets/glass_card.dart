import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/radius.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';

/// GlassCard — frosted glassmorphism pill, e.g. the "✨ AR Powered" badge
/// on the onboarding screen.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final BorderRadius borderRadius;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    this.borderRadius = const BorderRadius.all(Radius.circular(AppRadius.pill)),
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: AppColors.glassFill,
            borderRadius: borderRadius,
            border: Border.all(color: AppColors.glassStroke),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Convenience preset matching the "✨ AR Powered" badge exactly.
class ArPoweredBadge extends StatelessWidget {
  const ArPoweredBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.auto_awesome_rounded, size: 14, color: AppColors.primaryLight),
          SizedBox(width: AppSpacing.xs),
          Text('AR Powered', style: AppTypography.badge),
        ],
      ),
    );
  }
}
