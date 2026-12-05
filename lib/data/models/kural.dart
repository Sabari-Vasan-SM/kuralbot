class TaxonomyReference {
  final int id;
  final Map<String, String> names;

  const TaxonomyReference({
    required this.id,
    required this.names,
  });

  String get ta => names['ta'] ?? '';
  String get en => names['en'] ?? '';

  factory TaxonomyReference.fromJson(Map<String, dynamic> json) {
    final rawNames = json['names'] as Map<String, dynamic>? ?? const {};
    return TaxonomyReference(
      id: (json['id'] as num).toInt(),
      names: rawNames.map((key, value) => MapEntry(key, value.toString())),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'names': names,
    };
  }
}

class Meaning {
  final String taMuVa;
  final String taSalamon;
  final String taKalaignar;
  final String en;
  final String enModern;

  const Meaning({
    required this.taMuVa,
    required this.taSalamon,
    required this.taKalaignar,
    required this.en,
    required this.enModern,
  });

  factory Meaning.fromJson(Map<String, dynamic> json) {
    return Meaning(
      taMuVa: json['ta_mu_va'] as String? ?? '',
      taSalamon: json['ta_salamon'] as String? ?? '',
      taKalaignar: json['ta_kalaignar'] as String? ?? '',
      en: json['en'] as String? ?? '',
      enModern: json['en_modern'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ta_mu_va': taMuVa,
      'ta_salamon': taSalamon,
      'ta_kalaignar': taKalaignar,
      'en': en,
      'en_modern': enModern,
    };
  }
}

class Kural {
  final int number;
  final TaxonomyReference section;
  final TaxonomyReference chapter;
  final List<String> kural;
  final List<String> transliteration;
  final Meaning meaning;

  const Kural({
    required this.number,
    required this.section,
    required this.chapter,
    required this.kural,
    required this.transliteration,
    required this.meaning,
  });

  factory Kural.fromJson(Map<String, dynamic> json) {
    return Kural(
      number: (json['number'] as num).toInt(),
      section: TaxonomyReference.fromJson(
        Map<String, dynamic>.from(json['section'] as Map),
      ),
      chapter: TaxonomyReference.fromJson(
        Map<String, dynamic>.from(json['chapter'] as Map),
      ),
      kural: (json['kural'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      transliteration: (json['transliteration'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      meaning: Meaning.fromJson(
        Map<String, dynamic>.from(json['meaning'] as Map? ?? const {}),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'number': number,
      'section': section.toJson(),
      'chapter': chapter.toJson(),
      'kural': kural,
      'transliteration': transliteration,
      'meaning': meaning.toJson(),
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Kural &&
          runtimeType == other.runtimeType &&
          number == other.number;

  @override
  int get hashCode => number.hashCode;
}
