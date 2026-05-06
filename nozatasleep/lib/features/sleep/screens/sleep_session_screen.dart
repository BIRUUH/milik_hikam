import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/widgets/app_bottom_dock.dart';
import '../../auth/data/auth_api_client.dart';
import '../../auth/data/auth_session_store.dart';
import '../../soundscape/models/soundscape_data.dart';
import '../models/sleep_session_data.dart';

class SleepSessionScreen extends StatefulWidget {
  const SleepSessionScreen({super.key});

  @override
  State<SleepSessionScreen> createState() => _SleepSessionScreenState();
}

class _SleepSessionScreenState extends State<SleepSessionScreen> {
  static const Duration _targetSleepDuration = Duration(hours: 7, minutes: 50);

  final _sessionStore = AuthSessionStore();
  final _api = AuthApiClient();

  Timer? _ticker;

  bool _isLoading = true;
  bool _isBusy = false;
  bool _isSoundscapeLoading = false;
  String? _token;
  String _displayName = 'NOZATA\'S';
  String? _errorMessage;
  String? _soundscapeError;
  SleepSessionData? _activeSession;
  DateTime _now = DateTime.now();
  List<SoundscapeData> _soundscapes = const <SoundscapeData>[];
  SoundscapeRecommendation? _recommendedSoundscape;
  int? _selectedSoundscapeId;
  String _selectedCategory = 'all';

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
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

    await _loadActiveSession();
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

