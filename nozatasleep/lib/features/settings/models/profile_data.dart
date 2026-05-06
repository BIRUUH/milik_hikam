class ProfileData {
  const ProfileData({required this.user, required this.settings});

  final AppUser user;
  final UserSettings settings;

  factory ProfileData.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'] as Map<String, dynamic>? ?? <String, dynamic>{};
    final settingsJson =
        json['settings'] as Map<String, dynamic>? ?? <String, dynamic>{};
    return ProfileData(
      user: AppUser.fromJson(userJson),
      settings: UserSettings.fromJson(settingsJson),
    );
  }
}

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.username,
    this.avatarUrl,
  });

  final int id;
  final String name;
  final String email;
  final String? username;
  final String? avatarUrl;

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: _toInt(json['id']),
      name: (json['name'] as String?)?.trim() ?? '',
      email: (json['email'] as String?)?.trim() ?? '',
      username: (json['username'] as String?)?.trim(),
      avatarUrl: (json['avatarUrl'] as String?)?.trim(),
    );
  }
}

class UserSettings {
  const UserSettings({
    required this.notificationsEnabled,
    required this.theme,
    required this.alarmVolume,
    required this.preferredBedtime,
    required this.wakeWindowStart,
    required this.wakeWindowEnd,
    required this.targetSleepHours,
  });

  final bool notificationsEnabled;
  final String theme;
  final double alarmVolume;
  final String preferredBedtime;
  final String wakeWindowStart;
  final String wakeWindowEnd;
  final double targetSleepHours;

  factory UserSettings.fromJson(Map<String, dynamic> json) {
    return UserSettings(
      notificationsEnabled: json['notificationsEnabled'] == true,
      theme: (json['theme'] as String?)?.trim() ?? 'dark',
      alarmVolume: _toDouble(json['alarmVolume'], fallback: 0.7),
      preferredBedtime:
          (json['preferredBedtime'] as String?)?.trim() ?? '22:30',
      wakeWindowStart: (json['wakeWindowStart'] as String?)?.trim() ?? '06:00',
      wakeWindowEnd: (json['wakeWindowEnd'] as String?)?.trim() ?? '07:00',
      targetSleepHours: _toDouble(json['targetSleepHours'], fallback: 8),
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

double _toDouble(Object? value, {required double fallback}) {
  if (value is double) {
    return value;
  }
  if (value is int) {
    return value.toDouble();
  }
  if (value is String) {
    return double.tryParse(value) ?? fallback;
  }
  return fallback;
}
