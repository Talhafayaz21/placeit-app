import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/radius.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/simple_screen_header.dart';
import '../../models/cart_item.dart';
import '../../providers/cart_provider.dart';
import '../../routes/app_router.dart';

/// CartScreen — add/remove/quantity + subtotal, delivery fee, tax, and
/// grand total, all computed by cart_provider.
class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(cartProvider);
    final subtotal = ref.watch(cartSubtotalProvider);
    final delivery = ref.watch(cartDeliveryFeeProvider);
    final tax = ref.watch(cartTaxProvider);
    final total = ref.watch(cartTotalProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const SimpleScreenHeader(title: 'My Cart'),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.shopping_bag_outlined,
                              size: 48, color: AppColors.textTertiary),
                          const SizedBox(height: AppSpacing.md),
                          Text('Your cart is empty', style: AppTypography.body),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.screenPadding),
                      itemCount: items.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, i) => _CartLine(item: items[i]),
                    ),
            ),
            if (items.isNotEmpty)
              Container(
                padding: const EdgeInsets.fromLTRB(AppSpacing.screenPadding,
                    AppSpacing.lg, AppSpacing.screenPadding, AppSpacing.lg),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: Column(
                  children: [
                    _SummaryRow(label: 'Subtotal', value: subtotal),
                    _SummaryRow(
                      label: 'Delivery',
                      value: delivery,
                      isFree: delivery == 0,
                    ),
                    _SummaryRow(label: 'Tax', value: tax),
                    const Divider(color: AppColors.border, height: AppSpacing.xl),
                    _SummaryRow(label: 'Total', value: total, isBold: true),
                    const SizedBox(height: AppSpacing.lg),
                    GradientButton(
                      label: 'Proceed to Checkout',
                      onPressed: () => context.push(AppRoutes.checkout),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CartLine extends ConsumerWidget {
  final CartItem item;
  const _CartLine({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final product = item.product;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgRadius,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: AppRadius.mdRadius,
            child: Image.network(
              product.imageUrl,
              width: 72,
              height: 72,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 72,
                height: 72,
                color: AppColors.surfaceElevated,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: AppTypography.cardTitle),
                const SizedBox(height: 2),
                if (item.selectedColor != null || item.selectedSize != null)
                  Text(
                    [item.selectedColor, item.selectedMaterial, item.selectedSize]
                        .whereType<String>()
                        .join(' · '),
                    style: AppTypography.caption,
                  ),
                const SizedBox(height: 6),
                Text(product.formattedPrice, style: AppTypography.price.copyWith(fontSize: 15)),
              ],
            ),
          ),
          _QuantityStepper(
            quantity: item.quantity,
            onIncrement: () =>
                ref.read(cartProvider.notifier).incrementQuantity(item.lineId),
            onDecrement: () =>
                ref.read(cartProvider.notifier).decrementQuantity(item.lineId),
          ),
        ],
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const _QuantityStepper({
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _StepperButton(icon: Icons.remove_rounded, onTap: onDecrement),
            SizedBox(
              width: 28,
              child: Text(
                '$quantity',
                textAlign: TextAlign.center,
                style: AppTypography.cardTitle,
              ),
            ),
            _StepperButton(icon: Icons.add_rounded, onTap: onIncrement),
          ],
        ),
      ],
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _StepperButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 26,
        height: 26,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AppColors.surfaceElevated,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 14, color: AppColors.textPrimary),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final double value;
  final bool isBold;
  final bool isFree;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isBold = false,
    this.isFree = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = isBold
        ? AppTypography.price.copyWith(fontSize: 18)
        : AppTypography.body.copyWith(color: AppColors.textPrimary);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: isBold ? style : AppTypography.body),
          Text(
            isFree ? 'Free' : '\$${value.toStringAsFixed(2)}',
            style: style,
          ),
        ],
      ),
    );
  }
}
