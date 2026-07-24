import 'package:flutter/material.dart';
import 'colors.dart';

/// AppGradients — gradient tokens matched from Figma screens.
class AppGradients {
  AppGradients._();

  /// "Next" button on onboarding + primary CTA buttons.
  static const LinearGradient primaryButton = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: AppColors.primaryGradient,
  );

  /// Summer Sale hero banner on Home + Profile header card.
  static const LinearGradient hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: AppColors.heroGradient,
  );

  /// Dark-to-transparent scrim over the onboarding hero image so the
  /// title/body text stays legible.
  static const LinearGradient imageScrim = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: AppColors.imageScrim,
    stops: [0.0, 0.55],
  );

  /// Subtle top-to-bottom fade used behind the status bar on image-heavy
  /// screens (onboarding top notch area).
  static const LinearGradient topFade = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xCC0A0E1A), Color(0x000A0E1A)],
  );
}
