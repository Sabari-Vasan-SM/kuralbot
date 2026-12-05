import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_exception.dart';
import '../../core/network/dio_client.dart';
import '../../core/storage/hive_service.dart';
import '../models/chapter.dart';
import '../models/kural.dart';
import '../models/kural_search_response.dart';
import '../models/section.dart';

class KuralRepository {
  final DioClient _dioClient;
  final HiveService _hiveService;

  const KuralRepository(this._dioClient, this._hiveService);

  Future<Kural> getKuralByNumber(int number) async {
    final cacheKey = number.toString();
    final cached = _hiveService.getJsonMap(
      HiveService.kuralCacheBoxName,
      cacheKey,
    );
    if (cached != null) {
      return Kural.fromJson(cached);
    }

    final response = await _dioClient.get<Map<String, dynamic>>('/kural/$number');
    final data = response.data;
    if (data == null) {
      throw const ApiException(message: 'Empty response for Kural.');
    }
    final kural = Kural.fromJson(data);
    await _cacheKural(kural);
    return kural;
  }

  Future<Kural> getDailyKural() async {
    final todayKey = 'daily_${_todayDateString()}';
    const latestKey = 'daily_latest';

    try {
      final response = await _dioClient.get<Map<String, dynamic>>('/daily');
      final data = response.data;
      if (data == null) {
        throw const ApiException(message: 'Empty response for daily Kural.');
      }
      final kural = Kural.fromJson(data);
      final json = kural.toJson();
      await _hiveService.putJson(HiveService.kuralCacheBoxName, todayKey, json);
      await _hiveService.putJson(HiveService.kuralCacheBoxName, latestKey, json);
      await _cacheKural(kural);
      return kural;
    } on ApiException {
      final todayCached = _hiveService.getJsonMap(
        HiveService.kuralCacheBoxName,
        todayKey,
      );
      if (todayCached != null) {
        return Kural.fromJson(todayCached);
      }
      final latestCached = _hiveService.getJsonMap(
        HiveService.kuralCacheBoxName,
        latestKey,
      );
      if (latestCached != null) {
        return Kural.fromJson(latestCached);
      }
      rethrow;
    }
  }

  Future<Kural> getRandomKural({int? sectionId, int? chapterId}) async {
    final queryParams = <String, dynamic>{
      'section': ?sectionId,
      'chapter': ?chapterId,
    };

    final response = await _dioClient.get<Map<String, dynamic>>(
      '/random',
      queryParameters: queryParams.isEmpty ? null : queryParams,
    );
    final data = response.data;
    if (data == null) {
      throw const ApiException(message: 'Empty response for random Kural.');
    }
    final kural = Kural.fromJson(data);
    await _cacheKural(kural);
    return kural;
  }

