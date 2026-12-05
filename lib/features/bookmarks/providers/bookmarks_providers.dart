import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/kural.dart';
import '../../../data/repositories/bookmark_repository.dart';

class BookmarksNotifier extends Notifier<List<Kural>> {
  @override
  List<Kural> build() {
    return ref.watch(bookmarkRepositoryProvider).getAllBookmarks();
  }

  Future<bool> toggle(Kural kural) async {
    final repository = ref.read(bookmarkRepositoryProvider);
    final isBookmarked = await repository.toggleBookmark(kural);
    state = repository.getAllBookmarks();
    return isBookmarked;
  }

  Future<void> remove(int number) async {
    final repository = ref.read(bookmarkRepositoryProvider);
    await repository.removeBookmark(number);
    state = repository.getAllBookmarks();
  }
}

final bookmarksProvider = NotifierProvider<BookmarksNotifier, List<Kural>>(
  BookmarksNotifier.new,
);

final isBookmarkedProvider = Provider.family<bool, int>(
  (ref, number) => ref.watch(bookmarksProvider).any((k) => k.number == number),
);
