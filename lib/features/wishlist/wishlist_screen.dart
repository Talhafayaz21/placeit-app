import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/navigation/bottom_nav_helper.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/bottom_navigation.dart';
import '../../core/widgets/product_card.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_providers.dart';
import '../../providers/wishlist_provider.dart';
import '../../routes/app_router.dart';

/// WishlistScreen — "Saved" bottom-nav tab. Resolves wishlisted product
/// ids (from wishlistProvider) back into full Product objects from the
/// catalog and displays them as a grid; the heart icon updates instantly
/// because both this screen and ProductCard read the same provider.
class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlistIds = ref.watch(wishlistProvider);
    final allProductsAsync = ref.watch(allProductsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.screenPadding,
                  AppSpacing.lg, AppSpacing.screenPadding, AppSpacing.md),
              child: Row(
                children: [
                  Text('Wishlist', style: AppTypography.sectionTitle.copyWith(fontSize: 24)),
                  const SizedBox(width: AppSpacing.sm),
                  Text('(${wishlistIds.length})', style: AppTypography.body),
                ],
              ),
            ),
            Expanded(
              child: allProductsAsync.when(
                data: (allProducts) {
                  final items =
                      allProducts.where((p) => wishlistIds.contains(p.id)).toList();
                  if (items.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.favorite_border_rounded,
                              size: 48, color: AppColors.textTertiary),
                          const SizedBox(height: AppSpacing.md),
                          Text('Your wishlist is empty', style: AppTypography.body),
                        ],
                      ),
                    );
                  }
                  return GridView.builder(
                    padding: const EdgeInsets.all(AppSpacing.screenPadding),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: AppSpacing.lg,
                      crossAxisSpacing: AppSpacing.lg,
                      childAspectRatio: 0.62,
                    ),
                    itemCount: items.length,
                    itemBuilder: (context, i) {
                      final product = items[i];
                      return ProductCard(
                        product: product,
                        width: double.infinity,
                        isWishlisted: true,
                        onTap: () =>
                            context.push(AppRoutes.productDetails, extra: product),
                        onWishlistToggle: () =>
                            ref.read(wishlistProvider.notifier).toggle(product.id),
                        onAdd: () =>
                            ref.read(cartProvider.notifier).addProduct(product),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(
                  child: Text('Could not load wishlist', style: AppTypography.body),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 3,
        onTabSelected: (i) => handleBottomNavTap(context, ref, i),
        onCameraTap: () => handleCameraTap(context),
      ),
    );
  }
}
