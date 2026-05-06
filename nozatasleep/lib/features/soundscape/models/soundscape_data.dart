class SoundscapeData {
  const SoundscapeData({
    required this.id,
    required this.name,
    required this.category,
    this.durationSeconds,
    this.fileUrl,
  });

  final int id;
  final String name;
  final String category;
  final int? durationSeconds;
  final String? fileUrl;

  factory SoundscapeData.fromJson(Map<String, dynamic> json) {
    return SoundscapeData(
      id: _toInt(json['id']),
      name: (json['name'] as String?)?.trim() ?? '',
      category: (json['category'] as String?)?.trim() ?? '',
      durationSeconds: _toNullableInt(json['durationSeconds']),
      fileUrl: (json['fileUrl'] as String?)?.trim(),
    );
  }
}

class SoundscapeRecommendation {
  const SoundscapeRecommendation({
    required this.id,
    required this.name,
    required this.category,
    required this.reason,
    this.fileUrl,
  });

  final int id;
  final String name;
  final String category;
  final String reason;
  final String? fileUrl;

  factory SoundscapeRecommendation.fromJson(Map<String, dynamic> json) {
    return SoundscapeRecommendation(
      id: _toInt(json['id']),
      name: (json['name'] as String?)?.trim() ?? '',
      category: (json['category'] as String?)?.trim() ?? '',
      reason: (json['reason'] as String?)?.trim() ?? '',
      fileUrl: (json['fileUrl'] as String?)?.trim(),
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
