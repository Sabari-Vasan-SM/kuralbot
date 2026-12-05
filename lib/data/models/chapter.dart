class Chapter {
  final int id;
  final int sectionId;
  final Map<String, String> names;
  final int firstKural;
  final int lastKural;

  const Chapter({
    required this.id,
    required this.sectionId,
    required this.names,
    required this.firstKural,
    required this.lastKural,
  });

  String get ta => names['ta'] ?? '';
  String get en => names['en'] ?? '';

  factory Chapter.fromJson(Map<String, dynamic> json) {
    final rawNames = json['names'] as Map<String, dynamic>? ?? const {};
    return Chapter(
      id: (json['id'] as num).toInt(),
      sectionId: (json['sectionId'] as num).toInt(),
      names: rawNames.map((key, value) => MapEntry(key, value.toString())),
      firstKural: (json['firstKural'] as num).toInt(),
      lastKural: (json['lastKural'] as num).toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sectionId': sectionId,
      'names': names,
      'firstKural': firstKural,
      'lastKural': lastKural,
    };
  }
}
