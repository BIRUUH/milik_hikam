class JournalNote {
  const JournalNote({
    required this.id,
    required this.userId,
    required this.dreamText,
    this.sleepSessionId,
    this.title,
    this.mood,
    this.voiceNoteUrl,
    this.wokeUpAt,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final int userId;
  final int? sleepSessionId;
  final String? title;
  final String dreamText;
  final String? mood;
  final String? voiceNoteUrl;
  final DateTime? wokeUpAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory JournalNote.fromJson(Map<String, dynamic> json) {
    return JournalNote(
      id: _toInt(json['id']),
      userId: _toInt(json['userId']),
      sleepSessionId: _toNullableInt(json['sleepSessionId']),
      title: (json['title'] as String?)?.trim(),
      dreamText: (json['dreamText'] as String?)?.trim() ?? '',
      mood: (json['mood'] as String?)?.trim(),
      voiceNoteUrl: (json['voiceNoteUrl'] as String?)?.trim(),
      wokeUpAt: _toDateTime(json['wokeUpAt']),
      createdAt: _toDateTime(json['createdAt']),
      updatedAt: _toDateTime(json['updatedAt']),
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

DateTime? _toDateTime(Object? value) {
  if (value is String) {
    return DateTime.tryParse(value);
  }
  return null;
}
