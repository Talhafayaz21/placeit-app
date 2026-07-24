import 'package:flutter/material.dart';
import 'colors.dart';

/// AppShadows — elevation shadows matched from Figma screens.
class AppShadows {
  AppShadows._();

  /// Soft ambient shadow under cards (product cards, category chips).
  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x33000000),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];

  /// Blue glow under primary/gradient buttons.
  static const List<BoxShadow> primaryGlow = [
    BoxShadow(
      color: Color(0x663D5CFF),
      blurRadius: 20,
      offset: Offset(0, 8),
    ),
  ];

  /// Glow ring behind the floating camera FAB in bottom nav.
  static const List<BoxShadow> fabGlow = [
    BoxShadow(
      color: Color(0x804A7CFF),
      blurRadius: 24,
      offset: Offset(0, 6),
      spreadRadius: 2,
    ),
  ];

  /// Elevated shadow for the bottom navigation bar.
  static const List<BoxShadow> bottomNav = [
    BoxShadow(
      color: Color(0x4D000000),
      blurRadius: 16,
      offset: Offset(0, -4),
    ),
  ];

  static const List<BoxShadow> none = [];
}
