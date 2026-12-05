import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralbot/core/network/api_exception.dart';
import 'package:kuralbot/core/network/dio_client.dart';
import 'package:kuralbot/core/storage/hive_service.dart';
import 'package:kuralbot/data/repositories/kural_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockDioClient extends Mock implements DioClient {}

class MockHiveService extends Mock implements HiveService {}

Map<String, dynamic> _sampleKuralJson(int number) => {
      'number': number,
      'section': {
        'id': 1,
        'names': {'ta': 'அறத்துப்பால்', 'en': 'Virtue'},
      },
      'chapter': {
        'id': 1,
        'names': {'ta': 'கடவுள் வாழ்த்து', 'en': 'The Praise of God'},
      },
      'kural': [
        'அகர முதல எழுத்தெல்லாம் ஆதி',
        'பகவன் முதற்றே உலகு.',
      ],
      'transliteration': [
        'Agara Mudhala Ezhuthellaam Aadhi',
        'Bagavan Mudhatre Ulagu.',
      ],
      'meaning': {
        'ta_mu_va': 'மு.வ விளக்கம்',
        'ta_salamon': 'சாலமன் விளக்கம்',
        'ta_kalaignar': 'கலைஞர் விளக்கம்',
        'en': 'English translation',
        'en_modern': 'Modern takeaway',
      },
    };

Response<Map<String, dynamic>> _okResponse(
  String path,
  Map<String, dynamic> data,
) {
  return Response<Map<String, dynamic>>(
    requestOptions: RequestOptions(path: path),
    statusCode: 200,
    data: data,
  );
}

void main() {
  late MockDioClient mockDioClient;
  late MockHiveService mockHiveService;
  late KuralRepository repository;

  setUp(() {
    mockDioClient = MockDioClient();
    mockHiveService = MockHiveService();
    repository = KuralRepository(mockDioClient, mockHiveService);

    when(
      () => mockHiveService.putJson(any(), any(), any()),
    ).thenAnswer((_) async {});
  });

  group('KuralRepository.getKuralByNumber', () {
    test('returns cached Kural without calling DioClient.get when present in kural_cache', () async {
      final cachedJson = _sampleKuralJson(1);
      when(
        () => mockHiveService.getJsonMap(HiveService.kuralCacheBoxName, '1'),
      ).thenReturn(cachedJson);

      final result = await repository.getKuralByNumber(1);

      expect(result.number, 1);
      expect(result.kural.first, 'அகர முதல எழுத்தெல்லாம் ஆதி');
      verify(
        () => mockHiveService.getJsonMap(HiveService.kuralCacheBoxName, '1'),
      ).called(1);
      verifyNever(
        () => mockDioClient.get<Map<String, dynamic>>(
          any(),
          queryParameters: any(named: 'queryParameters'),
          options: any(named: 'options'),
        ),
      );
    });

    test('fetches from /kural/1 and caches when not in cache', () async {
      final remoteJson = _sampleKuralJson(1);
      when(
        () => mockHiveService.getJsonMap(HiveService.kuralCacheBoxName, '1'),
      ).thenReturn(null);
      when(
        () => mockDioClient.get<Map<String, dynamic>>('/kural/1'),
      ).thenAnswer((_) async => _okResponse('/kural/1', remoteJson));

      final result = await repository.getKuralByNumber(1);

      expect(result.number, 1);
      verify(
        () => mockDioClient.get<Map<String, dynamic>>('/kural/1'),
      ).called(1);
      verify(
        () => mockHiveService.putJson(
          HiveService.kuralCacheBoxName,
          '1',
          any(),
        ),
      ).called(1);
    });
  });

  group('KuralRepository.searchKurals', () {
    test('searchKurals(query: "42") calls /kural/42 instead of /kural?q=42', () async {
      final kural42Json = _sampleKuralJson(42);
      when(
        () => mockHiveService.getJsonMap(HiveService.kuralCacheBoxName, '42'),
      ).thenReturn(null);
      when(
        () => mockDioClient.get<Map<String, dynamic>>('/kural/42'),
      ).thenAnswer((_) async => _okResponse('/kural/42', kural42Json));

      final response = await repository.searchKurals(query: '42');

      expect(response.total, 1);
      expect(response.results.length, 1);
      expect(response.results.first.number, 42);
      verify(
        () => mockDioClient.get<Map<String, dynamic>>('/kural/42'),
      ).called(1);
      verifyNever(
        () => mockDioClient.get<Map<String, dynamic>>(
          '/kural',
          queryParameters: any(named: 'queryParameters'),
          options: any(named: 'options'),
        ),
      );
    });

    test('searchKurals(query: "virtue", limit: 200) clamps limit to 100 and includes case variants in q', () async {
      when(
        () => mockDioClient.get<Map<String, dynamic>>(
          '/kural',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer(
        (_) async => _okResponse('/kural', {
          'results': [_sampleKuralJson(1)],
          'total': 1,
          'page': 1,
          'limit': 100,
        }),
      );

      final response = await repository.searchKurals(
        query: 'virtue',
        limit: 200,
      );

      expect(response.results.length, 1);

      final captured = verify(
        () => mockDioClient.get<Map<String, dynamic>>(
          '/kural',
          queryParameters: captureAny(named: 'queryParameters'),
        ),
      ).captured.single as Map<String, dynamic>;

      expect(captured['limit'], 100);
      expect(captured['page'], 1);
      final q = captured['q'] as String;
      final variants = q.split(',');
      expect(variants, containsAll(['virtue', 'Virtue']));
    });
  });

  group('KuralRepository.getDailyKural', () {
    test('falls back to cached daily_latest when DioClient.get throws ApiException', () async {
      final cachedDailyJson = _sampleKuralJson(7);
      when(
        () => mockDioClient.get<Map<String, dynamic>>('/daily'),
      ).thenThrow(
        const ApiException(
          message: 'No internet connection.',
          isNetworkError: true,
        ),
      );
      when(
        () => mockHiveService.getJsonMap(
          HiveService.kuralCacheBoxName,
          any(that: startsWith('daily_')),
        ),
      ).thenReturn(null);
      when(
        () => mockHiveService.getJsonMap(
          HiveService.kuralCacheBoxName,
          'daily_latest',
        ),
      ).thenReturn(cachedDailyJson);

      final result = await repository.getDailyKural();

      expect(result.number, 7);
      verify(
        () => mockHiveService.getJsonMap(
          HiveService.kuralCacheBoxName,
          'daily_latest',
        ),
      ).called(1);
    });
  });
}
