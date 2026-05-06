import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class AuthApiException implements Exception {
  const AuthApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthResponse {
  const AuthResponse({
    required this.token,
    required this.expiresAt,
    required this.userName,
    required this.email,
  });

  final String token;
  final String? expiresAt;
  final String userName;
  final String email;

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    final user = (json['user'] as Map<String, dynamic>? ?? <String, dynamic>{});
    return AuthResponse(
      token: (json['token'] as String?) ?? '',
      expiresAt: json['expiresAt'] as String?,
      userName: (user['name'] as String?) ?? '',
      email: (user['email'] as String?) ?? '',
    );
  }
}

class AuthApiClient {
  AuthApiClient({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = (baseUrl ?? _resolveBaseUrl()).trim();

  final http.Client _client;
  final String _baseUrl;

  Future<AuthResponse> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final body = await _post(
      path: '/api/auth/signup',
      payload: <String, dynamic>{
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'password': password,
      },
    );

    return AuthResponse.fromJson(body);
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    final body = await _post(
      path: '/api/auth/signin',
      payload: <String, dynamic>{
        'email': email.trim().toLowerCase(),
        'password': password,
      },
    );

    return AuthResponse.fromJson(body);
  }

  Future<Map<String, dynamic>> getMyProfile({required String token}) async {
    return _get(path: '/api/auth/me', bearerToken: token);
  }

  Future<void> logout({required String token}) async {
    await _post(
      path: '/api/auth/logout',
      payload: const <String, dynamic>{},
      bearerToken: token,
    );
  }

  Future<Map<String, dynamic>> getDashboard({
    required String token,
    int rangeDays = 7,
  }) async {
    final safeRangeDays = rangeDays.clamp(7, 30);
    return _get(
      path: '/api/dashboard?rangeDays=$safeRangeDays',
      bearerToken: token,
    );
  }

  Future<Map<String, dynamic>> getActiveSleepSession({
    required String token,
  }) async {
    return _get(path: '/api/sleep-sessions/active', bearerToken: token);
  }

  Future<Map<String, dynamic>> getJournal({
    required String token,
    int limit = 20,
  }) async {
    final safeLimit = limit.clamp(1, 100);
    return _get(path: '/api/journal?limit=$safeLimit', bearerToken: token);
  }

  Future<Map<String, dynamic>> createJournalEntry({
    required String token,
    required String dreamText,
    String? title,
    String? mood,
    String? voiceNoteUrl,
    DateTime? wokeUpAt,
    int? sleepSessionId,
  }) async {
    final payload = <String, dynamic>{'dreamText': dreamText.trim()};
    if (title != null) {
      payload['title'] = title.trim();
    }
    if (mood != null) {
      payload['mood'] = mood.trim();
    }
    if (voiceNoteUrl != null) {
      payload['voiceNoteUrl'] = voiceNoteUrl.trim();
    }
    if (wokeUpAt != null) {
      payload['wokeUpAt'] = wokeUpAt.toIso8601String();
    }
    if (sleepSessionId != null) {
      payload['sleepSessionId'] = sleepSessionId;
    }

    return _post(path: '/api/journal', payload: payload, bearerToken: token);
  }

  Future<Map<String, dynamic>> updateJournalEntry({
    required String token,
    required int noteId,
    String? title,
    String? dreamText,
    String? mood,
    String? voiceNoteUrl,
    DateTime? wokeUpAt,
    bool clearWokeUpAt = false,
  }) async {
    final payload = <String, dynamic>{};
    if (title != null) {
      payload['title'] = title.trim();
    }
    if (dreamText != null) {
      payload['dreamText'] = dreamText.trim();
    }
    if (mood != null) {
      payload['mood'] = mood.trim();
    }
    if (voiceNoteUrl != null) {
      payload['voiceNoteUrl'] = voiceNoteUrl.trim();
    }
    if (clearWokeUpAt) {
      payload['wokeUpAt'] = '';
    } else if (wokeUpAt != null) {
      payload['wokeUpAt'] = wokeUpAt.toIso8601String();
    }

    return _patch(
      path: '/api/journal/$noteId',
      payload: payload,
      bearerToken: token,
    );
  }

  Future<void> deleteJournalEntry({
    required String token,
    required int noteId,
  }) async {
    await _delete(path: '/api/journal/$noteId', bearerToken: token);
  }

  Future<Map<String, dynamic>> getProfile({required String token}) async {
    return _get(path: '/api/profile', bearerToken: token);
  }

  Future<Map<String, dynamic>> updateProfile({
    required String token,
    String? name,
    String? username,
    String? avatarUrl,
  }) async {
    final payload = <String, dynamic>{};
    if (name != null) {
      payload['name'] = name.trim();
    }
    if (username != null) {
      payload['username'] = username.trim();
    }
    if (avatarUrl != null) {
      payload['avatarUrl'] = avatarUrl.trim();
    }
    return _patch(path: '/api/profile', payload: payload, bearerToken: token);
  }

  Future<Map<String, dynamic>> getSettings({required String token}) async {
    return _get(path: '/api/settings', bearerToken: token);
  }

  Future<Map<String, dynamic>> updateSettings({
    required String token,
    bool? notificationsEnabled,
    String? theme,
    double? alarmVolume,
    String? preferredBedtime,
    String? wakeWindowStart,
    String? wakeWindowEnd,
    double? targetSleepHours,
  }) async {
    final payload = <String, dynamic>{};
    if (notificationsEnabled != null) {
      payload['notificationsEnabled'] = notificationsEnabled;
    }
    if (theme != null) {
      payload['theme'] = theme.trim();
    }
    if (alarmVolume != null) {
      payload['alarmVolume'] = alarmVolume;
    }
    if (preferredBedtime != null) {
      payload['preferredBedtime'] = preferredBedtime.trim();
    }
    if (wakeWindowStart != null) {
      payload['wakeWindowStart'] = wakeWindowStart.trim();
    }
    if (wakeWindowEnd != null) {
      payload['wakeWindowEnd'] = wakeWindowEnd.trim();
    }
    if (targetSleepHours != null) {
      payload['targetSleepHours'] = targetSleepHours;
    }
    return _patch(path: '/api/settings', payload: payload, bearerToken: token);
  }

  Future<Map<String, dynamic>> getSoundscapes({
    String? category,
    String? query,
  }) async {
    final params = <String>[];
    final cleanCategory = category?.trim() ?? '';
    final cleanQuery = query?.trim() ?? '';
    if (cleanCategory.isNotEmpty) {
      params.add('category=${Uri.encodeQueryComponent(cleanCategory)}');
    }
    if (cleanQuery.isNotEmpty) {
      params.add('q=${Uri.encodeQueryComponent(cleanQuery)}');
    }
    final suffix = params.isEmpty ? '' : '?${params.join('&')}';
    return _get(path: '/api/soundscapes$suffix');
  }

  Future<Map<String, dynamic>> getRecommendedSoundscape({
    required String token,
  }) async {
    return _get(path: '/api/soundscapes/recommended', bearerToken: token);
  }

  Future<Map<String, dynamic>> startSleepSession({
    required String token,
    int? soundscapeId,
    DateTime? startedAt,
  }) async {
    final payload = <String, dynamic>{};
    if (soundscapeId != null) {
      payload['soundscapeId'] = soundscapeId;
    }
    if (startedAt != null) {
      payload['startedAt'] = startedAt.toIso8601String();
    }

    return _post(
      path: '/api/sleep-sessions/start',
      payload: payload,
      bearerToken: token,
    );
  }

  Future<Map<String, dynamic>> pushSleepSensorSamples({
    required String token,
    required int sessionId,
    required List<Map<String, dynamic>> samples,
  }) async {
    return _post(
      path: '/api/sleep-sessions/$sessionId/sensor-samples',
      payload: <String, dynamic>{'samples': samples},
      bearerToken: token,
    );
  }

  Future<Map<String, dynamic>> stopSleepSession({
    required String token,
    required int sessionId,
    required DateTime endedAt,
    bool wokeUpByAlarm = false,
    double? qualityOverride,
  }) async {
    final payload = <String, dynamic>{
      'endedAt': endedAt.toIso8601String(),
      'wokeUpByAlarm': wokeUpByAlarm,
    };

    if (qualityOverride != null) {
      payload['qualityOverride'] = qualityOverride;
    }

    return _post(
      path: '/api/sleep-sessions/$sessionId/stop',
      payload: payload,
      bearerToken: token,
    );
  }

  Future<Map<String, dynamic>> _post({
    required String path,
    required Map<String, dynamic> payload,
    String? bearerToken,
  }) async {
    final uri = Uri.parse('$_baseUrl$path');

    http.Response response;
    try {
      response = await _client.post(
        uri,
        headers: _buildHeaders(bearerToken: bearerToken),
        body: jsonEncode(payload),
      );
    } catch (_) {
      throw const AuthApiException(
        'Tidak bisa terhubung ke server. Pastikan backend berjalan.',
      );
    }

    final jsonBody = _decodeJson(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonBody;
    }

    final message = (jsonBody['error'] as String?)?.trim();
    if (message != null && message.isNotEmpty) {
      throw AuthApiException(message);
    }

    throw AuthApiException(
      'Request gagal (HTTP ${response.statusCode}). Coba lagi.',
    );
  }

  Future<Map<String, dynamic>> _patch({
    required String path,
    required Map<String, dynamic> payload,
    String? bearerToken,
  }) async {
    final uri = Uri.parse('$_baseUrl$path');

    http.Response response;
    try {
      response = await _client.patch(
        uri,
        headers: _buildHeaders(bearerToken: bearerToken),
        body: jsonEncode(payload),
      );
    } catch (_) {
      throw const AuthApiException(
        'Tidak bisa terhubung ke server. Pastikan backend berjalan.',
      );
    }

    final jsonBody = _decodeJson(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonBody;
    }

    final message = (jsonBody['error'] as String?)?.trim();
    if (message != null && message.isNotEmpty) {
      throw AuthApiException(message);
    }

    throw AuthApiException(
      'Request gagal (HTTP ${response.statusCode}). Coba lagi.',
    );
  }

  Future<Map<String, dynamic>> _get({
    required String path,
    String? bearerToken,
  }) async {
    final uri = Uri.parse('$_baseUrl$path');

    http.Response response;
    try {
      response = await _client.get(
        uri,
        headers: _buildHeaders(bearerToken: bearerToken),
      );
    } catch (_) {
      throw const AuthApiException(
        'Tidak bisa terhubung ke server. Pastikan backend berjalan.',
      );
    }

    final jsonBody = _decodeJson(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonBody;
    }

    final message = (jsonBody['error'] as String?)?.trim();
    if (message != null && message.isNotEmpty) {
      throw AuthApiException(message);
    }

    throw AuthApiException(
      'Request gagal (HTTP ${response.statusCode}). Coba lagi.',
    );
  }

  Future<Map<String, dynamic>> _delete({
    required String path,
    String? bearerToken,
  }) async {
    final uri = Uri.parse('$_baseUrl$path');

    http.Response response;
    try {
      response = await _client.delete(
        uri,
        headers: _buildHeaders(bearerToken: bearerToken),
      );
    } catch (_) {
      throw const AuthApiException(
        'Tidak bisa terhubung ke server. Pastikan backend berjalan.',
      );
    }

    final jsonBody = _decodeJson(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonBody;
    }

    final message = (jsonBody['error'] as String?)?.trim();
    if (message != null && message.isNotEmpty) {
      throw AuthApiException(message);
    }

    throw AuthApiException(
      'Request gagal (HTTP ${response.statusCode}). Coba lagi.',
    );
  }

  Map<String, String> _buildHeaders({String? bearerToken}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (bearerToken != null && bearerToken.trim().isNotEmpty) {
      headers['Authorization'] = 'Bearer ${bearerToken.trim()}';
    }
    return headers;
  }

  Map<String, dynamic> _decodeJson(String body) {
    if (body.trim().isEmpty) {
      return <String, dynamic>{};
    }

    try {
      final dynamic decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return <String, dynamic>{};
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  static String _resolveBaseUrl() {
    const override = String.fromEnvironment('API_BASE_URL');
    if (override.isNotEmpty) {
      return override;
    }

    if (kIsWeb) {
      return 'http://localhost:8080';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }

    return 'http://localhost:8080';
  }
}
