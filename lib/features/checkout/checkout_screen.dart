import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/radius.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/simple_screen_header.dart';
import '../../providers/cart_provider.dart';
import '../../providers/orders_provider.dart';
import '../../routes/app_router.dart';

/// CheckoutScreen — address + payment method + order summary in one
/// flow, ending in a placed Order and OrderSuccessScreen.
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _addressController =
      TextEditingController(text: '221B Baker Street, London, UK');
  String _paymentMethod = 'Visa •••• 4242';

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  void _placeOrder() {
    final items = ref.read(cartProvider);
    if (items.isEmpty) return;

    final order = ref.read(ordersProvider.notifier).placeOrder(
          items: items,
          subtotal: ref.read(cartSubtotalProvider),
          deliveryFee: ref.read(cartDeliveryFeeProvider),
          tax: ref.read(cartTaxProvider),
          total: ref.read(cartTotalProvider),
          shippingAddress: _addressController.text.trim(),
        );

    ref.read(cartProvider.notifier).clear();
    context.pushReplacement(AppRoutes.orderSuccess, extra: order.id);
  }

  @override
  Widget build(BuildContext context) {
    final total = ref.watch(cartTotalProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const SimpleScreenHeader(title: 'Checkout'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenPadding),
                children: [
                  Text('Shipping Address', style: AppTypography.sectionTitle.copyWith(fontSize: 16)),
                  const SizedBox(height: AppSpacing.sm),
                  _CheckoutCard(
                    child: TextField(
                      controller: _addressController,
                      maxLines: 2,
                      style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                      decoration: const InputDecoration(border: InputBorder.none),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text('Payment Method', style: AppTypography.sectionTitle.copyWith(fontSize: 16)),
                  const SizedBox(height: AppSpacing.sm),
                  _CheckoutCard(
                    child: Row(
                      children: [
                        const Icon(Icons.credit_card_rounded, color: AppColors.primaryLight),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(_paymentMethod, style: AppTypography.cardTitle),
                        ),
                        GestureDetector(
                          onTap: () => setState(() {
                            _paymentMethod = _paymentMethod.contains('Visa')
                                ? 'Mastercard •••• 8821'
                                : 'Visa •••• 4242';
                          }),
                          child: Text('Change',
                              style: AppTypography.label
                                  .copyWith(color: AppColors.primaryLight, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text('Order Summary', style: AppTypography.sectionTitle.copyWith(fontSize: 16)),
                  const SizedBox(height: AppSpacing.sm),
                  _OrderSummaryCard(),
                  const SizedBox(height: AppSpacing.xxxl),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(AppSpacing.screenPadding,
                  AppSpacing.lg, AppSpacing.screenPadding, AppSpacing.lg),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: GradientButton(
                label: 'Place Order · \$${total.toStringAsFixed(2)}',
                onPressed: _placeOrder,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckoutCard extends StatelessWidget {
  final Widget child;
  const _CheckoutCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgRadius,
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

class _OrderSummaryCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subtotal = ref.watch(cartSubtotalProvider);
    final delivery = ref.watch(cartDeliveryFeeProvider);
    final tax = ref.watch(cartTaxProvider);
    final total = ref.watch(cartTotalProvider);

    return _CheckoutCard(
      child: Column(
        children: [
          _Row('Subtotal', subtotal),
          _Row('Delivery', delivery, isFree: delivery == 0),
          _Row('Tax', tax),
          const Divider(color: AppColors.border, height: AppSpacing.xl),
          _Row('Total', total, isBold: true),
        ],
      ),
    );
  }

  Widget _Row(String label, double value, {bool isBold = false, bool isFree = false}) {
    final style = isBold
        ? AppTypography.price.copyWith(fontSize: 16)
        : AppTypography.body.copyWith(color: AppColors.textPrimary);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: isBold ? style : AppTypography.body),
          Text(isFree ? 'Free' : '\$${value.toStringAsFixed(2)}', style: style),
        ],
      ),
    );
  }
}
