import 'package:flutter/material.dart';

/// AppRadius — corner radius scale matched from Figma screens.
class AppRadius {
  AppRadius._();

  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double pill = 999;

  static BorderRadius smRadius = BorderRadius.circular(sm);
  static BorderRadius mdRadius = BorderRadius.circular(md);
  static BorderRadius lgRadius = BorderRadius.circular(lg);
  static BorderRadius xlRadius = BorderRadius.circular(xl);
  static BorderRadius xxlRadius = BorderRadius.circular(xxl);
  static BorderRadius pillRadius = BorderRadius.circular(pill);
}
