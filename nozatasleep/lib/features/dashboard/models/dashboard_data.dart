class DashboardData {
  const DashboardData({
    required this.summary,
    required this.challenge,
    required this.chart,
    required this.insights,
    this.recommendationName,
  });

  final DashboardSummary summary;
  final DashboardChallenge challenge;
  final List<DashboardChartPoint> chart;
  final String insights;
  final String? recommendationName;

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    final summaryJson =
        (json['summary'] as Map<String, dynamic>? ?? <String, dynamic>{});
    final challengeJson =
        (json['challenge'] as Map<String, dynamic>? ?? <String, dynamic>{});
    final recommendationJson =
        (json['recommendation'] as Map<String, dynamic>? ??
        <String, dynamic>{});
    final chartJson = (json['chart'] as List<dynamic>? ?? <dynamic>[]);

    return DashboardData(
      summary: DashboardSummary.fromJson(summaryJson),
      challenge: DashboardChallenge.fromJson(challengeJson),
      chart: chartJson
          .whereType<Map<String, dynamic>>()
          .map(DashboardChartPoint.fromJson)
          .toList(growable: false),
      insights: (json['insights'] as String?)?.trim() ?? '',
      recommendationName: (recommendationJson['name'] as String?)?.trim(),
    );
  }
}

class DashboardSummary {
  const DashboardSummary({
    required this.totalSessions,
    required this.averageQualityScore,
    required this.totalSleepMinutes,
    required this.currentStreakDays,
    required this.bestStreakDays,
  });

  final int totalSessions;
  final double averageQualityScore;
  final int totalSleepMinutes;
  final int currentStreakDays;
  final int bestStreakDays;

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    return DashboardSummary(
      totalSessions: _toInt(json['totalSessions']),
      averageQualityScore: _toDouble(json['averageQualityScore']),
      totalSleepMinutes: _toInt(json['totalSleepMinutes']),
      currentStreakDays: _toInt(json['currentStreakDays']),
      bestStreakDays: _toInt(json['bestStreakDays']),
    );
  }
}

class DashboardChallenge {
  const DashboardChallenge({
    required this.label,
    required this.goalDays,
    required this.completedDays,
    required this.progressPercent,
  });

  final String label;
  final int goalDays;
  final int completedDays;
  final int progressPercent;

  factory DashboardChallenge.fromJson(Map<String, dynamic> json) {
    return DashboardChallenge(
      label: (json['label'] as String?)?.trim() ?? '',
      goalDays: _toInt(json['goalDays']),
      completedDays: _toInt(json['completedDays']),
      progressPercent: _toInt(json['progressPercent']),
    );
  }
}

class DashboardChartPoint {
  const DashboardChartPoint({
    required this.date,
    required this.sessionsCount,
    required this.sleepMinutes,
    required this.averageQualityScore,
  });

  final String date;
  final int sessionsCount;
  final int sleepMinutes;
  final double averageQualityScore;

  factory DashboardChartPoint.fromJson(Map<String, dynamic> json) {
    return DashboardChartPoint(
      date: (json['date'] as String?)?.trim() ?? '',
      sessionsCount: _toInt(json['sessionsCount']),
      sleepMinutes: _toInt(json['sleepMinutes']),
      averageQualityScore: _toDouble(json['averageQualityScore']),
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

double _toDouble(Object? value) {
  if (value is double) {
    return value;
  }
  if (value is int) {
    return value.toDouble();
  }
  if (value is String) {
    return double.tryParse(value) ?? 0;
  }
  return 0;
}
