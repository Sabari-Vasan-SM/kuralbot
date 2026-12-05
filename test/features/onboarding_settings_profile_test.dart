import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kuralbot/app/theme/app_theme.dart';
import 'package:kuralbot/core/notifications/notification_service.dart';
import 'package:kuralbot/core/storage/database_service.dart';
import 'package:kuralbot/features/onboarding/presentation/onboarding_screen.dart';
import 'package:kuralbot/features/profile/providers/profile_providers.dart';
import 'package:kuralbot/features/settings/providers/settings_providers.dart';
import 'package:mocktail/mocktail.dart';

class MockDatabaseService extends Mock implements DatabaseService {}

class MockNotificationService extends Mock implements NotificationService {}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('SQLite State Models', () {
    test('SettingsState.fromMap and toMap round-trip SQLite integers', () {
      const state = SettingsState(
        themeMode: ThemeMode.dark,
        dailyNotificationEnabled: false,
        reminderTime: '20:00',
        hasCompletedOnboarding: true,
      );

      final map = state.toMap();
      expect(map['theme_mode'], 'dark');
      expect(map['daily_notification_enabled'], 0);
      expect(map['reminder_time'], '20:00');
      expect(map['has_completed_onboarding'], 1);

      final restored = SettingsState.fromMap(map);
      expect(restored, state);
    });

    test('ProfileState.fromMap and toMap round-trip profile fields', () {
      const state = ProfileState(
        name: 'Kavitha',
        interestSection: 'porul',
        preferredCommentary: 'ta_salamon',
        dailyGoal: 3,
      );

      final map = state.toMap();
      expect(map['name'], 'Kavitha');
      expect(map['interest_section'], 'porul');
      expect(map['preferred_commentary'], 'ta_salamon');
      expect(map['daily_goal'], 3);

      final restored = ProfileState.fromMap(map);
      expect(restored, state);
    });
  });

  group('OnboardingScreen', () {
    testWidgets('validates name and saves profile & onboarding state', (
      tester,
    ) async {
      final mockDb = MockDatabaseService();
      final mockNotif = MockNotificationService();

      when(() => mockDb.isInitialized).thenReturn(true);
      when(() => mockDb.saveProfile(any())).thenAnswer((_) async {});
      when(() => mockDb.saveSettings(any())).thenAnswer((_) async {});
      when(() => mockNotif.requestPermissions()).thenAnswer((_) async => true);
      when(
        () => mockNotif.scheduleDailyKuralNotification(
          hhMm: any(named: 'hhMm'),
        ),
      ).thenAnswer((_) async {});

      final router = GoRouter(
        initialLocation: '/onboarding',
        routes: [
          GoRoute(
            path: '/onboarding',
            builder: (context, state) => const OnboardingScreen(),
          ),
          GoRoute(
            path: '/home',
            builder: (context, state) => const Scaffold(
              body: Center(child: Text('Home Destination')),
            ),
          ),
        ],
      );

      late ProviderContainer container;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseServiceProvider.overrideWithValue(mockDb),
            notificationServiceProvider.overrideWithValue(mockNotif),
          ],
          child: Consumer(
            builder: (context, ref, _) {
              container = ProviderScope.containerOf(context);
              return MaterialApp.router(
                theme: AppTheme.light,
                routerConfig: router,
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Set up your KuralBot profile'), findsOneWidget);

      // Submitting empty name should stay on onboarding and show validation error.
      await tester.scrollUntilVisible(
        find.text('Start Exploring'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Start Exploring'));
      await tester.pumpAndSettle();

      // Scroll back up to verify validation error on the TextFormField.
      await tester.scrollUntilVisible(
        find.byType(TextFormField),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Please enter your name'), findsOneWidget);

      // Enter name and submit.
      await tester.enterText(find.byType(TextFormField), 'Kavitha');
      await tester.scrollUntilVisible(
        find.text('Start Exploring'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Start Exploring'));
      await tester.pumpAndSettle();

      expect(find.text('Home Destination'), findsOneWidget);
      expect(container.read(profileProvider).name, 'Kavitha');
      expect(container.read(settingsProvider).hasCompletedOnboarding, isTrue);
      verify(() => mockDb.saveProfile(any())).called(1);
      verify(() => mockDb.saveSettings(any())).called(greaterThanOrEqualTo(1));
    });
  });
}