  Future<void> _loadActiveSession() async {
    final token = _token;
    if (token == null || token.isEmpty) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final json = await _api.getActiveSleepSession(token: token);
      final sessionJson = json['session'] as Map<String, dynamic>?;
      final session = sessionJson == null
          ? null
          : SleepSessionData.fromJson(sessionJson);

      if (!mounted) {
        return;
      }

      setState(() {
        _activeSession = session;
        _now = DateTime.now();
      });

      if (session != null && session.isActive) {
        _startTicker();
      } else {
        _ticker?.cancel();
        await _loadSoundscapes();
      }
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
        _errorMessage = 'Gagal memuat sleep session.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadSoundscapes() async {
    final token = _token;
    if (token == null || token.isEmpty) {
      return;
    }

    setState(() {
      _isSoundscapeLoading = true;
      _soundscapeError = null;
    });

    try {
      final catalogJson = await _api.getSoundscapes();
      final soundscapesJson =
          catalogJson['soundscapes'] as List<dynamic>? ?? <dynamic>[];
      final soundscapes = soundscapesJson
          .whereType<Map<String, dynamic>>()
          .map(SoundscapeData.fromJson)
          .toList(growable: false);

      SoundscapeRecommendation? recommendation;
      try {
        final recommendationJson = await _api.getRecommendedSoundscape(
          token: token,
        );
        final payload =
            recommendationJson['recommendation'] as Map<String, dynamic>?;
        if (payload != null) {
          recommendation = SoundscapeRecommendation.fromJson(payload);
        }
      } catch (_) {
        // Keep catalog available even if recommendation fails.
      }

      if (!mounted) {
        return;
      }

      final currentSelectedId = _selectedSoundscapeId;
      final hasCurrentSelection = soundscapes.any(
        (item) => item.id == currentSelectedId,
      );
      final hasRecommendation = recommendation != null &&
          soundscapes.any((item) => item.id == recommendation!.id);
      final availableCategories = soundscapes
          .map((item) => item.category.trim())
          .where((value) => value.isNotEmpty)
          .toSet();

      setState(() {
        _soundscapes = soundscapes;
        _recommendedSoundscape = recommendation;
        _selectedSoundscapeId = hasCurrentSelection
            ? currentSelectedId
            : hasRecommendation
                ? recommendation!.id
                : soundscapes.isNotEmpty
                    ? soundscapes.first.id
                    : null;
        if (_selectedCategory != 'all' &&
            !availableCategories.contains(_selectedCategory)) {
          _selectedCategory = 'all';
        }
      });
    } on AuthApiException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _soundscapeError = error.message;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _soundscapeError = 'Gagal memuat soundscape.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSoundscapeLoading = false;
        });
      }
    }
  }

  List<String> get _categories {
    final values = _soundscapes
        .map((item) => item.category.trim())
        .where((value) => value.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return <String>['all', ...values];
  }

  List<SoundscapeData> get _filteredSoundscapes {
    if (_selectedCategory == 'all') {
      return _soundscapes;
    }
    return _soundscapes
        .where((item) => item.category == _selectedCategory)
        .toList(growable: false);
  }

  SoundscapeData? get _selectedSoundscape {
    for (final soundscape in _soundscapes) {
      if (soundscape.id == _selectedSoundscapeId) {
        return soundscape;
      }
    }
    return null;
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _now = DateTime.now();
      });
    });
  }

  Future<void> _startSessionFlow() async {
    if (_isBusy) {
      return;
    }

    final selectedSoundscape = _selectedSoundscape;
    final confirm = await _showActionDialog(
      title: 'Start to Sleep',
      message: selectedSoundscape == null
          ? 'Are you sure want to sleep now?'
          : 'Are you sure want to sleep now with ${selectedSoundscape.name}?',
    );

    if (!confirm || !mounted) {
      return;
    }

    final token = _token;
    if (token == null || token.isEmpty) {
      return;
    }

    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });

    try {
      final json = await _api.startSleepSession(
        token: token,
        soundscapeId: _selectedSoundscapeId,
      );
      final sessionJson = json['session'] as Map<String, dynamic>?;
      if (sessionJson == null) {
        throw const AuthApiException('Session gagal dimulai.');
      }

      final session = SleepSessionData.fromJson(sessionJson);
      if (!mounted) {
        return;
      }

      setState(() {
        _activeSession = session;
        _now = DateTime.now();
      });
      _startTicker();
    } on AuthApiException catch (error) {
      if (!mounted) {
        return;
      }
      _showMessage(error.message);
      await _loadActiveSession();
    } catch (_) {
      _showMessage('Gagal memulai sesi tidur.');
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  Future<void> _stopSessionFlow() async {
    final session = _activeSession;
    if (session == null || _isBusy) {
      return;
    }

    final confirm = await _showActionDialog(
      title: 'Stop',
      message: 'Are you sure want to stop now?',
    );

    if (!confirm || !mounted) {
      return;
    }

    final token = _token;
    if (token == null || token.isEmpty) {
      return;
    }

    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });

    final minimumEndedAt = session.startedAt.add(const Duration(minutes: 1));
    final endedAt = _now.isAfter(minimumEndedAt) ? _now : minimumEndedAt;

    try {
      try {
        await _api.pushSleepSensorSamples(
          token: token,
          sessionId: session.id,
          samples: <Map<String, dynamic>>[
            <String, dynamic>{
              'movementLevel': 0.2,
              'noiseLevel': 0.18,
              'heartRate': 66,
              'temperature': 28.1,
              'batteryLevel': 69,
              'capturedAt': endedAt
                  .subtract(const Duration(seconds: 5))
                  .toIso8601String(),
            },
          ],
        );
      } catch (_) {
        // Keep stop flow resilient even if sample push fails.
      }

      final json = await _api.stopSleepSession(
        token: token,
        sessionId: session.id,
        endedAt: endedAt,
        wokeUpByAlarm: false,
      );

      final stoppedSessionJson = json['session'] as Map<String, dynamic>?;
      final stoppedSession = stoppedSessionJson == null
          ? null
          : SleepSessionData.fromJson(stoppedSessionJson);

      if (!mounted) {
        return;
      }

      await _showSessionFinishedDialog(stoppedSession);
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(true);
    } on AuthApiException catch (error) {
      _showMessage(error.message);
    } catch (_) {
      _showMessage('Gagal menghentikan sesi tidur.');
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  Future<void> _openJournal() async {
    await Navigator.of(context).pushNamed(AppRoutes.journal);
    if (!mounted) {
      return;
    }
    await _loadActiveSession();
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).pushNamed(AppRoutes.settings);
    if (!mounted) {
      return;
    }

    final session = await _sessionStore.read();
    if (!mounted) {
      return;
    }

    if (session == null || !session.hasValidToken) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.auth);
      return;
    }

    setState(() {
      _displayName = _resolveDisplayName(session.userName, session.email);
    });

    if (_activeSession == null || !_activeSession!.isActive) {
      await _loadSoundscapes();
    }
  }

  Future<bool> _showActionDialog({
    required String title,
    required String message,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) {
        return Dialog(
          backgroundColor: const Color(0xFFD9D9D9),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.baloo2(
                    color: const Color(0xFF454545),
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  message,
                  style: GoogleFonts.baloo2(
                    color: const Color(0xFF444444),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFFD6827),
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      'Confirm',
                      style: GoogleFonts.baloo2(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFC4C4C4),
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      'Cancel',
                      style: GoogleFonts.baloo2(
                        color: const Color(0xFF666666),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    return result ?? false;
  }

  Future<void> _showSessionFinishedDialog(SleepSessionData? session) async {
    final durationMinutes = session?.durationMinutes ?? 0;
    final qualityScore = session?.qualityScore ?? 0;
    final qualityLabel = (session?.qualityLabel ?? '').trim();

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1F1F1F),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(
            'Session Completed',
            style: GoogleFonts.baloo2(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Text(
            'Duration: $durationMinutes min\n'
            'Quality: $qualityScore${qualityLabel.isEmpty ? '' : ' ($qualityLabel)'}',
            style: GoogleFonts.baloo2(
              color: const Color(0xFFE3E3E3),
              fontWeight: FontWeight.w600,
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFFD6827),
              ),
              child: const Text('Back to Dashboard'),
            ),
          ],
        );
      },
    );
  }

  void _goDashboard() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop(false);
      return;
    }
    Navigator.of(context).pushReplacementNamed(AppRoutes.home);
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF171717),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFFD6827)),
        ),
      );
    }

    final activeSession = _activeSession;
    if (activeSession != null && activeSession.isActive) {
      return _ActiveSleepView(
        now: _now,
        startedAt: activeSession.startedAt,
        targetDuration: _targetSleepDuration,
        soundscapeName: activeSession.soundscapeName,
        isBusy: _isBusy,
        onStopTap: _stopSessionFlow,
      );
    }

    return _IdleSleepView(
      displayName: _displayName,
      isBusy: _isBusy,
      errorMessage: _errorMessage,
      soundscapeError: _soundscapeError,
      isSoundscapeLoading: _isSoundscapeLoading,
      soundscapes: _filteredSoundscapes,
      categories: _categories,
      selectedCategory: _selectedCategory,
      selectedSoundscapeId: _selectedSoundscapeId,
      selectedSoundscape: _selectedSoundscape,
      recommendedSoundscape: _recommendedSoundscape,
      onPowerTap: _startSessionFlow,
      onDashboardTap: _goDashboard,
      onJournalTap: _openJournal,
      onSettingsTap: _openSettings,
      onRetry: _loadActiveSession,
      onSelectCategory: (value) {
        setState(() {
          _selectedCategory = value;
        });
      },
      onSelectSoundscape: (soundscapeId) {
        setState(() {
          _selectedSoundscapeId = soundscapeId;
        });
      },
      onApplyRecommendation: () {
        final recommendation = _recommendedSoundscape;
        if (recommendation == null) {
          return;
        }
        setState(() {
          _selectedSoundscapeId = recommendation.id;
          _selectedCategory = recommendation.category.trim().isEmpty
              ? 'all'
              : recommendation.category;
        });
      },
    );
  }
}

