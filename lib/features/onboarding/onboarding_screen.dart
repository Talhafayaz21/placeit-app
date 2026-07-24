import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/gradients.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../providers/nav_providers.dart';
import 'onboarding_page_data.dart';

/// OnboardingScreen — pixel-matched to the "Visualize Furniture in Your
/// Room" slide: full-bleed hero image, dark scrim, AR Powered badge,
/// Skip link, title + body copy, page dots, and gradient Next button.
///
/// Stateful so the PageController survives rebuilds (swiping and the
/// "Next" button both drive the same controller instance).
class OnboardingScreen extends ConsumerStatefulWidget {
  final VoidCallback onFinished;

  const OnboardingScreen({super.key, required this.onFinished});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late final PageController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goToNext() {
    final currentIndex = ref.read(onboardingPageProvider);
    if (currentIndex == onboardingPages.length - 1) {
      widget.onFinished();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pageIndex = ref.watch(onboardingPageProvider);
    final isLast = pageIndex == onboardingPages.length - 1;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: onboardingPages.length,
            onPageChanged: (i) =>
                ref.read(onboardingPageProvider.notifier).state = i,
            itemBuilder: (context, index) {
              return _OnboardingPage(data: onboardingPages[index]);
            },
          ),
          // Skip — top right, above the PageView so it's always visible.
          Positioned(
            top: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(
                    right: AppSpacing.screenPadding, top: AppSpacing.sm),
                child: GestureDetector(
                  onTap: widget.onFinished,
                  child: Text(
                    'Skip',
                    style: AppTypography.body.copyWith(
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // AR Powered badge — top left.
          Positioned(
            top: 0,
            left: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(
                    left: AppSpacing.screenPadding, top: AppSpacing.sm),
                child: const ArPoweredBadge(),
              ),
            ),
          ),
          // Page dots + Next button — pinned so they don't rebuild/scroll
          // with the PageView, matching the fixed footer in the design.
          Positioned(
            left: AppSpacing.screenPadding,
            right: AppSpacing.screenPadding,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _PageDots(
                      count: onboardingPages.length,
                      activeIndex: pageIndex,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    GradientButton(
                      label: isLast ? 'Get Started' : 'Next',
                      trailingIcon:
                          isLast ? null : Icons.arrow_forward_rounded,
                      onPressed: _goToNext,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final OnboardingPageData data;
  const _OnboardingPage({required this.data});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Hero image with bottom scrim, occupies the top ~62% of screen.
        Expanded(
          flex: 62,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                data.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    Container(color: AppColors.surface),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(gradient: AppGradients.imageScrim),
              ),
            ],
          ),
        ),
        // Text area. Bottom padding reserves space for the pinned dots +
        // button footer rendered in an overlay above this PageView.
        Expanded(
          flex: 38,
          child: Container(
            color: AppColors.background,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.xxl,
              AppSpacing.screenPadding,
              132,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data.title, style: AppTypography.heroTitle),
                const SizedBox(height: AppSpacing.md),
                Text(data.description, style: AppTypography.body),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PageDots extends StatelessWidget {
  final int count;
  final int activeIndex;

  const _PageDots({required this.count, required this.activeIndex});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(count, (i) {
        final isActive = i == activeIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.only(right: AppSpacing.sm),
          width: isActive ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primarySolid : AppColors.border,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}
