import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/product_card.dart';
import '../../core/widgets/simple_screen_header.dart';
import '../../providers/cart_provider.dart';
import '../../providers/search_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../routes/app_router.dart';

/// SearchScreen — typing filters the catalog in real time via
/// searchQueryProvider -> searchResultsProvider.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchQueryProvider);
    final resultsAsync = ref.watch(searchResultsProvider);
    final wishlist = ref.watch(wishlistProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const SimpleScreenHeader(title: 'Search'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
              child: Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search, color: AppColors.textSecondary),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        autofocus: true,
                        style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                        onChanged: (value) =>
                            ref.read(searchQueryProvider.notifier).state = value,
                        decoration: InputDecoration(
                          hintText: 'Search furniture, rooms, brands...',
                          hintStyle: AppTypography.body,
                          border: InputBorder.none,
                          isCollapsed: true,
                        ),
                      ),
                    ),
                    if (query.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          _controller.clear();
                          ref.read(searchQueryProvider.notifier).state = '';
                        },
                        child: const Icon(Icons.close_rounded,
                            size: 18, color: AppColors.textSecondary),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: query.trim().isEmpty
                  ? Center(
                      child: Text('Start typing to search furniture',
                          style: AppTypography.body),
                    )
                  : resultsAsync.when(
                      data: (results) {
                        if (results.isEmpty) {
                          return Center(
                            child: Text('No results for "$query"',
                                style: AppTypography.body),
                          );
                        }
                        return GridView.builder(
                          padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.screenPadding),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: AppSpacing.lg,
                            crossAxisSpacing: AppSpacing.lg,
                            childAspectRatio: 0.62,
                          ),
                          itemCount: results.length,
                          itemBuilder: (context, i) {
                            final product = results[i];
                            return ProductCard(
                              product: product,
                              width: double.infinity,
                              isWishlisted: wishlist.contains(product.id),
                              onTap: () => context
                                  .push(AppRoutes.productDetails, extra: product),
                              onWishlistToggle: () => ref
                                  .read(wishlistProvider.notifier)
                                  .toggle(product.id),
                              onAdd: () =>
                                  ref.read(cartProvider.notifier).addProduct(product),
                            );
                          },
                        );
                      },
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (e, _) => Center(
                        child: Text('Search failed', style: AppTypography.body),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