class _IdleSleepView extends StatelessWidget {
  const _IdleSleepView({
    required this.displayName,
    required this.isBusy,
    required this.errorMessage,
    required this.soundscapeError,
    required this.isSoundscapeLoading,
    required this.soundscapes,
    required this.categories,
    required this.selectedCategory,
    required this.selectedSoundscapeId,
    required this.selectedSoundscape,
    required this.recommendedSoundscape,
    required this.onPowerTap,
    required this.onDashboardTap,
    required this.onJournalTap,
    required this.onSettingsTap,
    required this.onRetry,
    required this.onSelectCategory,
    required this.onSelectSoundscape,
    required this.onApplyRecommendation,
  });

  final String displayName;
  final bool isBusy;
  final String? errorMessage;
  final String? soundscapeError;
  final bool isSoundscapeLoading;
  final List<SoundscapeData> soundscapes;
  final List<String> categories;
  final String selectedCategory;
  final int? selectedSoundscapeId;
  final SoundscapeData? selectedSoundscape;
  final SoundscapeRecommendation? recommendedSoundscape;
  final VoidCallback onPowerTap;
  final VoidCallback onDashboardTap;
  final VoidCallback onJournalTap;
  final VoidCallback onSettingsTap;
  final VoidCallback onRetry;
  final ValueChanged<String> onSelectCategory;
  final ValueChanged<int> onSelectSoundscape;
  final VoidCallback onApplyRecommendation;

