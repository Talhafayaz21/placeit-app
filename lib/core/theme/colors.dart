import 'package:flutter/material.dart';

/// AppColors — design tokens for PlaceIt AI.
/// Extracted from Figma screens: Onboarding, Home, Profile.
/// Never hardcode hex values outside this file.
class AppColors {
  AppColors._();

  // Base surfaces
  static const Color background = Color(0xFF0A0E1A);
  static const Color backgroundElevated = Color(0xFF0D1220);
  static const Color surface = Color(0xFF141A2C);
  static const Color surfaceElevated = Color(0xFF1A2138);
  static const Color border = Color(0xFF232B42);

  // Brand / primary
  static const Color primary = Color(0xFF3D5CFF);
  static const Color primaryLight = Color(0xFF5AA9FF);
  static const Color primarySolid = Color(0xFF4A7CFF);
  static const List<Color> primaryGradient = [primary, primaryLight];
  static const List<Color> heroGradient = [
    Color(0xFF3450E0),
    Color(0xFF5AA9FF),
  ];

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF9AA3B8);
  static const Color textTertiary = Color(0xFF6B7280);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textMuted = Color(0xFFB8C0D4);

  // Accent / semantic
  static const Color danger = Color(0xFFEF4444);
  static const Color notificationDot = Color(0xFFEF4444);
  static const Color gold = Color(0xFFF5A623);
  static const Color arBadge = Color(0xFF3D5CFF);
  static const Color success = Color(0xFF22C55E);

  // Category icon backgrounds
  static const Color categoryLivingRoom = Color(0xFF3D6BFF);
  static const Color categoryBedroom = Color(0xFF8B5CF6);
  static const Color categoryLighting = Color(0xFFF5A623);
  static const Color categoryKitchen = Color(0xFF10B981);
  static const Color categoryOffice = Color(0xFF6B7280);
  static const Color categoryOutdoor = Color(0xFF14B8A6);

  // Overlays / glass
  static const Color glassFill = Color(0x33FFFFFF);
  static const Color glassStroke = Color(0x1AFFFFFF);
  static const List<Color> imageScrim = [
    Color(0xFF0A0E1A),
    Color(0x000A0E1A),
  ];
  static const Color heartButtonBg = Color(0x66000000);

  // Bottom navigation
  static const Color navActive = primarySolid;
  static const Color navInactive = Color(0xFF6B7280);
  static const Color navBackground = Color(0xFF10162A);
}
