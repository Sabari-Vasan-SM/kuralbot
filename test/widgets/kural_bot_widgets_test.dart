import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kuralbot/core/storage/hive_service.dart';
import 'package:kuralbot/data/models/kural.dart';
import 'package:kuralbot/data/models/kural_search_response.dart';
import 'package:kuralbot/data/repositories/bookmark_repository.dart';
import 'package:kuralbot/data/repositories/kural_repository.dart';
import 'package:kuralbot/features/bookmarks/presentation/bookmarks_screen.dart';
import 'package:kuralbot/features/bookmarks/providers/bookmarks_providers.dart';
import 'package:kuralbot/features/kural_detail/presentation/kural_detail_screen.dart';
import 'package:kuralbot/features/profile/presentation/profile_screen.dart';
import 'package:kuralbot/features/search/presentation/search_screen.dart';
import 'package:kuralbot/features/settings/presentation/settings_screen.dart';
import 'package:kuralbot/features/settings/providers/settings_providers.dart';
import 'package:mocktail/mocktail.dart';

class _InMemoryHiveService extends HiveService {
  final Map<String, Map<String, String>> _boxes = {};

  Map<String, String> _boxFor(String boxName) =>
      _boxes.putIfAbsent(boxName, () => <String, String>{});

  @override
  Future<void> init() async {}

  @override
  bool containsKey(String boxName, String key) =>
      _boxFor(boxName).containsKey(key);

  @override
  String? getString(String boxName, String key) => _boxFor(boxName)[key];

  @override
  Future<void> putString(String boxName, String key, String value) async {
    _boxFor(boxName)[key] = value;
  }

  @override
  List<Map<String, dynamic>> getAllJsonMaps(String boxName) {
    return _boxFor(boxName)
        .values
        .where((raw) => raw.isNotEmpty)
        .map((raw) => Map<String, dynamic>.from(jsonDecode(raw) as Map))
        .toList();
  }

  @override
  Future<void> delete(String boxName, String key) async {
    _boxFor(boxName).remove(key);
  }

  @override
  Future<void> clearBox(String boxName) async {
    _boxFor(boxName).clear();
  }
}

class MockKuralRepository extends Mock implements KuralRepository {}

