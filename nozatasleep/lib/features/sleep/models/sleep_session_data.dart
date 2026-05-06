class SleepSessionData {
  const SleepSessionData({
    required this.id,
    required this.startedAt,
    required this.status,
    this.soundscapeId,
    this.soundscapeName,
    this.endedAt,
    this.durationMinutes,
    this.qualityScore,
    this.qualityLabel,
  });

  final int id;
  final DateTime startedAt;
  final String status;
  final int? soundscapeId;
  final String? soundscapeName;
  final DateTime? endedAt;
  final int? durationMinutes;
  final int? qualityScore;
  final String? qualityLabel;

  bool get isActive => status.toLowerCase() == 'active' && endedAt == null;

  factory SleepSessionData.fromJson(Map<String, dynamic> json) {
    return SleepSessionData(
      id: _toInt(json['id']),
      startedAt:
          DateTime.tryParse((json['startedAt'] as String?) ?? '') ??
          DateTime.now(),
      status: (json['status'] as String?) ?? 'unknown',
      soundscapeId: _toNullableInt(json['soundscapeId']),
      soundscapeName: (json['soundscapeName'] as String?)?.trim(),
      endedAt: DateTime.tryParse((json['endedAt'] as String?) ?? ''),
      durationMinutes: _toNullableInt(json['durationMinutes']),
      qualityScore: _toNullableInt(json['qualityScore']),
      qualityLabel: (json['qualityLabel'] as String?)?.trim(),
    );
  }
}

int _toInt(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is double) {
    return value.round();
  }
  if (value is String) {
    return int.tryParse(value) ?? 0;
  }
  return 0;
}

int? _toNullableInt(Object? value) {
  if (value == null) {
    return null;
  }
  if (value is int) {
    return value;
  }
  if (value is double) {
    return value.round();
  }
  if (value is String) {
    return int.tryParse(value);
  }
  return null;
}
