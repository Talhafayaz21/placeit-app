import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/gradient_button.dart';
import '../../routes/app_router.dart';

/// OrderSuccessScreen — confirmation shown after CheckoutScreen places
/// the order.
class OrderSuccessScreen extends StatelessWidget {
  final String orderId;
  const OrderSuccessScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 96,
                height: 96,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded, color: AppColors.success, size: 48),
              )
                  .animate()
                  .scale(begin: const Offset(0.6, 0.6), end: const Offset(1, 1), curve: Curves.easeOutBack)
                  .fadeIn(),
              const SizedBox(height: AppSpacing.xxl),
              Text('Order Placed!', style: AppTypography.heroTitle.copyWith(fontSize: 26)),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Your order $orderId has been placed successfully.\nYou can track it from My Orders.',
                textAlign: TextAlign.center,
                style: AppTypography.body,
              ),
              const SizedBox(height: AppSpacing.xxxl),
              GradientButton(
                label: 'View Orders',
                onPressed: () {
                  context.go(AppRoutes.home);
                  context.push(AppRoutes.orders);
                },
              ),
              const SizedBox(height: AppSpacing.md),
              TextButton(
                onPressed: () => context.go(AppRoutes.home),
                child: Text('Back to Home',
                    style: AppTypography.body.copyWith(color: AppColors.textTertiary)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
