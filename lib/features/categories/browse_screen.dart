import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/navigation/bottom_nav_helper.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/bottom_navigation.dart';
import '../../core/widgets/product_card.dart';
import '../../models/product.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_providers.dart';
import '../../providers/wishlist_provider.dart';
import '../../routes/app_router.dart';

/// BrowseScreen — the "Browse" bottom-nav tab: grid of the full catalog.
class BrowseScreen extends ConsumerWidget {
  const BrowseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(allProductsProvider);
    final wishlist = ref.watch(wishlistProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.screenPadding,
                  AppSpacing.lg, AppSpacing.screenPadding, 0),
              child: Row(
                children: [
                  Text('Browse', style: AppTypography.sectionTitle.copyWith(fontSize: 24)),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => context.push(AppRoutes.search),
                    child: const Icon(Icons.search, color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
            Expanded(
              child: productsAsync.when(
                data: (products) => _ProductGrid(products: products, wishlist: wishlist),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => Center(
                  child: Text('Could not load products', style: AppTypography.body),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 1,
        onTabSelected: (i) => handleBottomNavTap(context, ref, i),
        onCameraTap: () => handleCameraTap(context),
      ),
    );
  }
}

class _ProductGrid extends ConsumerWidget {
  final List<Product> products;
  final Set<String> wishlist;

  const _ProductGrid({required this.products, required this.wishlist});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (products.isEmpty) {
      return Center(child: Text('No products found', style: AppTypography.body));
    }
    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.lg,
        crossAxisSpacing: AppSpacing.lg,
        childAspectRatio: 0.62,
      ),
      itemCount: products.length,
      itemBuilder: (context, i) {
        final product = products[i];
        return ProductCard(
          product: product,
          width: double.infinity,
          isWishlisted: wishlist.contains(product.id),
          onTap: () => context.push(AppRoutes.productDetails, extra: product),
          onWishlistToggle: () =>
              ref.read(wishlistProvider.notifier).toggle(product.id),
          onAdd: () => ref.read(cartProvider.notifier).addProduct(product),
        );
      },
    );
  }
}
