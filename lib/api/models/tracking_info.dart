class TrackingMarker {
  const TrackingMarker({
    this.latitude = 0,
    this.longitude = 0,
    this.timestamp = '',
  });

  final double latitude;
  final double longitude;
  final String timestamp;
}

class TrackingInfo {
  const TrackingInfo({
    this.markers = const [],
    this.isCompleted = false,
    this.status = '',
  });

  final List<TrackingMarker> markers;
  final bool isCompleted;
  final String status;

  factory TrackingInfo.fromJson(Object? value) {
    if (value is! Map) return const TrackingInfo();
    final json = Map<String, Object?>.from(value);
    final markerValues = json['Markers'];
    final markers = markerValues is List
        ? [
            for (final marker in markerValues)
              if (marker is Map) _marker(Map<String, Object?>.from(marker)),
          ]
        : const <TrackingMarker>[];
    return TrackingInfo(
      markers: markers,
      isCompleted: _bool(json['is_completed']),
      status: _string(json['status']),
    );
  }

  static TrackingMarker _marker(Map<String, Object?> json) => TrackingMarker(
    latitude: _double(json['latitude']),
    longitude: _double(json['longitude']),
    timestamp: _string(json['timestamp']),
  );
}

double _double(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}

bool _bool(Object? value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) return value.toLowerCase() == 'true';
  return false;
}

String _string(Object? value) => value is String ? value : '';
