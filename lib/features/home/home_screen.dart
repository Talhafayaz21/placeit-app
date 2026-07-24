import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/navigation/bottom_nav_helper.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/gradients.dart';
import '../../core/theme/radius.dart';
import '../../core/theme/shadows.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/bottom_navigation.dart';
import '../../core/widgets/category_card.dart';
import '../../core/widgets/notification_icon.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/product_card.dart';
import '../../core/widgets/search_bar_widget.dart';
import '../../core/widgets/section_title.dart';
import '../../providers/cart_provider.dart';
import '../../providers/nav_providers.dart';
import '../../providers/notifications_provider.dart';
import '../../providers/product_providers.dart';
import '../../providers/wishlist_provider.dart';
import '../../routes/app_router.dart';

/// HomeScreen — pixel-matched to the "Good Morning 👋 Talha" dashboard.
/// Every interactive element is wired to real navigation/state:
/// search bar -> SearchScreen, notification bell -> NotificationsScreen
/// (with live unread badge), cart bag -> CartScreen (with live item-count
/// badge), avatar -> ProfileScreen, banner Shop Now -> BrowseScreen,
/// category chips -> CategoryProductsScreen, product cards ->
/// ProductDetailsScreen, wishlist heart -> wishlistProvider, add (+) ->
/// cartProvider, bottom nav -> the shared tab router.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProfileProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final productsAsync = ref.watch(featuredProductsProvider);
    final wishlist = ref.watch(wishlistProvider);
    final navIndex = ref.watch(bottomNavIndexProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenPadding),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const SizedBox(height: AppSpacing.md),
                  _HomeHeader(firstName: user.firstName, initials: user.initials),
                  const SizedBox(height: AppSpacing.lg),
                  AppSearchBar(
                    onTap: () => context.push(AppRoutes.search),
                    onMicTap: () => context.push(AppRoutes.search),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  const _SummerSaleBanner()
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.08, end: 0, curve: Curves.easeOutCubic),
                  const SizedBox(height: AppSpacing.xxl),
                  SectionTitle(
                    title: 'Categories',
                    actionLabel: 'See all',
                    onActionTap: () => context.push(AppRoutes.browse),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    height: 92,
                    child: categoriesAsync.when(
                      data: (categories) => ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(width: AppSpacing.categoryGap),
                        itemBuilder: (context, i) => CategoryCard(
                          category: categories[i],
                          onTap: () => context.push(
                            AppRoutes.categoryProducts,
                            extra: {
                              'categoryId': categories[i].id,
                              'categoryName': categories[i].name,
                            },
                          ),
                        )
                            .animate()
                            .fadeIn(duration: 300.ms, delay: (40 * i).ms)
                            .scale(
                              begin: const Offset(0.85, 0.85),
                              end: const Offset(1, 1),
                              curve: Curves.easeOutBack,
                            ),
                      ),
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (e, _) => const SizedBox.shrink(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  SectionTitle(
                    title: 'Featured Furniture',
                    actionLabel: 'See all',
                    onActionTap: () => context.push(AppRoutes.browse),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ]),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 268,
                child: productsAsync.when(
                  data: (products) => ListView.separated(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screenPadding),
                    scrollDirection: Axis.horizontal,
                    itemCount: products.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(width: AppSpacing.cardGap),
                    itemBuilder: (context, i) {
                      final product = products[i];
                      return ProductCard(
                        product: product,
                        isWishlisted: wishlist.contains(product.id),
                        onTap: () =>
                            context.push(AppRoutes.productDetails, extra: product),
                        onWishlistToggle: () =>
                            ref.read(wishlistProvider.notifier).toggle(product.id),
                        onAdd: () =>
                            ref.read(cartProvider.notifier).addProduct(product),
                      )
                          .animate()
                          .fadeIn(duration: 350.ms, delay: (60 * i).ms)
                          .slideX(begin: 0.15, end: 0, curve: Curves.easeOutCubic);
                    },
                  ),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(
                    child: Text('Could not load products', style: AppTypography.body),
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: AppSpacing.xxxl),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: navIndex,
        onTabSelected: (i) => handleBottomNavTap(context, ref, i),
        onCameraTap: () => handleCameraTap(context),
      ),
    );
  }
}

