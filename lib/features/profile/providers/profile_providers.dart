import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/database_service.dart';

class ProfileState {
  final String name;
  final String interestSection;
  final String preferredCommentary;
  final int dailyGoal;
  final int streakCount;
  final String lastActiveDate;
  final Set<int> readKuralNumbers;

  const ProfileState({
    this.name = '',
    this.interestSection = 'aram',
    this.preferredCommentary = 'ta_mu_va',
    this.dailyGoal = 1,
    this.streakCount = 1,
    this.lastActiveDate = '',
    this.readKuralNumbers = const <int>{},
  });

  int get readCount => readKuralNumbers.length;

  ProfileState copyWith({
    String? name,
    String? interestSection,
    String? preferredCommentary,
    int? dailyGoal,
    int? streakCount,
    String? lastActiveDate,
    Set<int>? readKuralNumbers,
  }) {
    return ProfileState(
      name: name ?? this.name,
      interestSection: interestSection ?? this.interestSection,
      preferredCommentary: preferredCommentary ?? this.preferredCommentary,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      streakCount: streakCount ?? this.streakCount,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      readKuralNumbers: readKuralNumbers ?? this.readKuralNumbers,
    );
  }

  factory ProfileState.fromMap(Map<String, dynamic> map) {
    final rawName = map['name'] as String?;
    final rawSection = map['interest_section'] as String?;
    final rawCommentary = map['preferred_commentary'] as String?;
    final rawGoal = map['daily_goal'];
    final rawStreak = map['streak_count'];
    final rawLastActive = map['last_active_date'] as String?;

    return ProfileState(
      name: rawName ?? '',
      interestSection: _validateSection(rawSection),
      preferredCommentary: _validateCommentary(rawCommentary),
      dailyGoal: (rawGoal is num) ? rawGoal.toInt() : 1,
      streakCount: (rawStreak is num && rawStreak.toInt() >= 1)
          ? rawStreak.toInt()
          : 1,
      lastActiveDate: rawLastActive ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'name': name,
      'interest_section': interestSection,
      'preferred_commentary': preferredCommentary,
      'daily_goal': dailyGoal,
      'streak_count': streakCount,
      'last_active_date': lastActiveDate,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  /// Updates [streakCount] and [lastActiveDate] based on daily app open.
  ProfileState withRecordedDailyVisit({DateTime? now}) {
    final dt = now ?? DateTime.now();
    final today = _formatDate(dt);
    if (lastActiveDate == today) {
      return streakCount >= 1 ? this : copyWith(streakCount: 1);
    }

    final yesterday = _formatDate(dt.subtract(const Duration(days: 1)));
    final nextStreak = lastActiveDate == yesterday ? streakCount + 1 : 1;
    return copyWith(
      streakCount: nextStreak,
      lastActiveDate: today,
    );
  }

  static String _formatDate(DateTime dt) {
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '${dt.year}-$m-$d';
  }

  String get nickname {
    return switch (interestSection) {
      'porul' => '@அறிவு_நண்பன் • Wisdom Builder',
      'inbam' => '@கவிதை_நெஞ்சம் • Poetic Heart',
      _ => '@அறம்_விரும்பி • Virtue Seeker',
    };
  }

  String get commentaryLabel {
    return switch (preferredCommentary) {
      'ta_salamon' => 'சாலமன் பாப்பையா',
      'ta_kalaignar' => 'கலைஞர்',
      _ => 'மு. வரதராசனார்',
    };
  }

  String get interestLabel {
    return switch (interestSection) {
      'porul' => 'பொருட்பால் • Wealth',
      'inbam' => 'காமத்துப்பால் • Love',
      _ => 'அறத்துப்பால் • Virtue',
    };
  }

  static String _validateSection(String? raw) {
    return switch (raw) {
      'aram' || 'porul' || 'inbam' => raw!,
      _ => 'aram',
    };
  }

  static String _validateCommentary(String? raw) {
    return switch (raw) {
      'ta_mu_va' || 'ta_salamon' || 'ta_kalaignar' => raw!,
      _ => 'ta_mu_va',
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProfileState &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          interestSection == other.interestSection &&
          preferredCommentary == other.preferredCommentary &&
          dailyGoal == other.dailyGoal &&
          streakCount == other.streakCount &&
          lastActiveDate == other.lastActiveDate &&
          setEquals(readKuralNumbers, other.readKuralNumbers);

  @override
  int get hashCode => Object.hash(
        name,
        interestSection,
        preferredCommentary,
        dailyGoal,
        streakCount,
        lastActiveDate,
        Object.hashAllUnordered(readKuralNumbers),
      );
}

final initialProfileProvider = Provider<ProfileState>(
  (ref) => const ProfileState(),
);

class ProfileNotifier extends Notifier<ProfileState> {
  @override
  ProfileState build() {
    return ref.watch(initialProfileProvider);
  }

  Future<void> saveProfile({
    required String name,
    required String interestSection,
    required String preferredCommentary,
    required int dailyGoal,
  }) async {
    final next = state
        .copyWith(
          name: name.trim(),
          interestSection: ProfileState._validateSection(interestSection),
          preferredCommentary:
              ProfileState._validateCommentary(preferredCommentary),
          dailyGoal: dailyGoal,
        )
        .withRecordedDailyVisit();
    await _persistAndNotify(next);
  }

  Future<void> setInterestSection(String section) async {
    final next = state.copyWith(
      interestSection: ProfileState._validateSection(section),
    );
    await _persistAndNotify(next);
  }

  Future<void> markKuralAsRead(int kuralNumber) async {
    if (kuralNumber < 1 || kuralNumber > 1330) return;
    if (state.readKuralNumbers.contains(kuralNumber)) return;

    state = state.copyWith(
      readKuralNumbers: {...state.readKuralNumbers, kuralNumber},
    );
    try {
      await ref.read(databaseServiceProvider).markKuralAsRead(kuralNumber);
    } catch (_) {
      // Ignore if SQLite is not initialized (e.g. in unit tests).
    }
  }

  Future<void> _persistAndNotify(ProfileState next) async {
    state = next;
    try {
      await ref.read(databaseServiceProvider).saveProfile(next.toMap());
    } catch (_) {
      // Ignore if SQLite is not initialized (e.g. in unit tests).
    }
  }
}

final profileProvider = NotifierProvider<ProfileNotifier, ProfileState>(
  ProfileNotifier.new,
);
