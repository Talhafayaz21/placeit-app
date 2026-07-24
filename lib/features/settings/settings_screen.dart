import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/radius.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/simple_screen_header.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../routes/app_router.dart';

/// SettingsScreen — Dark Mode, Notifications, Language, Privacy, About,
/// Logout. See settings_provider.dart for the note on why Dark Mode is
/// wired to real state but doesn't visually change anything yet (the
/// Figma design only has one theme, and redesigning wasn't in scope).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const SimpleScreenHeader(title: 'Settings'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenPadding),
                children: [
                  _SettingsSwitchRow(
                    icon: Icons.dark_mode_outlined,
                    title: 'Dark Mode',
                    value: settings.isDarkMode,
                    onChanged: (v) =>
                        ref.read(settingsProvider.notifier).setDarkMode(v),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _SettingsSwitchRow(
                    icon: Icons.notifications_none_rounded,
                    title: 'Notifications',
                    value: settings.notificationsEnabled,
                    onChanged: (v) => ref
                        .read(settingsProvider.notifier)
                        .setNotificationsEnabled(v),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _SettingsNavRow(
                    icon: Icons.language_rounded,
                    title: 'Language',
                    subtitle: settings.language,
                    onTap: () => _showLanguagePicker(context, ref),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _SettingsNavRow(
                    icon: Icons.privacy_tip_outlined,
                    title: 'Privacy',
                    onTap: () => _showInfoSheet(
                      context,
                      'Privacy',
                      'PlaceIt AI only uses your camera for the AR preview feature '
                          'and never uploads room scans without your permission. '
                          'Full privacy policy coming soon.',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _SettingsNavRow(
                    icon: Icons.info_outline_rounded,
                    title: 'About',
                    subtitle: 'Version 1.0.0',
                    onTap: () => _showInfoSheet(
                      context,
                      'About PlaceIt AI',
                      'PlaceIt AI helps you visualize furniture in your own space '
                          'using AR before you buy. Version 1.0.0.',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _SettingsNavRow(
                    icon: Icons.logout_rounded,
                    title: 'Log Out',
                    iconColor: AppColors.danger,
                    titleColor: AppColors.danger,
                    onTap: () async {
                      await ref.read(authProvider.notifier).logout();
                      if (context.mounted) context.go(AppRoutes.login);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguagePicker(BuildContext context, WidgetRef ref) {
    const languages = ['English', 'Spanish', 'French', 'German', 'Urdu'];
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: languages
              .map((lang) => ListTile(
                    title: Text(lang, style: AppTypography.body.copyWith(color: AppColors.textPrimary)),
                    trailing: ref.read(settingsProvider).language == lang
                        ? const Icon(Icons.check_rounded, color: AppColors.primaryLight)
                        : null,
                    onTap: () {
                      ref.read(settingsProvider.notifier).setLanguage(lang);
                      Navigator.of(context).pop();
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }

  void _showInfoSheet(BuildContext context, String title, String body) {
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
            Text(title, style: AppTypography.sectionTitle),
            const SizedBox(height: AppSpacing.sm),
            Text(body, style: AppTypography.body),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}

class _SettingsSwitchRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsSwitchRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgRadius,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primaryLight),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(title, style: AppTypography.cardTitle)),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primarySolid,
          ),
        ],
      ),
    );
  }
}

class _SettingsNavRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? iconColor;
  final Color? titleColor;
  final VoidCallback onTap;

  const _SettingsNavRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.iconColor,
    this.titleColor,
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
              Icon(icon, size: 20, color: iconColor ?? AppColors.primaryLight),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: AppTypography.cardTitle
                            .copyWith(color: titleColor ?? AppColors.textPrimary)),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(subtitle!, style: AppTypography.caption),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary),
            ],
          ),
        ),
      ),
    );
  }
}