class _HomeHeader extends ConsumerWidget {
  final String firstName;
  final String initials;

  const _HomeHeader({required this.firstName, required this.initials});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadCount = ref.watch(unreadNotificationCountProvider);
    final cartCount = ref.watch(cartItemCountProvider);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Good Morning', style: AppTypography.label),
                  const SizedBox(width: 4),
                  const Text('👋', style: TextStyle(fontSize: 14)),
                ],
              ),
              const SizedBox(height: 2),
              Text(firstName, style: AppTypography.displayName),
            ],
          ),
        ),
        NotificationIcon(
          hasUnread: unreadCount > 0,
          onTap: () => context.push(AppRoutes.notifications),
        ),
        const SizedBox(width: AppSpacing.sm),
        _BagIcon(
          itemCount: cartCount,
          onTap: () => context.push(AppRoutes.cart),
        ),
        const SizedBox(width: AppSpacing.sm),
        GestureDetector(
          onTap: () => context.push(AppRoutes.profile),
          child: Avatar(initials: initials, size: 40),
        ),
      ],
    );
  }
}

class _BagIcon extends StatelessWidget {
  final int itemCount;
  final VoidCallback onTap;

  const _BagIcon({required this.itemCount, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 40,
        height: 40,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.shopping_bag_outlined,
                  color: AppColors.textPrimary, size: 18),
            ),
            if (itemCount > 0)
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: AppColors.notificationDot,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.background, width: 2),
                  ),
                  child: Text(
                    '$itemCount',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SummerSaleBanner extends StatefulWidget {
  const _SummerSaleBanner();

  @override
  State<_SummerSaleBanner> createState() => _SummerSaleBannerState();
}

/// The three banner "slides". Only the Summer Sale copy/image was in the
/// Figma export; slides 2-3 reuse the same visual treatment with
/// placeholder promo copy until real content is supplied.
const _bannerSlides = [
  (
    badge: 'Limited Time',
    title: 'Summer Sale',
    subtitle: 'Up to 40% off on all sofas',
    imageUrl: 'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=900',
  ),
  (
    badge: 'New Arrival',
    title: 'AI Room Designer',
    subtitle: 'Generate a full room layout in seconds',
    imageUrl: 'https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=900',
  ),
  (
    badge: 'Members Only',
    title: 'Gold Rewards',
    subtitle: 'Earn 2x points on every order this week',
    imageUrl: 'https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?w=900',
  ),
];

class _SummerSaleBannerState extends State<_SummerSaleBanner> {
  late final PageController _controller;
  int _index = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      final next = (_index + 1) % _bannerSlides.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(AppRoutes.browse),
      child: Container(
        height: 180,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: AppRadius.xlRadius,
          gradient: AppGradients.hero,
          boxShadow: AppShadows.card,
        ),
        child: Stack(
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: _bannerSlides.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) {
                final slide = _bannerSlides[i];
                return Stack(
                  children: [
                    Positioned.fill(
                      child: Opacity(
                        opacity: 0.55,
                        child: Image.network(
                          slide.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: AppRadius.pillRadius,
                            ),
                            child: Text(slide.badge, style: AppTypography.badge),
                          ),
                          const Spacer(),
                          Text(slide.title, style: AppTypography.bannerTitle),
                          const SizedBox(height: 4),
                          Text(slide.subtitle,
                              style: AppTypography.body.copyWith(color: Colors.white70)),
                          const SizedBox(height: AppSpacing.md),
                          PrimaryButton(
                            label: 'Shop Now',
                            trailingIcon: Icons.arrow_forward_rounded,
                            onPressed: () => context.push(AppRoutes.browse),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
            Positioned(
              bottom: AppSpacing.md,
              right: AppSpacing.md,
              child: Row(
                children: List.generate(_bannerSlides.length, (i) {
                  final isActive = i == _index;
                  return Container(
                    margin: const EdgeInsets.only(left: 4),
                    width: isActive ? 16 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: isActive ? 1 : 0.4),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
