import 'kural.dart';

class KuralSearchResponse {
  final List<Kural> results;
  final int total;
  final int page;
  final int limit;

  const KuralSearchResponse({
    required this.results,
    required this.total,
    required this.page,
    required this.limit,
  });

  bool get hasMore => page * limit < total;

  factory KuralSearchResponse.fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'] as List<dynamic>? ?? const [];
    return KuralSearchResponse(
      results: rawResults
          .whereType<Map>()
          .map((item) => Kural.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
      total: (json['total'] as num? ?? 0).toInt(),
      page: (json['page'] as num? ?? 1).toInt(),
      limit: (json['limit'] as num? ?? 10).toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'results': results.map((k) => k.toJson()).toList(),
      'total': total,
      'page': page,
      'limit': limit,
    };
  }
}
