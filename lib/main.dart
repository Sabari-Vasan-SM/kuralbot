import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralbot/app/app.dart';
import 'package:kuralbot/core/notifications/notification_service.dart';
import 'package:kuralbot/core/storage/database_service.dart';
import 'package:kuralbot/core/storage/hive_service.dart';
import 'package:kuralbot/features/profile/providers/profile_providers.dart';
import 'package:kuralbot/features/settings/providers/settings_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final hiveService = HiveService();
  await hiveService.init();

  final databaseService = DatabaseService();
  await databaseService.init();

  final notificationService = NotificationService();
  await notificationService.init();

  final settingsMap = await databaseService.getSettings();
  final initialSettings = settingsMap != null
      ? SettingsState.fromMap(settingsMap)
      : const SettingsState();

  final profileMap = await databaseService.getProfile();
  final readKurals = (await databaseService.getReadKuralNumbers()).toSet();
  final loadedProfile = (profileMap != null
          ? ProfileState.fromMap(profileMap)
          : const ProfileState())
      .copyWith(readKuralNumbers: readKurals);
  final initialProfile = loadedProfile.withRecordedDailyVisit();
  if (profileMap != null && initialProfile != loadedProfile) {
    await databaseService.saveProfile(initialProfile.toMap());
  }

  if (initialSettings.hasCompletedOnboarding &&
      initialSettings.dailyNotificationEnabled) {
    try {
      await notificationService.scheduleDailyKuralNotification(
        hhMm: initialSettings.reminderTime,
      );
    } catch (_) {
      // Ignore notification scheduling failures on unsupported platforms/emulators.
    }
  }

  runApp(
    ProviderScope(
      overrides: [
        hiveServiceProvider.overrideWithValue(hiveService),
        databaseServiceProvider.overrideWithValue(databaseService),
        notificationServiceProvider.overrideWithValue(notificationService),
        initialSettingsProvider.overrideWithValue(initialSettings),
        initialProfileProvider.overrideWithValue(initialProfile),
      ],
      child: const KuralBotApp(),
    ),
  );
}
