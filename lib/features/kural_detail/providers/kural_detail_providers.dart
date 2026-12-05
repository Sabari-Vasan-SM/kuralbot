import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/kural.dart';
import '../../../data/repositories/kural_repository.dart';

final kuralDetailProvider = FutureProvider.family<Kural, int>(
  (ref, number) => ref.watch(kuralRepositoryProvider).getKuralByNumber(number),
);