  @override
  Widget build(BuildContext context) {
    final infoMessage = (errorMessage?.trim().isNotEmpty == true)
        ? errorMessage
        : (soundscapeError?.trim().isNotEmpty == true ? soundscapeError : null);

    return Scaffold(
      backgroundColor: const Color(0xFF171717),
      body: SafeArea(
        child: AbsorbPointer(
          absorbing: isBusy,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        displayName,
                        style: GoogleFonts.baloo2(
                          color: const Color(0xFFC9C9C9),
                          fontSize: 36 * 0.67,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const CircleAvatar(
                      radius: 25,
                      backgroundColor: Color(0xFFD9D9D9),
                      child: Icon(Icons.person, color: Color(0xFF171717)),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: _SleepMetricCard(
                                title: 'Battery',
                                value: '69%',
                                color: Color(0xFFC85622),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: _SleepMetricCard(
                                title: 'Tonight',
                                value: selectedSoundscape == null
                                    ? 'Auto'
                                    : selectedSoundscape!.category.toUpperCase(),
                                color: const Color(0xFF313131),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        if (recommendedSoundscape != null)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF242424),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Recommended Soundscape',
                                  style: GoogleFonts.baloo2(
                                    color: const Color(0xFFFFC9B5),
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  recommendedSoundscape!.name,
                                  style: GoogleFonts.baloo2(
                                    color: Colors.white,
                                    fontSize: 24 * 0.67,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  recommendedSoundscape!.reason,
                                  style: GoogleFonts.baloo2(
                                    color: const Color(0xFFE2E2E2),
                                    height: 1.25,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                FilledButton(
                                  onPressed: onApplyRecommendation,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: const Color(0xFFFD6827),
                                  ),
                                  child: const Text('Use Recommendation'),
                                ),
                              ],
                            ),
                          ),
                        if (recommendedSoundscape != null)
                          const SizedBox(height: 18),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF313131),
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Soundscape',
                                style: GoogleFonts.baloo2(
                                  color: Colors.white,
                                  fontSize: 28 * 0.67,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 10),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: categories.map((category) {
                                    final isActive = category == selectedCategory;
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: _CategoryChip(
                                        label: category == 'all'
                                            ? 'All'
                                            : _titleize(category),
                                        active: isActive,
                                        onTap: () => onSelectCategory(category),
                                      ),
                                    );
                                  }).toList(growable: false),
                                ),
                              ),
                              const SizedBox(height: 14),
                              if (isSoundscapeLoading)
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 18),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: Color(0xFFFD6827),
                                    ),
                                  ),
                                )
                              else if (soundscapes.isEmpty)
                                Center(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 18,
                                    ),
                                    child: Text(
                                      'Belum ada soundscape untuk kategori ini.',
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.baloo2(
                                        color: const Color(0xFFD7D7D7),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                )
                              else
                                SizedBox(
                                  height: 170,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: soundscapes.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(width: 12),
                                    itemBuilder: (_, index) {
                                      final soundscape = soundscapes[index];
                                      return _SoundscapeCard(
                                        soundscape: soundscape,
                                        selected:
                                            soundscape.id == selectedSoundscapeId,
                                        onTap: () =>
                                            onSelectSoundscape(soundscape.id),
                                      );
                                    },
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (selectedSoundscape != null) ...[
                          const SizedBox(height: 16),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF252525),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFD6827),
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: const Icon(
                                    Icons.graphic_eq_rounded,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Selected for tonight',
                                        style: GoogleFonts.baloo2(
                                          color: const Color(0xFFFFC9B5),
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        selectedSoundscape!.name,
                                        style: GoogleFonts.baloo2(
                                          color: Colors.white,
                                          fontSize: 22 * 0.67,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _PowerButton(onTap: onPowerTap, loading: isBusy),
                if (infoMessage != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          infoMessage,
                          style: GoogleFonts.baloo2(
                            color: const Color(0xFFFF9B9B),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: onRetry,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ] else
                  const SizedBox(height: 10),
                AppBottomDock(
                  selectedIndex: 2,
                  onDashboardTap: onDashboardTap,
                  onJournalTap: onJournalTap,
                  onSleepTap: () {},
                  onSettingsTap: onSettingsTap,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _titleize(String value) {
    if (value.isEmpty) {
      return value;
    }
    return value[0].toUpperCase() + value.substring(1).toLowerCase();
  }
}

class _ActiveSleepView extends StatelessWidget {
  const _ActiveSleepView({
    required this.now,
    required this.startedAt,
    required this.targetDuration,
    required this.soundscapeName,
    required this.isBusy,
    required this.onStopTap,
  });

  final DateTime now;
  final DateTime startedAt;
  final Duration targetDuration;
  final String? soundscapeName;
  final bool isBusy;
  final VoidCallback onStopTap;

  @override
  Widget build(BuildContext context) {
    final elapsed = now.difference(startedAt);
    final safeElapsed = elapsed.isNegative ? Duration.zero : elapsed;
    final targetSeconds = targetDuration.inSeconds.clamp(1, 999999);
    final progress = (safeElapsed.inSeconds / targetSeconds).clamp(0.0, 1.0);

    final elapsedLabel = _formatDurationLabel(safeElapsed);
    final startTime = _formatClock(startedAt);
    final endTime = _formatClock(startedAt.add(targetDuration));

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: AbsorbPointer(
          absorbing: isBusy,
          child: Center(
            child: Column(
              children: [
                const Spacer(flex: 2),
                Text(
                  'Sleep in progress',
                  style: GoogleFonts.baloo2(
                    color: const Color(0xFFFFC9B5),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if ((soundscapeName ?? '').trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      soundscapeName!.trim(),
                      style: GoogleFonts.baloo2(
                        color: Colors.white,
                        fontSize: 24 * 0.67,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                const SizedBox(height: 18),
                SizedBox(
                  width: 270,
                  height: 270,
                  child: CustomPaint(
                    painter: _SleepRingPainter(progress: progress),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Elapsed',
                            style: GoogleFonts.baloo2(
                              color: const Color(0xFFFFC9B5),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            elapsedLabel,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.baloo2(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: 250,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        startTime,
                        style: GoogleFonts.baloo2(
                          color: Colors.white,
                          fontSize: 40 * 0.67,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        endTime,
                        style: GoogleFonts.baloo2(
                          color: Colors.white,
                          fontSize: 40 * 0.67,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(flex: 3),
                SizedBox(
                  width: 200,
                  height: 46,
                  child: FilledButton(
                    onPressed: onStopTap,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF1B1C1F),
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      isBusy ? 'WAIT...' : 'STOP',
                      style: GoogleFonts.baloo2(
                        color: Colors.white,
                        fontSize: 16 * 0.67,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const Spacer(flex: 2),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDurationLabel(Duration duration) {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  String _formatClock(DateTime dateTime) {
    final hh = dateTime.hour.toString().padLeft(2, '0');
    final mm = dateTime.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }
}

class _SleepRingPainter extends CustomPainter {
  const _SleepRingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = 28.0;
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide / 2) - stroke / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final basePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF1A1A1A);
    canvas.drawCircle(center, radius, basePaint);

    final progressPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFFFC300);

    final sweep = (2 * math.pi * progress).clamp(0.01, 2 * math.pi);
    canvas.drawArc(rect, -math.pi / 2, sweep, false, progressPaint);
  }

  @override
  bool shouldRepaint(covariant _SleepRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _SleepMetricCard extends StatelessWidget {
  const _SleepMetricCard({
    required this.title,
    required this.value,
    required this.color,
  });

  final String title;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: BoxDecoration(
        color: color,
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
              fontSize: 34,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? const Color(0xFFFD6827) : const Color(0xFF212121),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Text(
            label,
            style: GoogleFonts.baloo2(
              color: active ? Colors.black : Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

class _SoundscapeCard extends StatelessWidget {
  const _SoundscapeCard({
    required this.soundscape,
    required this.selected,
    required this.onTap,
  });

  final SoundscapeData soundscape;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final durationMinutes = (soundscape.durationSeconds ?? 0) ~/ 60;
    return Material(
      color: selected ? const Color(0xFFFD6827) : const Color(0xFF232323),
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: 170,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: selected ? Colors.black : const Color(0xFF3A3A3A),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  soundscape.category.toUpperCase(),
                  style: GoogleFonts.baloo2(
                    color: selected ? const Color(0xFFFFC9B5) : Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                soundscape.name,
                style: GoogleFonts.baloo2(
                  color: selected ? Colors.black : Colors.white,
                  fontSize: 22 * 0.67,
                  height: 1.1,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                durationMinutes > 0 ? '$durationMinutes min ambience' : 'Ready',
                style: GoogleFonts.baloo2(
                  color: selected ? const Color(0xFF4A2A1C) : const Color(0xFFCFCFCF),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                selected ? 'Selected' : 'Tap to choose',
                style: GoogleFonts.baloo2(
                  color: selected ? Colors.black : const Color(0xFFFFC9B5),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PowerButton extends StatelessWidget {
  const _PowerButton({required this.onTap, required this.loading});

  final VoidCallback onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFCA5D28),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 75,
          height: 75,
          child: Center(
            child: loading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(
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
