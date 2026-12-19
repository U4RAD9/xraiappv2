class PaginatedResponse<T> {
  const PaginatedResponse({
    required this.count,
    required this.next,
    required this.previous,
    required this.totalPages,
    required this.currentPage,
    required this.results,
  });

  final int count;
  final String? next;
  final String? previous;
  final int totalPages;
  final int currentPage;
  final List<T> results;

  factory PaginatedResponse.fromJson(
    Object? value,
    T Function(Object? value) parseItem,
  ) {
    if (value is! Map) {
      throw const FormatException(
        'Paginated response field "response" must be an object.',
      );
    }
    final results = value['results'];
    return PaginatedResponse<T>(
      count: _safeInt(value['count']),
      next: _safeString(value['next']),
      previous: _safeString(value['previous']),
      totalPages: _safeInt(value['total_pages'], fallback: 1),
      currentPage: _safeInt(value['current_page'], fallback: 1),
      results: results is List
          ? results.map(parseItem).toList(growable: false)
          : const [],
    );
  }
}

int _safeInt(Object? value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num && value.isFinite) return value.toInt();
  if (value is String) {
    final parsed = num.tryParse(value);
    if (parsed != null && parsed.isFinite) return parsed.toInt();
  }
  return fallback;
}

String? _safeString(Object? value) {
  if (value is String) return value;
  if (value is num || value is bool) return value.toString();
  return null;
}
