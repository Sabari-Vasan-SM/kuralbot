import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/chapter.dart';
import '../../../data/models/kural.dart';
import '../../../data/models/section.dart';
import '../../../data/repositories/kural_repository.dart';

final sectionsProvider = FutureProvider<List<Section>>(
  (ref) => ref.watch(kuralRepositoryProvider).getSections(),
);

final chaptersBySectionProvider = FutureProvider.family<List<Chapter>, int>(
  (ref, sectionId) =>
      ref.watch(kuralRepositoryProvider).getChapters(sectionId: sectionId),
);

final chapterKuralsProvider = FutureProvider.family<List<Kural>, int>(
  (ref, chapterId) =>
      ref.watch(kuralRepositoryProvider).getKuralsByChapter(chapterId),
);
