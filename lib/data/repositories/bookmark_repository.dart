import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/hive_service.dart';
import '../models/kural.dart';

class BookmarkRepository {
  final HiveService _hiveService;

  const BookmarkRepository(this._hiveService);

  List<Kural> getAllBookmarks() {
    final maps = _hiveService.getAllJsonMaps(HiveService.bookmarksBoxName);
    final kurals = maps.map(Kural.fromJson).toList()
      ..sort((a, b) => a.number.compareTo(b.number));
    return kurals;
  }

  bool isBookmarked(int number) {
    return _hiveService.containsKey(
      HiveService.bookmarksBoxName,
      number.toString(),
    );
  }

  Future<void> addBookmark(Kural kural) async {
    await _hiveService.putJson(
      HiveService.bookmarksBoxName,
      kural.number.toString(),
      kural.toJson(),
    );
  }

  Future<void> removeBookmark(int number) async {
    await _hiveService.delete(
      HiveService.bookmarksBoxName,
      number.toString(),
    );
  }

  Future<bool> toggleBookmark(Kural kural) async {
    if (isBookmarked(kural.number)) {
      await removeBookmark(kural.number);
      return false;
    } else {
      await addBookmark(kural);
      return true;
    }
  }
}

final bookmarkRepositoryProvider = Provider<BookmarkRepository>(
  (ref) => BookmarkRepository(ref.watch(hiveServiceProvider)),
);