const Kural _kural1 = Kural(
  number: 1,
  section: TaxonomyReference(
    id: 1,
    names: {'ta': 'அறத்துப்பால்', 'en': 'Virtue'},
  ),
  chapter: TaxonomyReference(
    id: 1,
    names: {'ta': 'கடவுள் வாழ்த்து', 'en': 'The Praise of God'},
  ),
  kural: [
    'அகர முதல எழுத்தெல்லாம் ஆதி',
    'பகவன் முதற்றே உலகு.',
  ],
  transliteration: [
    'Agara Mudhala Ezhuthellaam Aadhi',
    'Bagavan Mudhatre Ulagu.',
  ],
  meaning: Meaning(
    taMuVa: 'எழுத்துக்கள் எல்லாம் அகரத்தை அடிப்படையாகக் கொண்டிருக்கின்றன.',
    taSalamon: 'எழுத்துக்கள் எல்லாம் அகரத்தில் தொடங்குகின்றன.',
    taKalaignar: 'அகரம் எழுத்துக்களுக்கு முதன்மை.',
    en: 'As the letter A is the first of all letters, so the eternal God is first in the world.',
    enModern: 'Just as A leads the alphabet, the Creator stands first in the cosmos.',
  ),
);

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('KuralDetailScreen', () {
    testWidgets(
      'displays badge, Tamil couplet, commentator tabs, English translation & explanation, toggles bookmark, and disables Previous Kural for Kural #1',
      (tester) async {
        final fakeHive = _InMemoryHiveService();
        final fakeRepo = BookmarkRepository(fakeHive);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              hiveServiceProvider.overrideWithValue(fakeHive),
              bookmarkRepositoryProvider.overrideWithValue(fakeRepo),
            ],
            child: const MaterialApp(
              home: KuralDetailScreen(
                kuralNumber: 1,
                initialKural: _kural1,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Verifies குறள் 1 pill badge
        expect(find.text('குறள் 1'), findsOneWidget);

        // Verifies Tamil couplet text
        expect(
          find.text('அகர முதல எழுத்தெல்லாம் ஆதி\nபகவன் முதற்றே உலகு.'),
          findsOneWidget,
        );

        // Verifies Tamil Meaning commentator tabs and switching between them
        expect(find.text('Tamil Meaning'), findsOneWidget);
        expect(find.text('மு. வரதராசனார்'), findsOneWidget);
        expect(find.text('சாலமன் பாப்பையா'), findsOneWidget);
        expect(find.text('கலைஞர்'), findsOneWidget);
        expect(find.text(_kural1.meaning.taMuVa), findsOneWidget);

        await tester.tap(find.text('சாலமன் பாப்பையா'));
        await tester.pumpAndSettle();
        expect(find.text(_kural1.meaning.taSalamon), findsOneWidget);

        await tester.tap(find.text('கலைஞர்'));
        await tester.pumpAndSettle();
        expect(find.text(_kural1.meaning.taKalaignar), findsOneWidget);

        // Verifies English Translation & Explanation
        expect(find.text('English Translation'), findsOneWidget);
        expect(find.text(_kural1.meaning.en), findsOneWidget);
        expect(find.text('Explanation'), findsOneWidget);
        expect(find.text(_kural1.meaning.enModern), findsOneWidget);

        // Verify bookmark toggle updates bookmarksProvider
        final container = ProviderScope.containerOf(
          tester.element(find.byType(KuralDetailScreen)),
        );
        expect(container.read(bookmarksProvider), isEmpty);

        await tester.tap(find.byTooltip('Save bookmark'));
        await tester.pumpAndSettle();

        expect(container.read(bookmarksProvider).map((k) => k.number), [1]);
        expect(find.byTooltip('Remove bookmark'), findsOneWidget);

        // Verify Previous Kural is disabled for Kural #1 while Next Kural is enabled
        final prevFinder = find.ancestor(
          of: find.text('Previous Kural'),
          matching: find.byType(InkWell),
        );
        final nextFinder = find.ancestor(
          of: find.text('Next Kural'),
          matching: find.byType(InkWell),
        );

        final prevButton = tester.widget<InkWell>(prevFinder);
        final nextButton = tester.widget<InkWell>(nextFinder);

        expect(prevButton.onTap, isNull);
        expect(nextButton.onTap, isNotNull);
      },
    );
  });

  group('BookmarksScreen', () {
    testWidgets('renders empty state with Explore Kurals button when no bookmarks exist', (tester) async {
      final fakeHive = _InMemoryHiveService();
      final fakeRepo = BookmarkRepository(fakeHive);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            hiveServiceProvider.overrideWithValue(fakeHive),
            bookmarkRepositoryProvider.overrideWithValue(fakeRepo),
          ],
          child: const MaterialApp(
            home: BookmarksScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('சேமித்த குறள்கள் இல்லை'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Explore Kurals'), findsOneWidget);
    });

    testWidgets('renders 1 bookmarked couplet and saved Kural when populated', (tester) async {
      final fakeHive = _InMemoryHiveService();
      final fakeRepo = BookmarkRepository(fakeHive);
      await fakeRepo.addBookmark(_kural1);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            hiveServiceProvider.overrideWithValue(fakeHive),
            bookmarkRepositoryProvider.overrideWithValue(fakeRepo),
          ],
          child: const MaterialApp(
            home: BookmarksScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('சேமித்த குறள்கள் இல்லை'), findsNothing);
      expect(find.text('1 bookmarked couplet'), findsOneWidget);
      expect(find.text('அகர முதல எழுத்தெல்லாம் ஆதி'), findsOneWidget);
      expect(find.text('பகவன் முதற்றே உலகு.'), findsOneWidget);
    });
  });

  group('SearchScreen', () {
    testWidgets('renders search field and quick-query chips', (tester) async {
      final fakeHive = _InMemoryHiveService();
      final mockKuralRepo = MockKuralRepository();
      when(
        () => mockKuralRepo.searchKurals(
          query: any(named: 'query'),
          page: any(named: 'page'),
          limit: any(named: 'limit'),
          sectionId: any(named: 'sectionId'),
        ),
      ).thenAnswer(
        (_) async => const KuralSearchResponse(
          results: [],
          total: 0,
          page: 1,
          limit: 20,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            hiveServiceProvider.overrideWithValue(fakeHive),
            kuralRepositoryProvider.overrideWithValue(mockKuralRepo),
          ],
          child: const MaterialApp(
            home: SearchScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('குறளைத் தேடுங்கள்...'), findsOneWidget);
      expect(find.widgetWithText(ActionChip, 'அன்பு'), findsOneWidget);
      expect(find.widgetWithText(ActionChip, 'கல்வி'), findsOneWidget);
      expect(find.widgetWithText(ActionChip, 'குறள் 1'), findsOneWidget);
    });
  });

  group('SettingsScreen', () {
    testWidgets('renders theme segmented buttons and Daily Reminder switch, and updates themeMode on tap', (tester) async {
      final fakeHive = _InMemoryHiveService();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            hiveServiceProvider.overrideWithValue(fakeHive),
          ],
          child: const MaterialApp(
            home: SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);
      expect(find.byType(SegmentedButton<ThemeMode>), findsOneWidget);
      expect(find.text('Light'), findsOneWidget);
      expect(find.text('Dark'), findsOneWidget);
      expect(find.text('System'), findsOneWidget);
      expect(find.text('Daily Reminder'), findsOneWidget);
      expect(find.byType(Switch), findsOneWidget);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(SettingsScreen)),
      );
      expect(container.read(settingsProvider).themeMode, ThemeMode.system);

      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();

      expect(container.read(settingsProvider).themeMode, ThemeMode.dark);
    });
  });

  group('ProfileScreen', () {
    testWidgets('renders My Profile, KuralBot Reader, and interest pills', (tester) async {
      final fakeHive = _InMemoryHiveService();
      final fakeRepo = BookmarkRepository(fakeHive);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            hiveServiceProvider.overrideWithValue(fakeHive),
            bookmarkRepositoryProvider.overrideWithValue(fakeRepo),
          ],
          child: const MaterialApp(
            home: ProfileScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('My Profile'), findsOneWidget);
      expect(find.text('KuralBot Reader'), findsOneWidget);
      expect(find.text('அறத்துப்பால் • Virtue'), findsAtLeastNWidgets(1));
      expect(find.text('பொருட்பால் • Wealth'), findsAtLeastNWidgets(1));
      expect(find.text('காமத்துப்பால் • Love'), findsAtLeastNWidgets(1));
    });
  });
}
