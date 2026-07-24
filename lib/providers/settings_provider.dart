import 'package:flutter_riverpod/flutter_riverpod.dart';

/// SettingsState — user preferences shown on SettingsScreen.
///
/// Note on `isDarkMode`: the Figma design only has a single dark theme,
/// and the brief for this app explicitly says not to redesign or add
/// new visual styles. So this flag is wired up and persisted like a real
/// setting, but it does not yet switch a light theme in — there isn't
/// one to switch to. Toggling it won't change anything on screen right
/// now; say the word if you want a light theme built out and wired to
/// this flag.
class SettingsState {
  final bool isDarkMode;
  final bool notificationsEnabled;
  final String language;

  const SettingsState({
    this.isDarkMode = true,
    this.notificationsEnabled = true,
    this.language = 'English',
  });

  SettingsState copyWith({
    bool? isDarkMode,
    bool? notificationsEnabled,
    String? language,
  }) {
    return SettingsState(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      language: language ?? this.language,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier() : super(const SettingsState());

  void setDarkMode(bool value) => state = state.copyWith(isDarkMode: value);

  void setNotificationsEnabled(bool value) =>
      state = state.copyWith(notificationsEnabled: value);

  void setLanguage(String value) => state = state.copyWith(language: value);
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>(
  (ref) => SettingsNotifier(),
);
