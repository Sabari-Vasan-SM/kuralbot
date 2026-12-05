class Section {
  final int id;
  final Map<String, String> names;
  final int firstKural;
  final int lastKural;

  const Section({
    required this.id,
    required this.names,
    required this.firstKural,
    required this.lastKural,
  });

  String get ta => names['ta'] ?? '';
  String get en => names['en'] ?? '';

  factory Section.fromJson(Map<String, dynamic> json) {
    final rawNames = json['names'] as Map<String, dynamic>? ?? const {};
    return Section(
      id: (json['id'] as num).toInt(),
      names: rawNames.map((key, value) => MapEntry(key, value.toString())),
      firstKural: (json['firstKural'] as num).toInt(),
      lastKural: (json['lastKural'] as num).toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'names': names,
      'firstKural': firstKural,
      'lastKural': lastKural,
    };
  }
}
