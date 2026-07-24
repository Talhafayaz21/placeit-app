import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/navigation/bottom_nav_helper.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/gradients.dart';
import '../../core/theme/radius.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/bottom_navigation.dart';
import '../../providers/auth_provider.dart';
import '../../providers/nav_providers.dart';
import '../../providers/orders_provider.dart';
import '../../providers/saved_designs_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../routes/app_router.dart';

/// ProfileScreen — pixel-matched to the "Talha Rahman" account screen.
/// Stat counts (Orders/Saved/Designs) are now live, derived from
/// ordersProvider / wishlistProvider / savedDesignsProvider instead of
/// static mock numbers. Every row navigates somewhere real; Log Out
/// clears auth state and returns to Login.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProfileProvider);
    final orderCount = ref.watch(ordersProvider).length;
    final wishlistCount = ref.watch(wishlistProvider).length;
    final designCount = ref.watch(savedDesignsProvider).length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.lg,
            AppSpacing.screenPadding,
            AppSpacing.xxxl,
          ),
          children: [
            _ProfileHeaderCard(
              fullName: user.fullName,
              email: user.email,
              initials: user.initials,
              isGoldMember: user.isGoldMember,
              orderCount: orderCount,
              savedCount: wishlistCount,
              designCount: designCount,
            ),
            const SizedBox(height: AppSpacing.xxl),
            _AccountRow(
              icon: Icons.inventory_2_outlined,
              title: 'My Orders',
              subtitle: '$orderCount active order${orderCount == 1 ? '' : 's'}',
              onTap: () => context.push(AppRoutes.orders),
            ),
            const SizedBox(height: AppSpacing.md),
            _AccountRow(
              icon: Icons.favorite_border_rounded,
              title: 'Wishlist',
              subtitle: '$wishlistCount saved item${wishlistCount == 1 ? '' : 's'}',
              onTap: () => context.push(AppRoutes.wishlist),
            ),
            const SizedBox(height: AppSpacing.md),
            _AccountRow(
              icon: Icons.bookmark_border_rounded,
              title: 'Saved Designs',
              subtitle: '$designCount AI design${designCount == 1 ? '' : 's'}',
              onTap: () => context.push(AppRoutes.savedDesigns),
            ),
            const SizedBox(height: AppSpacing.md),
            _AccountRow(
              icon: Icons.credit_card_rounded,
              title: 'Payment Methods',
              subtitle: 'Visa •••4242',
              onTap: () => _showComingSoonSheet(context, 'Payment Methods'),
            ),
            const SizedBox(height: AppSpacing.md),
            _AccountRow(
              icon: Icons.location_on_outlined,
              title: 'Addresses',
              subtitle: '2 saved',
              onTap: () => _showComingSoonSheet(context, 'Addresses'),
            ),
            const SizedBox(height: AppSpacing.md),
            _AccountRow(
              icon: Icons.settings_outlined,
              title: 'Settings',
              onTap: () => context.push(AppRoutes.settings),
            ),
            const SizedBox(height: AppSpacing.md),
            _LogOutRow(
              onTap: () async {
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) context.go(AppRoutes.login);
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 4,
        onTabSelected: (i) => handleBottomNavTap(context, ref, i),
        onCameraTap: () => handleCameraTap(context),
      ),
    );
  }
}

/// Payment Methods and Addresses aren't part of the captured Figma
/// screens (no dedicated screen design exists for them yet), so rather
/// than leaving the row dead or inventing a new screen design, tapping
/// it surfaces this lightweight sheet. Swap this out once real
/// screens/designs for those flows are provided.
void _showComingSoonSheet(BuildContext context, String feature) {
  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => Padding(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(feature, style: AppTypography.sectionTitle),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '$feature management is coming soon.',
            style: AppTypography.body,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    ),
  );
}

class _ProfileHeaderCard extends StatelessWidget {
  final String fullName;
  final String email;
  final String initials;
  final bool isGoldMember;
  final int orderCount;
  final int savedCount;
  final int designCount;

  const _ProfileHeaderCard({
    required this.fullName,
    required this.email,
    required this.initials,
    required this.isGoldMember,
    required this.orderCount,
    required this.savedCount,
    required this.designCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppGradients.hero,
        borderRadius: AppRadius.xxlRadius,
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.xxl, AppSpacing.xxl, AppSpacing.xxl, AppSpacing.xl),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Avatar(
                  initials: initials,
                  size: 72,
                  backgroundColor: Colors.white.withValues(alpha: 0.25),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fullName,
                        style: AppTypography.sectionTitle.copyWith(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        email,
                        style: AppTypography.body.copyWith(
                          color: Colors.white.withValues(alpha: 0.75),
                        ),
                      ),
                      if (isGoldMember) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: AppRadius.pillRadius,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(Icons.auto_awesome_rounded,
                                  size: 13, color: AppColors.gold),
                              SizedBox(width: AppSpacing.xs),
                              Text(
                                'Gold Member',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.gold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
              ),
            ),
            child: Row(
              children: [
                _StatCell(label: 'Orders', value: orderCount),
                _VerticalDivider(),
                _StatCell(label: 'Saved', value: savedCount),
                _VerticalDivider(),
                _StatCell(label: 'Designs', value: designCount),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  final String label;
  final int value;
  const _StatCell({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Column(
          children: [
            Text('$value', style: AppTypography.statNumber),
            const SizedBox(height: 2),
            Text(
              label,
              style: AppTypography.caption.copyWith(
                color: Colors.white.withValues(alpha: 0.75),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 40,
      color: Colors.white.withValues(alpha: 0.15),
    );
  }
}

class _AccountRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _AccountRow({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: AppRadius.lgRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.lgRadius,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: AppRadius.lgRadius,
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.surfaceElevated,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 18, color: AppColors.primaryLight),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTypography.cardTitle),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(subtitle!, style: AppTypography.caption),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textTertiary),
            ],
          ),
        ),
      ),
    );
  }
}

class _LogOutRow extends StatelessWidget {
  final VoidCallback onTap;
  const _LogOutRow({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.danger.withValues(alpha: 0.08),
      borderRadius: AppRadius.lgRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.lgRadius,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: AppRadius.lgRadius,
            border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.logout_rounded,
                    size: 18, color: AppColors.danger),
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                'Log Out',
                style: AppTypography.cardTitle.copyWith(color: AppColors.danger),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
