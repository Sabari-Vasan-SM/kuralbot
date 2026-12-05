import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/kural.dart';
import '../../../data/models/section.dart';
import '../../../data/repositories/kural_repository.dart';

final dailyKuralProvider = FutureProvider<Kural>(
  (ref) => ref.watch(kuralRepositoryProvider).getDailyKural(),
);

final sectionsPreviewProvider = FutureProvider<List<Section>>(
  (ref) => ref.watch(kuralRepositoryProvider).getSections(),
);
