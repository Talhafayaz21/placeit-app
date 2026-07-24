import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/shadows.dart';
import '../theme/typography.dart';

/// AppBottomNavigation — 5-tab bar (Home, Browse, camera FAB, Saved,
/// Profile) matching the bottom nav on Home and Profile screens.
class AppBottomNavigation extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final VoidCallback? onCameraTap;

  const AppBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
    this.onCameraTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 84,
      padding: const EdgeInsets.only(top: 10, bottom: 8),
      decoration: const BoxDecoration(
        color: AppColors.navBackground,
        boxShadow: AppShadows.bottomNav,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _NavItem(
            icon: Icons.home_rounded,
            label: 'Home',
            isActive: currentIndex == 0,
            onTap: () => onTabSelected(0),
          ),
          _NavItem(
            icon: Icons.grid_view_rounded,
            label: 'Browse',
            isActive: currentIndex == 1,
            onTap: () => onTabSelected(1),
          ),
          _CameraFab(onTap: onCameraTap),
          _NavItem(
            icon: Icons.favorite_border_rounded,
            label: 'Saved',
            isActive: currentIndex == 3,
            onTap: () => onTabSelected(3),
          ),
          _NavItem(
            icon: Icons.person_outline_rounded,
            label: 'Profile',
            isActive: currentIndex == 4,
            onTap: () => onTabSelected(4),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppColors.navActive : AppColors.navInactive;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: color,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _CameraFab extends StatelessWidget {
  final VoidCallback? onTap;
  const _CameraFab({this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AppColors.primarySolid,
          shape: BoxShape.circle,
          boxShadow: AppShadows.fabGlow,
        ),
        child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 24),
      ),
    );
  }
}
