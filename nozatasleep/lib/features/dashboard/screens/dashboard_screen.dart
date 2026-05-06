import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/widgets/app_bottom_dock.dart';
import '../../auth/data/auth_api_client.dart';
import '../../auth/data/auth_session_store.dart';
import '../models/dashboard_data.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const _weekRanges = <int>[7, 14, 21, 28];

  final _sessionStore = AuthSessionStore();
  final _authApi = AuthApiClient();

  int _selectedWeekIndex = 0;
  bool _isLoading = true;
  bool _isLoggingOut = false;
  String? _token;
  String? _displayName;
  String? _errorMessage;
  DashboardData? _dashboardData;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final session = await _sessionStore.read();
    if (!mounted) {
      return;
    }

    if (session == null || !session.hasValidToken) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.auth);
      return;
    }

    setState(() {
      _token = session.token;
      _displayName = _resolveDisplayName(session.userName, session.email);
    });

    await _loadDashboard();
  }

  String _resolveDisplayName(String? name, String? email) {
    final cleanName = (name ?? '').trim();
    if (cleanName.isNotEmpty) {
      return cleanName;
    }
    final cleanEmail = (email ?? '').trim();
    if (cleanEmail.isNotEmpty) {
      return cleanEmail;
    }
    return 'NOZATA\'S';
  }

  Future<void> _loadDashboard() async {
    final token = _token;
    if (token == null || token.isEmpty) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final json = await _authApi.getDashboard(
        token: token,
        rangeDays: _weekRanges[_selectedWeekIndex],
      );
      final data = DashboardData.fromJson(json);

      if (!mounted) {
        return;
      }

      setState(() {
        _dashboardData = data;
      });
    } on AuthApiException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = 'Gagal memuat dashboard. Coba lagi.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _onSelectWeek(int index) async {
    if (_isLoading || index == _selectedWeekIndex) {
      return;
    }

    setState(() {
      _selectedWeekIndex = index;
    });
    await _loadDashboard();
  }

  Future<void> _openSleepSession() async {
    final result = await Navigator.of(context).pushNamed(AppRoutes.sleep);
    if (!mounted) {
      return;
    }
    if (result == true) {
      await _loadDashboard();
    }
  }

  Future<void> _openJournal() async {
    await Navigator.of(context).pushNamed(AppRoutes.journal);
    if (!mounted) {
      return;
    }
    await _loadDashboard();
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).pushNamed(AppRoutes.settings);
    if (!mounted) {
      return;
    }
    await _bootstrap();
  }

  Future<void> _logout() async {
    if (_isLoggingOut) {
      return;
    }
    setState(() {
      _isLoggingOut = true;
    });

    final token = _token;
    try {
      if (token != null && token.isNotEmpty) {
        await _authApi.logout(token: token);
      }
    } catch (_) {
      // Keep logout resilient.
    } finally {
      await _sessionStore.clear();
    }

    if (!mounted) {
      return;
    }
    Navigator.of(context).pushReplacementNamed(AppRoutes.auth);
  }

  @override
  Widget build(BuildContext context) {
    final data = _dashboardData;

    if (_isLoading && data == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF171717),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFFD6827)),
        ),
      );
    }

    if (data == null) {
      return Scaffold(
        backgroundColor: const Color(0xFF171717),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _errorMessage ?? 'Dashboard belum tersedia.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.baloo2(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _loadDashboard,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFFD6827),
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final displayBars = _pickBars(data.chart);
    final dayLabels = displayBars
        .map(_dayLabelFromDate)
        .toList(growable: false);
    final barValues = displayBars
        .map((item) => math.max(item.sleepMinutes.toDouble(), 1))
        .toList(growable: false);
    final maxBarValue = barValues.fold<double>(
      1,
      (prev, element) => math.max(prev, element.toDouble()),
    );
    final batteryPercent = data.summary.averageQualityScore
        .clamp(0, 100)
        .round();

    return Scaffold(
      backgroundColor: const Color(0xFF171717),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _displayName ?? 'NOZATA\'S',
                      style: GoogleFonts.baloo2(
                        color: const Color(0xFFC9C9C9),
                        fontSize: 36 * 0.67,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'logout') {
                        _logout();
                      }
                    },
                    color: const Color(0xFF2D2D2D),
                    itemBuilder: (_) => <PopupMenuEntry<String>>[
                      PopupMenuItem<String>(
                        value: 'logout',
                        child: Text(
                          _isLoggingOut ? 'Logging out...' : 'Log Out',
                          style: GoogleFonts.baloo2(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                    child: CircleAvatar(
                      radius: 25,
                      backgroundColor: const Color(0xFFD9D9D9),
                      child: Text(
                        ((_displayName ?? 'N').trim().isEmpty
                                ? 'N'
                                : (_displayName ?? 'N').trim()[0])
                            .toUpperCase(),
                        style: GoogleFonts.baloo2(
                          color: const Color(0xFF171717),
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      title: 'Battery',
                      value: '$batteryPercent%',
                      backgroundColor: const Color(0xFFFD6827),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _MetricCard(
                      title: 'Streak',
                      value: '${data.summary.currentStreakDays}',
                      backgroundColor: const Color(0xFF313131),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Stats',
                  style: GoogleFonts.baloo2(
                    color: const Color(0xFFC9C9C9),
                    fontSize: 34 * 0.67,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: List<Widget>.generate(4, (index) {
                  final selected = index == _selectedWeekIndex;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: index == 3 ? 0 : 10),
                      child: _WeekChip(
                        label: 'W${index + 1}',
                        selected: selected,
                        onTap: () => _onSelectWeek(index),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 8),
              Row(
                children: List<Widget>.generate(
                  dayLabels.length,
                  (index) => Expanded(
                    child: Center(
                      child: Text(
                        dayLabels[index],
                        style: GoogleFonts.baloo2(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF313131),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List<Widget>.generate(barValues.length, (index) {
                      final ratio = (barValues[index] / maxBarValue).clamp(
                        0.12,
                        1.0,
                      );
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: index == barValues.length - 1 ? 0 : 10,
                          ),
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: FractionallySizedBox(
                              heightFactor: ratio,
                              widthFactor: 1,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFD6827),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _PowerButton(onTap: _openSleepSession),
              const SizedBox(height: 10),
              AppBottomDock(
                selectedIndex: 0,
                onDashboardTap: () {},
                onJournalTap: _openJournal,
                onSleepTap: _openSleepSession,
                onSettingsTap: _openSettings,
              ),
              if (data.insights.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  data.insights,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.baloo2(
                    color: const Color(0xFFAFAFAF),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<DashboardChartPoint> _pickBars(List<DashboardChartPoint> chart) {
    if (chart.isEmpty) {
      return List<DashboardChartPoint>.generate(
        7,
        (index) => DashboardChartPoint(
          date: DateTime.now()
              .subtract(Duration(days: 6 - index))
              .toIso8601String()
              .split('T')
              .first,
          sessionsCount: 0,
          sleepMinutes: 1,
          averageQualityScore: 0,
        ),
      );
    }

    if (chart.length <= 7) {
      return chart;
    }

    final weekOffset = (3 - _selectedWeekIndex).clamp(0, 3);
    final end = chart.length - (weekOffset * 7);
    final start = (end - 7).clamp(0, chart.length - 7);
    return chart.sublist(start, start + 7);
  }

  String _dayLabelFromDate(DashboardChartPoint point) {
    final date = DateTime.tryParse(point.date);
    if (date == null) {
      return '?';
    }
    const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final index = (date.weekday - 1).clamp(0, 6);
    return labels[index];
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.backgroundColor,
  });

  final String title;
  final String value;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 168,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.baloo2(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: GoogleFonts.baloo2(
              color: Colors.white,
              fontSize: 52 * 0.67,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

class _WeekChip extends StatelessWidget {
  const _WeekChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFFD6827) : const Color(0xFF313131),
      borderRadius: BorderRadius.circular(25),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(25),
        child: SizedBox(
          height: 40,
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.baloo2(
                color: Colors.white,
                fontSize: 24 * 0.67,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PowerButton extends StatelessWidget {
  const _PowerButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFD6827),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 75,
          height: 75,
          child: Center(
            child: Icon(
              Icons.power_settings_new_rounded,
              color: Colors.white,
              size: 42,
            ),
          ),
        ),
      ),
    );
  }
}
