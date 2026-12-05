import 'package:flutter_test/flutter_test.dart';
import 'package:kuralbot/data/models/chapter.dart';
import 'package:kuralbot/data/models/kural.dart';
import 'package:kuralbot/data/models/kural_search_response.dart';
import 'package:kuralbot/data/models/section.dart';

void main() {
  group('Kural model', () {
    final sampleJson = <String, dynamic>{
      'number': 1,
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
        'ta_mu_va': 'எழுத்துக்கள் எல்லாம் அகரத்தை அடிப்படையாகக் கொண்டிருக்கின்றன.',
        'ta_salamon': 'எழுத்துக்கள் எல்லாம் அகரத்தில் தொடங்குகின்றன.',
        'ta_kalaignar': 'அகரம் எழுத்துக்களுக்கு முதன்மை.',
        'en': 'As the letter A is the first of all letters, so the eternal God is first in the world.',
        'en_modern': 'Just as A leads the alphabet, the Creator stands first in the cosmos.',
      },
    };

    test('fromJson parses all fields accurately', () {
      final kural = Kural.fromJson(sampleJson);

      expect(kural.number, 1);
      expect(kural.section.id, 1);
      expect(kural.section.ta, 'அறத்துப்பால்');
      expect(kural.section.en, 'Virtue');
      expect(kural.chapter.id, 1);
      expect(kural.chapter.ta, 'கடவுள் வாழ்த்து');
      expect(kural.chapter.en, 'The Praise of God');
      expect(kural.kural, [
        'அகர முதல எழுத்தெல்லாம் ஆதி',
        'பகவன் முதற்றே உலகு.',
      ]);
      expect(kural.transliteration, [
        'Agara Mudhala Ezhuthellaam Aadhi',
        'Bagavan Mudhatre Ulagu.',
      ]);
      expect(
        kural.meaning.taMuVa,
        'எழுத்துக்கள் எல்லாம் அகரத்தை அடிப்படையாகக் கொண்டிருக்கின்றன.',
      );
      expect(
        kural.meaning.taSalamon,
        'எழுத்துக்கள் எல்லாம் அகரத்தில் தொடங்குகின்றன.',
      );
      expect(
        kural.meaning.taKalaignar,
        'அகரம் எழுத்துக்களுக்கு முதன்மை.',
      );
      expect(
        kural.meaning.en,
        'As the letter A is the first of all letters, so the eternal God is first in the world.',
      );
      expect(
        kural.meaning.enModern,
        'Just as A leads the alphabet, the Creator stands first in the cosmos.',
      );
    });

    test('toJson serializes back to equivalent JSON and supports equality', () {
      final kural = Kural.fromJson(sampleJson);
      final serialized = kural.toJson();
      final roundTrip = Kural.fromJson(serialized);

      expect(serialized, sampleJson);
      expect(roundTrip, equals(kural));
      expect(roundTrip.hashCode, equals(kural.hashCode));
    });
  });

  group('Section model', () {
    test('fromJson and toJson work as expected', () {
      final json = <String, dynamic>{
        'id': 1,
        'names': {'ta': 'அறத்துப்பால்', 'en': 'Virtue'},
        'firstKural': 1,
        'lastKural': 380,
      };

      final section = Section.fromJson(json);

      expect(section.id, 1);
      expect(section.ta, 'அறத்துப்பால்');
      expect(section.en, 'Virtue');
      expect(section.firstKural, 1);
      expect(section.lastKural, 380);
      expect(section.toJson(), json);
    });
  });

  group('Chapter model', () {
    test('fromJson and toJson work as expected', () {
      final json = <String, dynamic>{
        'id': 2,
        'sectionId': 1,
        'names': {'ta': 'வான்சிறப்பு', 'en': 'The Blessing of Rain'},
        'firstKural': 11,
        'lastKural': 20,
      };

      final chapter = Chapter.fromJson(json);

      expect(chapter.id, 2);
      expect(chapter.sectionId, 1);
      expect(chapter.ta, 'வான்சிறப்பு');
      expect(chapter.en, 'The Blessing of Rain');
      expect(chapter.firstKural, 11);
      expect(chapter.lastKural, 20);
      expect(chapter.toJson(), json);
    });
  });

  group('KuralSearchResponse model', () {
    Map<String, dynamic> kuralJson(int number) => {
          'number': number,
          'section': {
            'id': 1,
            'names': {'ta': 'அறத்துப்பால்', 'en': 'Virtue'},
          },
          'chapter': {
            'id': 1,
            'names': {'ta': 'கடவுள் வாழ்த்து', 'en': 'The Praise of God'},
          },
          'kural': ['line 1', 'line 2'],
          'transliteration': ['t1', 't2'],
          'meaning': {
            'ta_mu_va': 'ta',
            'ta_salamon': 'ta2',
            'ta_kalaignar': 'ta3',
            'en': 'en',
            'en_modern': 'enModern',
          },
        };

    test('fromJson parses results and computes hasMore when more pages exist', () {
      final response = KuralSearchResponse.fromJson({
        'results': [kuralJson(1), kuralJson(2)],
        'total': 25,
        'page': 1,
        'limit': 10,
      });

      expect(response.results.length, 2);
      expect(response.results.first.number, 1);
      expect(response.total, 25);
      expect(response.page, 1);
      expect(response.limit, 10);
      expect(response.hasMore, isTrue);
    });

    test('hasMore is false on last page or exact boundary', () {
      final lastPage = KuralSearchResponse.fromJson({
        'results': [kuralJson(21)],
        'total': 25,
        'page': 3,
        'limit': 10,
      });
      expect(lastPage.hasMore, isFalse);

      final exactBoundary = KuralSearchResponse.fromJson({
        'results': [kuralJson(1)],
        'total': 10,
        'page': 1,
        'limit': 10,
      });
      expect(exactBoundary.hasMore, isFalse);
    });
  });
}
