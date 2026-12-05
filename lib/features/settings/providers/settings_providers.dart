import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/notifications/notification_service.dart';
import '../../../core/storage/database_service.dart';

class SettingsState {
  final ThemeMode themeMode;
  final bool dailyNotificationEnabled;
  final String reminderTime;
  final bool hasCompletedOnboarding;

  const SettingsState({
    this.themeMode = ThemeMode.system,
    this.dailyNotificationEnabled = true,
    this.reminderTime = '07:00',
    this.hasCompletedOnboarding = false,
  });

  SettingsState copyWith({
    ThemeMode? themeMode,
    bool? dailyNotificationEnabled,
    String? reminderTime,
    bool? hasCompletedOnboarding,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      dailyNotificationEnabled:
          dailyNotificationEnabled ?? this.dailyNotificationEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
    );
  }

  factory SettingsState.fromMap(Map<String, dynamic> map) {
    final rawNotif = map['daily_notification_enabled'];
    final rawOnboarded = map['has_completed_onboarding'];
    final rawTime = map['reminder_time'] as String?;

    return SettingsState(
      themeMode: _parseThemeMode(map['theme_mode'] as String?),
      dailyNotificationEnabled: _parseBool(rawNotif, defaultValue: true),
      reminderTime: (rawTime != null && rawTime.isNotEmpty) ? rawTime : '07:00',
      hasCompletedOnboarding: _parseBool(rawOnboarded, defaultValue: false),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'theme_mode': themeMode.name,
      'daily_notification_enabled': dailyNotificationEnabled ? 1 : 0,
      'reminder_time': reminderTime,
      'has_completed_onboarding': hasCompletedOnboarding ? 1 : 0,
    };
  }

  static ThemeMode _parseThemeMode(String? raw) {
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  static bool _parseBool(dynamic raw, {required bool defaultValue}) {
    if (raw is bool) return raw;
    if (raw is int) return raw != 0;
    return defaultValue;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SettingsState &&
          runtimeType == other.runtimeType &&
          themeMode == other.themeMode &&
          dailyNotificationEnabled == other.dailyNotificationEnabled &&
          reminderTime == other.reminderTime &&
          hasCompletedOnboarding == other.hasCompletedOnboarding;

  @override
  int get hashCode => Object.hash(
        themeMode,
        dailyNotificationEnabled,
        reminderTime,
        hasCompletedOnboarding,
      );
}

final initialSettingsProvider = Provider<SettingsState>(
  (ref) => const SettingsState(),
);

class SettingsNotifier extends Notifier<SettingsState> {
  @override
  SettingsState build() {
    return ref.watch(initialSettingsProvider);
  }

  Future<void> _persistAndNotify(SettingsState next) async {
    state = next;
    try {
      await ref.read(databaseServiceProvider).saveSettings(next.toMap());
    } catch (_) {
      // Ignore if SQLite is not initialized (e.g. in unit tests).
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _persistAndNotify(state.copyWith(themeMode: mode));
  }

  Future<void> toggleQuickTheme(Brightness currentBrightness) async {
    final next = currentBrightness == Brightness.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    await setThemeMode(next);
  }

  Future<void> setDailyNotification(bool enabled) async {
    await _persistAndNotify(
      state.copyWith(dailyNotificationEnabled: enabled),
    );
    try {
      final notifications = ref.read(notificationServiceProvider);
      if (enabled) {
        await notifications.requestPermissions();
        await notifications.scheduleDailyKuralNotification(
          hhMm: state.reminderTime,
        );
      } else {
        await notifications.cancelDailyKuralNotification();
      }
    } catch (_) {
      // Ignore if platform notification channels are unavailable (e.g. in tests).
    }
  }

  Future<void> setReminderTime(String hhMm) async {
    await _persistAndNotify(state.copyWith(reminderTime: hhMm));
    if (state.dailyNotificationEnabled) {
      try {
        await ref
            .read(notificationServiceProvider)
            .scheduleDailyKuralNotification(hhMm: hhMm);
      } catch (_) {
        // Ignore if platform notification channels are unavailable (e.g. in tests).
      }
    }
  }

  Future<void> completeOnboarding() async {
    await _persistAndNotify(state.copyWith(hasCompletedOnboarding: true));
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);
