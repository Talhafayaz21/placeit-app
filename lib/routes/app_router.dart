import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/product.dart';
import '../features/ar_camera/ar_camera_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/signup_screen.dart';
import '../features/cart/cart_screen.dart';
import '../features/categories/browse_screen.dart';
import '../features/categories/category_products_screen.dart';
import '../features/checkout/checkout_screen.dart';
import '../features/checkout/order_success_screen.dart';
import '../features/home/home_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/orders/orders_screen.dart';
import '../features/product_details/product_details_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/saved_designs/saved_designs_screen.dart';
import '../features/search/search_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/wishlist/wishlist_screen.dart';

/// AppRoutes — every path in the app, in one place, so no screen ever
/// hardcodes a route string.
abstract final class AppRoutes {
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const signup = '/signup';

  static const home = '/home';
  static const browse = '/browse';
  static const wishlist = '/wishlist';
  static const profile = '/profile';

  static const categoryProducts = '/category';
  static const productDetails = '/product';
  static const search = '/search';
  static const notifications = '/notifications';
  static const settings = '/settings';
  static const orders = '/orders';
  static const savedDesigns = '/saved-designs';

  static const cart = '/cart';
  static const checkout = '/checkout';
  static const orderSuccess = '/order-success';

  static const arCamera = '/ar-camera';
}

final appRouter = GoRouter(
  initialLocation: AppRoutes.onboarding,
  routes: [
    GoRoute(
      path: AppRoutes.onboarding,
      pageBuilder: (context, state) => _fadeThroughPage(
        state: state,
        child: OnboardingScreen(
          onFinished: () => context.go(AppRoutes.login),
        ),
      ),
    ),
    GoRoute(
      path: AppRoutes.login,
      pageBuilder: (context, state) => _fadeThroughPage(
        state: state,
        child: const LoginScreen(),
      ),
    ),
    GoRoute(
      path: AppRoutes.signup,
      pageBuilder: (context, state) => _fadeThroughPage(
        state: state,
        child: const SignupScreen(),
      ),
    ),

    GoRoute(
      path: AppRoutes.home,
      pageBuilder: (context, state) =>
          _fadeThroughPage(state: state, child: const HomeScreen()),
    ),
    GoRoute(
      path: AppRoutes.browse,
      pageBuilder: (context, state) =>
          _fadeThroughPage(state: state, child: const BrowseScreen()),
    ),
    GoRoute(
      path: AppRoutes.wishlist,
      pageBuilder: (context, state) =>
          _fadeThroughPage(state: state, child: const WishlistScreen()),
    ),
    GoRoute(
      path: AppRoutes.profile,
      pageBuilder: (context, state) =>
          _fadeThroughPage(state: state, child: const ProfileScreen()),
    ),

    GoRoute(
      path: AppRoutes.categoryProducts,
      pageBuilder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return _fadeThroughPage(
          state: state,
          child: CategoryProductsScreen(
            categoryId: extra['categoryId'] as String? ?? '',
            categoryName: extra['categoryName'] as String? ?? 'Category',
          ),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.productDetails,
      pageBuilder: (context, state) {
        final product = state.extra as Product?;
        return _fadeThroughPage(
          state: state,
          child: ProductDetailsScreen(product: product),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.search,
      pageBuilder: (context, state) =>
          _fadeThroughPage(state: state, child: const SearchScreen()),
    ),
    GoRoute(
      path: AppRoutes.notifications,
      pageBuilder: (context, state) =>
          _fadeThroughPage(state: state, child: const NotificationsScreen()),
    ),
    GoRoute(
      path: AppRoutes.settings,
      pageBuilder: (context, state) =>
          _fadeThroughPage(state: state, child: const SettingsScreen()),
    ),
    GoRoute(
      path: AppRoutes.orders,
      pageBuilder: (context, state) =>
          _fadeThroughPage(state: state, child: const OrdersScreen()),
    ),
    GoRoute(
      path: AppRoutes.savedDesigns,
      pageBuilder: (context, state) =>
          _fadeThroughPage(state: state, child: const SavedDesignsScreen()),
    ),

    GoRoute(
      path: AppRoutes.cart,
      pageBuilder: (context, state) =>
          _fadeThroughPage(state: state, child: const CartScreen()),
    ),
    GoRoute(
      path: AppRoutes.checkout,
      pageBuilder: (context, state) =>
          _fadeThroughPage(state: state, child: const CheckoutScreen()),
    ),
    GoRoute(
      path: AppRoutes.orderSuccess,
      pageBuilder: (context, state) {
        final orderId = state.extra as String? ?? '';
        return _fadeThroughPage(
          state: state,
          child: OrderSuccessScreen(orderId: orderId),
        );
      },
    ),

    GoRoute(
      path: AppRoutes.arCamera,
      pageBuilder: (context, state) => _fadeThroughPage(
        state: state,
        child: ARCameraScreen(product: state.extra as Product?),
      ),
    ),
  ],
);

/// Shared fade + slide-up page transition used for every route change.
CustomTransitionPage _fadeThroughPage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 320),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
