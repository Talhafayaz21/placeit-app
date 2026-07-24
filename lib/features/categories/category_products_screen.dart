import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/product_card.dart';
import '../../core/widgets/simple_screen_header.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_providers.dart';
import '../../providers/wishlist_provider.dart';
import '../../routes/app_router.dart';

/// CategoryProductsScreen — all products belonging to one category,
/// opened by tapping a CategoryCard on Home.
class CategoryProductsScreen extends ConsumerWidget {
  final String categoryId;
  final String categoryName;

  const CategoryProductsScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsByCategoryProvider(categoryId));
    final wishlist = ref.watch(wishlistProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            SimpleScreenHeader(title: categoryName),
            Expanded(
              child: productsAsync.when(
                data: (products) {
                  if (products.isEmpty) {
                    return Center(
                      child: Text('No products in this category yet',
                          style: AppTypography.body),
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
                    itemCount: products.length,
                    itemBuilder: (context, i) {
                      final product = products[i];
                      return ProductCard(
                        product: product,
                        width: double.infinity,
                        isWishlisted: wishlist.contains(product.id),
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
                error: (err, _) => Center(
                  child: Text('Could not load products', style: AppTypography.body),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