  Future<List<Section>> getSections() async {
    const cacheKey = 'sections';
    final cached = _hiveService.getJsonList(
      HiveService.taxonomyCacheBoxName,
      cacheKey,
    );
    if (cached != null && cached.isNotEmpty) {
      return cached.map(Section.fromJson).toList();
    }

    final response = await _dioClient.get<Map<String, dynamic>>('/sections');
    final data = response.data;
    final rawSections = data?['sections'] as List<dynamic>? ?? const [];
    final sections = rawSections
        .whereType<Map>()
        .map((e) => Section.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    await _hiveService.putJson(
      HiveService.taxonomyCacheBoxName,
      cacheKey,
      sections.map((s) => s.toJson()).toList(),
    );
    return sections;
  }

  Future<List<Chapter>> getChapters({int? sectionId}) async {
    final cacheKey = sectionId == null ? 'chapters_all' : 'chapters_$sectionId';
    final cached = _hiveService.getJsonList(
      HiveService.taxonomyCacheBoxName,
      cacheKey,
    );
    if (cached != null && cached.isNotEmpty) {
      return cached.map(Chapter.fromJson).toList();
    }

    final response = await _dioClient.get<Map<String, dynamic>>(
      '/chapters',
      queryParameters: sectionId != null ? {'section': sectionId} : null,
    );
    final data = response.data;
    final rawChapters = data?['chapters'] as List<dynamic>? ?? const [];
    final chapters = rawChapters
        .whereType<Map>()
        .map((e) => Chapter.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    await _hiveService.putJson(
      HiveService.taxonomyCacheBoxName,
      cacheKey,
      chapters.map((c) => c.toJson()).toList(),
    );
    return chapters;
  }

  Future<List<Kural>> getKuralsByChapter(int chapterId) async {
    final cacheKey = 'chapter_kurals_$chapterId';
    try {
      final response = await _dioClient.get<Map<String, dynamic>>(
        '/kural',
        queryParameters: {
          'chapter': chapterId,
          'page': 1,
          'limit': 10,
        },
      );
      final data = response.data;
      if (data == null) {
        throw const ApiException(message: 'Empty response for chapter Kurals.');
      }
      final parsed = KuralSearchResponse.fromJson(data);
      for (final kural in parsed.results) {
        await _cacheKural(kural);
      }
      await _hiveService.putJson(
        HiveService.kuralCacheBoxName,
        cacheKey,
        parsed.results.map((k) => k.toJson()).toList(),
      );
      return parsed.results;
    } on ApiException {
      final cached = _hiveService.getJsonList(
        HiveService.kuralCacheBoxName,
        cacheKey,
      );
      if (cached != null) {
        return cached.map(Kural.fromJson).toList();
      }
      rethrow;
    }
  }

  Future<KuralSearchResponse> searchKurals({
    required String query,
    int page = 1,
    int limit = 20,
    int? sectionId,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return KuralSearchResponse(
        results: const [],
        total: 0,
        page: page,
        limit: limit,
      );
    }

    final parsedNumber = int.tryParse(trimmed);
    if (parsedNumber != null && parsedNumber >= 1 && parsedNumber <= 1330) {
      final kural = await getKuralByNumber(parsedNumber);
      return KuralSearchResponse(
        results: [kural],
        total: 1,
        page: 1,
        limit: 1,
      );
    }

    final expandedQuery = _expandQuery(trimmed);
    final clampedLimit = limit.clamp(1, 100);
    final queryParams = <String, dynamic>{
      'q': expandedQuery,
      'page': page,
      'limit': clampedLimit,
      'section': ?sectionId,
    };

    final response = await _dioClient.get<Map<String, dynamic>>(
      '/kural',
      queryParameters: queryParams,
    );
    final data = response.data;
    if (data == null) {
      throw const ApiException(message: 'Empty search response.');
    }

    final searchResponse = KuralSearchResponse.fromJson(data);
    for (final kural in searchResponse.results) {
      await _cacheKural(kural);
    }
    return searchResponse;
  }

  Future<void> _cacheKural(Kural kural) async {
    await _hiveService.putJson(
      HiveService.kuralCacheBoxName,
      kural.number.toString(),
      kural.toJson(),
    );
  }

  String _todayDateString() {
    final now = DateTime.now();
    final year = now.year.toString().padLeft(4, '0');
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  String _expandQuery(String query) {
    final isAscii = RegExp(r'^[\x00-\x7F]+$').hasMatch(query);
    if (!isAscii) return query;

    final lower = query.toLowerCase();
    final capitalized = _capitalizeFirst(lower);
    final titleCase = _toTitleCase(lower);

    final variants = <String>{
      query,
      lower,
      capitalized,
      titleCase,
    };
    return variants.join(',');
  }

  String _capitalizeFirst(String input) {
    if (input.isEmpty) return input;
    return input[0].toUpperCase() + input.substring(1);
  }

  String _toTitleCase(String input) {
    return input
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .map(_capitalizeFirst)
        .join(' ');
  }
}

final kuralRepositoryProvider = Provider<KuralRepository>(
  (ref) => KuralRepository(
    ref.watch(dioClientProvider),
    ref.watch(hiveServiceProvider),
  ),
);
