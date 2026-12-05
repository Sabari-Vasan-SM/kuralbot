import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:kuralbot/core/storage/hive_service.dart';
import 'package:kuralbot/data/models/kural.dart';
import 'package:kuralbot/data/repositories/bookmark_repository.dart';

class InMemoryHiveService extends HiveService {
  final Map<String, Map<String, String>> _boxes = {};

  Map<String, String> _boxFor(String boxName) =>
      _boxes.putIfAbsent(boxName, () => <String, String>{});

  @override
  Future<void> init() async {}

  @override
  bool containsKey(String boxName, String key) {
    return _boxFor(boxName).containsKey(key);
  }

  @override
  String? getString(String boxName, String key) {
    return _boxFor(boxName)[key];
  }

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

Kural _makeKural(int number) => Kural(
      number: number,
      section: const TaxonomyReference(
        id: 1,
        names: {'ta': 'அறத்துப்பால்', 'en': 'Virtue'},
      ),
      chapter: const TaxonomyReference(
        id: 1,
        names: {'ta': 'கடவுள் வாழ்த்து', 'en': 'The Praise of God'},
      ),
      kural: ['Line 1 #$number', 'Line 2 #$number'],
      transliteration: ['Trans 1', 'Trans 2'],
      meaning: const Meaning(
        taMuVa: 'மு.வ',
        taSalamon: 'சாலமன்',
        taKalaignar: 'கலைஞர்',
        en: 'English meaning',
        enModern: 'Modern meaning',
      ),
    );

void main() {
  late InMemoryHiveService fakeHive;
  late BookmarkRepository repository;

  setUp(() {
    fakeHive = InMemoryHiveService();
    repository = BookmarkRepository(fakeHive);
  });

  test('addBookmark and isBookmarked persist and report bookmark state', () async {
    final kural1 = _makeKural(1);
    expect(repository.isBookmarked(1), isFalse);

    await repository.addBookmark(kural1);

    expect(repository.isBookmarked(1), isTrue);
    expect(repository.getAllBookmarks().map((k) => k.number), [1]);
  });

  test('toggleBookmark adds when absent and removes when present', () async {
    final kural42 = _makeKural(42);

    final added = await repository.toggleBookmark(kural42);
    expect(added, isTrue);
    expect(repository.isBookmarked(42), isTrue);

    final removed = await repository.toggleBookmark(kural42);
    expect(removed, isFalse);
    expect(repository.isBookmarked(42), isFalse);
  });

  test('removeBookmark deletes an existing bookmark', () async {
    final kural10 = _makeKural(10);
    await repository.addBookmark(kural10);
    expect(repository.isBookmarked(10), isTrue);

    await repository.removeBookmark(10);
    expect(repository.isBookmarked(10), isFalse);
    expect(repository.getAllBookmarks(), isEmpty);
  });

  test('getAllBookmarks returns bookmarks sorted ascending by Kural number', () async {
    await repository.addBookmark(_makeKural(100));
    await repository.addBookmark(_makeKural(1));
    await repository.addBookmark(_makeKural(42));

    final all = repository.getAllBookmarks();
    expect(all.map((k) => k.number).toList(), [1, 42, 100]);
  });
}
