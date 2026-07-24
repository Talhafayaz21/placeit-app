import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/nav_providers.dart';
import '../../routes/app_router.dart';

/// Maps a bottom nav tab index to its top-level route.
/// Index 2 (the camera FAB) is handled separately via onCameraTap since
/// it's a push (modal-like) action, not a persistent tab.
const Map<int, String> bottomNavRoutes = {
  0: AppRoutes.home,
  1: AppRoutes.browse,
  3: AppRoutes.wishlist,
  4: AppRoutes.profile,
};

/// Call this from every screen's AppBottomNavigation.onTabSelected so tab
/// taps behave identically everywhere: update the persisted index, then
/// navigate to that tab's route.
void handleBottomNavTap(BuildContext context, WidgetRef ref, int index) {
  ref.read(bottomNavIndexProvider.notifier).state = index;
  final route = bottomNavRoutes[index];
  if (route != null) {
    context.go(route);
  }
}

/// Call this from every screen's AppBottomNavigation.onCameraTap.
void handleCameraTap(BuildContext context) {
  context.push(AppRoutes.arCamera);
}
