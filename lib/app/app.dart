import 'package:flutter/material.dart';
import '../core/theme/theme.dart';
import '../routes/app_router.dart';

/// App — root MaterialApp.router wiring the dark theme and GoRouter.
class PlaceItApp extends StatelessWidget {
  const PlaceItApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'PlaceIt AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      routerConfig: appRouter,
    );
  }
}
