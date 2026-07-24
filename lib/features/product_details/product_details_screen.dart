import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/gradients.dart';
import '../../core/theme/radius.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/rating_bar.dart';
import '../../core/widgets/wishlist_button.dart';
import '../../models/product.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../routes/app_router.dart';

/// ProductDetailsScreen — full PDP: image gallery, name/price, rating,
/// description, color/material/size selectors, Add to Cart, Buy Now, and
/// View in AR.
class ProductDetailsScreen extends ConsumerStatefulWidget {
  final Product? product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  ConsumerState<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  int _galleryIndex = 0;
  late String _selectedColor;
  late String _selectedMaterial;
  late String _selectedSize;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _selectedColor = product?.colors.first ?? '';
    _selectedMaterial = product?.materials.first ?? '';
    _selectedSize = product?.sizes.first ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    if (product == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Text('Product not found', style: AppTypography.body),
        ),
      );
    }

    final isWishlisted = ref.watch(isWishlistedProvider(product.id));
    final gallery = product.galleryUrls.isNotEmpty
        ? product.galleryUrls
        : [product.imageUrl, product.imageUrl, product.imageUrl];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _GallerySection(
                      images: gallery,
                      currentIndex: _galleryIndex,
                      onIndexChanged: (i) => setState(() => _galleryIndex = i),
                      isWishlisted: isWishlisted,
                      onWishlistToggle: () =>
                          ref.read(wishlistProvider.notifier).toggle(product.id),
                      onBack: () => context.canPop() ? context.pop() : null,
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.screenPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(product.brand, style: AppTypography.label),
                          const SizedBox(height: 4),
                          Text(product.name, style: AppTypography.heroTitle.copyWith(fontSize: 24)),
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: [
                              RatingBar(rating: product.rating, reviewCount: product.reviewCount),
                              const Spacer(),
                              Text(product.formattedPrice, style: AppTypography.price.copyWith(fontSize: 22)),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Text('Description', style: AppTypography.sectionTitle.copyWith(fontSize: 16)),
                          const SizedBox(height: AppSpacing.sm),
                          Text(product.description, style: AppTypography.body),
                          const SizedBox(height: AppSpacing.xl),
                          _VariantSelector(
                            label: 'Color',
                            options: product.colors,
                            selected: _selectedColor,
                            onSelected: (v) => setState(() => _selectedColor = v),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          _VariantSelector(
                            label: 'Material',
                            options: product.materials,
                            selected: _selectedMaterial,
                            onSelected: (v) => setState(() => _selectedMaterial = v),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          _VariantSelector(
                            label: 'Size',
                            options: product.sizes,
                            selected: _selectedSize,
                            onSelected: (v) => setState(() => _selectedSize = v),
                          ),
                          if (product.arEnabled) ...[
                            const SizedBox(height: AppSpacing.xl),
                            SecondaryButton(
                              label: '📷  View in AR',
                              onPressed: () =>
                                  context.push(AppRoutes.arCamera, extra: product),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.xxxl),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _BottomActionBar(
              onAddToCart: () {
                ref.read(cartProvider.notifier).addProduct(
                      product,
                      color: _selectedColor,
                      material: _selectedMaterial,
                      size: _selectedSize,
                    );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${product.name} added to cart')),
                );
              },
              onBuyNow: () {
                ref.read(cartProvider.notifier).addProduct(
                      product,
                      color: _selectedColor,
                      material: _selectedMaterial,
                      size: _selectedSize,
                    );
                context.push(AppRoutes.checkout);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _GallerySection extends StatelessWidget {
  final List<String> images;
  final int currentIndex;
  final ValueChanged<int> onIndexChanged;
  final bool isWishlisted;
  final VoidCallback onWishlistToggle;
  final VoidCallback onBack;

  const _GallerySection({
    required this.images,
    required this.currentIndex,
    required this.onIndexChanged,
    required this.isWishlisted,
    required this.onWishlistToggle,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: PageView.builder(
            itemCount: images.length,
            onPageChanged: onIndexChanged,
            itemBuilder: (context, i) => Image.network(
              images[i],
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: AppColors.surface),
            ),
          ),
        ),
        Positioned(
          top: AppSpacing.md,
          left: AppSpacing.screenPadding,
          child: GestureDetector(
            onTap: onBack,
            child: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.4),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  size: 16, color: Colors.white),
            ),
          ),
        ),
        Positioned(
          top: AppSpacing.md,
          right: AppSpacing.screenPadding,
          child: WishlistButton(isActive: isWishlisted, onTap: onWishlistToggle),
        ),
        Positioned(
          bottom: AppSpacing.md,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(images.length, (i) {
              final isActive = i == currentIndex;
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: isActive ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: isActive ? Colors.white : Colors.white.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _VariantSelector extends StatelessWidget {
  final String label;
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  const _VariantSelector({
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.sectionTitle.copyWith(fontSize: 16)),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: options.map((option) {
            final isSelected = option == selected;
            return GestureDetector(
              onTap: () => onSelected(option),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  gradient: isSelected ? AppGradients.primaryButton : null,
                  color: isSelected ? null : AppColors.surface,
                  borderRadius: AppRadius.pillRadius,
                  border: Border.all(
                    color: isSelected ? Colors.transparent : AppColors.border,
                  ),
                ),
                child: Text(
                  option,
                  style: AppTypography.caption.copyWith(
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _BottomActionBar extends StatelessWidget {
  final VoidCallback onAddToCart;
  final VoidCallback onBuyNow;

  const _BottomActionBar({required this.onAddToCart, required this.onBuyNow});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding, AppSpacing.md, AppSpacing.screenPadding, AppSpacing.md),
      decoration: const BoxDecoration(
        color: AppColors.navBackground,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: SecondaryButton(label: 'Add to Cart', onPressed: onAddToCart),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: GradientButton(label: 'Buy Now', onPressed: onBuyNow, height: 48),
          ),
        ],
      ),
    );
  }
}
