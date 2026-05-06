import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/widgets/app_bottom_dock.dart';
import '../../auth/data/auth_api_client.dart';
import '../../auth/data/auth_session_store.dart';
import '../../auth/models/auth_session.dart';
import '../models/profile_data.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _sessionStore = AuthSessionStore();
  final _api = AuthApiClient();

  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _bedtimeController = TextEditingController();
  final _wakeWindowStartController = TextEditingController();
  final _wakeWindowEndController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;
  bool _isLoggingOut = false;
  String? _token;
  AuthSession? _session;
  ProfileData? _profile;
  String? _errorMessage;

  bool _notificationsEnabled = true;
  double _alarmVolume = 0.7;
  double _targetSleepHours = 8;
  String _theme = 'dark';

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _bedtimeController.dispose();
    _wakeWindowStartController.dispose();
    _wakeWindowEndController.dispose();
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
      _session = session;
      _token = session.token;
    });

    await _loadProfile();
  }

  Future<void> _loadProfile() async {
    final token = _token;
    if (token == null || token.isEmpty) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final json = await _api.getMyProfile(token: token);
      final profile = ProfileData.fromJson(json);

      if (!mounted) {
        return;
      }

      _applyProfile(profile);
      setState(() {
        _profile = profile;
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
        _errorMessage = 'Gagal memuat settings.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _applyProfile(ProfileData profile) {
    _nameController.text = profile.user.name;
    _usernameController.text = profile.user.username ?? '';
    _bedtimeController.text = profile.settings.preferredBedtime;
    _wakeWindowStartController.text = profile.settings.wakeWindowStart;
    _wakeWindowEndController.text = profile.settings.wakeWindowEnd;
    _notificationsEnabled = profile.settings.notificationsEnabled;
    _alarmVolume = profile.settings.alarmVolume;
    _targetSleepHours = profile.settings.targetSleepHours;
    _theme = profile.settings.theme;
  }

  Future<void> _saveChanges() async {
    final token = _token;
    final session = _session;
    final profile = _profile;
    if (token == null || token.isEmpty || session == null || profile == null) {
      return;
    }

    final name = _nameController.text.trim();
    final username = _usernameController.text.trim();
    final bedtime = _bedtimeController.text.trim();
    final wakeWindowStart = _wakeWindowStartController.text.trim();
    final wakeWindowEnd = _wakeWindowEndController.text.trim();

    if (name.length < 2 || name.length > 80) {
      _showMessage('Name wajib 2-80 karakter.');
      return;
    }
    if (username.isNotEmpty && (username.length < 3 || username.length > 30)) {
      _showMessage('Username wajib 3-30 karakter.');
      return;
    }
    if (!_isValidTime(bedtime) ||
        !_isValidTime(wakeWindowStart) ||
        !_isValidTime(wakeWindowEnd)) {
      _showMessage('Format waktu harus HH:mm.');
      return;
    }

    final needsProfileUpdate =
        name != profile.user.name ||
        username != (profile.user.username ?? '');
    final needsSettingsUpdate =
        _notificationsEnabled != profile.settings.notificationsEnabled ||
        _theme != profile.settings.theme ||
        (_alarmVolume - profile.settings.alarmVolume).abs() > 0.001 ||
        bedtime != profile.settings.preferredBedtime ||
        wakeWindowStart != profile.settings.wakeWindowStart ||
        wakeWindowEnd != profile.settings.wakeWindowEnd ||
        (_targetSleepHours - profile.settings.targetSleepHours).abs() > 0.001;

    if (!needsProfileUpdate && !needsSettingsUpdate) {
      _showMessage('Belum ada perubahan untuk disimpan.');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      Map<String, dynamic>? updatedUserJson;

      if (needsProfileUpdate) {
        final profileJson = await _api.updateProfile(
          token: token,
          name: name != profile.user.name ? name : null,
          username: username != (profile.user.username ?? '') ? username : null,
        );
        updatedUserJson = profileJson['user'] as Map<String, dynamic>?;
      }

      if (needsSettingsUpdate) {
        await _api.updateSettings(
          token: token,
          notificationsEnabled: _notificationsEnabled,
          theme: _theme,
          alarmVolume: _alarmVolume,
          preferredBedtime: bedtime,
          wakeWindowStart: wakeWindowStart,
          wakeWindowEnd: wakeWindowEnd,
          targetSleepHours: _targetSleepHours,
        );
      }

      await _loadProfile();
      if (!mounted) {
        return;
      }

      final updatedName =
          (updatedUserJson?['name'] as String?)?.trim() ??
          _profile?.user.name ??
          name;
      final updatedEmail =
          (updatedUserJson?['email'] as String?)?.trim() ??
          _profile?.user.email ??
          profile.user.email;

      await _sessionStore.save(
        AuthSession(
          token: session.token,
          expiresAt: session.expiresAt,
          userName: updatedName,
          email: updatedEmail,
        ),
      );

      if (!mounted) {
        return;
      }
      _showMessage('Settings berhasil disimpan.');
    } on AuthApiException catch (error) {
      _showMessage(error.message);
    } catch (_) {
      _showMessage('Gagal menyimpan settings.');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _logout() async {
    final token = _token;
    if (_isLoggingOut) {
      return;
    }

    setState(() {
      _isLoggingOut = true;
    });

    try {
      if (token != null && token.isNotEmpty) {
        await _api.logout(token: token);
      }
    } catch (_) {
      // Keep logout resilient.
    } finally {
      await _sessionStore.clear();
    }

    if (!mounted) {
      return;
    }

    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.auth, (route) => false);
  }

  bool _isValidTime(String value) {
    return RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$').hasMatch(value);
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _goDashboard() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.home);
  }

  void _goJournal() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.journal);
  }

  void _goSleep() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.sleep);
  }

  @override
  Widget build(BuildContext context) {
    final profile = _profile;
    final user = profile?.user;
    final initial = ((user?.name ?? 'N').trim().isEmpty
            ? 'N'
            : (user?.name ?? 'N').trim()[0])
        .toUpperCase();

    return Scaffold(
      backgroundColor: const Color(0xFF171717),
      body: SafeArea(
        child: AbsorbPointer(
          absorbing: _isSaving || _isLoggingOut,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: const Color(0xFFFD6827),
                      child: Text(
                        initial,
                        style: GoogleFonts.baloo2(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Settings',
                            style: GoogleFonts.baloo2(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            user?.email ?? 'Loading profile...',
                            style: GoogleFonts.baloo2(
                              color: const Color(0xFFB9B9B9),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFFFD6827),
                          ),
                        )
                      : profile == null
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Text(
                                  _errorMessage ?? 'Settings belum tersedia.',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.baloo2(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            )
                          : SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _SettingsSection(
                                    title: 'Profile',
                                    child: Column(
                                      children: [
                                        _SettingsInput(
                                          controller: _nameController,
                                          label: 'Name',
                                        ),
                                        const SizedBox(height: 10),
                                        _SettingsInput(
                                          controller: _usernameController,
                                          label: 'Username',
                                        ),
                                        const SizedBox(height: 10),
                                        _ReadOnlyTile(
                                          label: 'Email',
                                          value: profile.user.email,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  _SettingsSection(
                                    title: 'Sleep Preferences',
                                    child: Column(
                                      children: [
                                        SwitchListTile(
                                          contentPadding: EdgeInsets.zero,
                                          activeColor: const Color(0xFFFD6827),
                                          title: Text(
                                            'Notifications',
                                            style: GoogleFonts.baloo2(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          value: _notificationsEnabled,
                                          onChanged: (value) {
                                            setState(() {
                                              _notificationsEnabled = value;
                                            });
                                          },
                                        ),
                                        const SizedBox(height: 4),
                                        DropdownButtonFormField<String>(
                                          value: _theme,
                                          dropdownColor: const Color(0xFF2C2C2C),
                                          style: GoogleFonts.baloo2(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                          ),
                                          decoration: _inputDecoration('Theme'),
                                          items: const [
                                            DropdownMenuItem(
                                              value: 'dark',
                                              child: Text('Dark'),
                                            ),
                                            DropdownMenuItem(
                                              value: 'light',
                                              child: Text('Light'),
                                            ),
                                            DropdownMenuItem(
                                              value: 'system',
                                              child: Text('System'),
                                            ),
                                          ],
                                          onChanged: (value) {
                                            if (value == null) {
                                              return;
                                            }
                                            setState(() {
                                              _theme = value;
                                            });
                                          },
                                        ),
                                        const SizedBox(height: 14),
                                        _SliderTile(
                                          label: 'Alarm Volume',
                                          valueLabel:
                                              '${(_alarmVolume * 100).round()}%',
                                          value: _alarmVolume,
                                          onChanged: (value) {
                                            setState(() {
                                              _alarmVolume = value;
                                            });
                                          },
                                        ),
                                        const SizedBox(height: 10),
                                        _SliderTile(
                                          label: 'Target Sleep Hours',
                                          valueLabel:
                                              '${_targetSleepHours.toStringAsFixed(1)} h',
                                          value: (_targetSleepHours - 4) / 8,
                                          onChanged: (value) {
                                            setState(() {
                                              _targetSleepHours =
                                                  double.parse((4 + (value * 8))
                                                      .toStringAsFixed(1));
                                            });
                                          },
                                        ),
                                        const SizedBox(height: 14),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: _SettingsInput(
                                                controller: _bedtimeController,
                                                label: 'Bedtime HH:mm',
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: _SettingsInput(
                                                controller:
                                                    _wakeWindowStartController,
                                                label: 'Wake Start HH:mm',
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        _SettingsInput(
                                          controller: _wakeWindowEndController,
                                          label: 'Wake End HH:mm',
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  SizedBox(
                                    width: double.infinity,
                                    child: FilledButton(
                                      onPressed: _saveChanges,
                                      style: FilledButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFFFD6827),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 14,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(18),
                                        ),
                                      ),
                                      child: Text(
                                        _isSaving ? 'Saving...' : 'Save Changes',
                                        style: GoogleFonts.baloo2(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  SizedBox(
                                    width: double.infinity,
                                    child: FilledButton.tonal(
                                      onPressed: _logout,
                                      style: FilledButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFF313131),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 14,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(18),
                                        ),
                                      ),
                                      child: Text(
                                        _isLoggingOut ? 'Logging Out...' : 'Log Out',
                                        style: GoogleFonts.baloo2(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                ),
                const SizedBox(height: 10),
                AppBottomDock(
                  selectedIndex: 3,
                  onDashboardTap: _goDashboard,
                  onJournalTap: _goJournal,
                  onSleepTap: _goSleep,
                  onSettingsTap: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.baloo2(
        color: const Color(0xFFC1C1C1),
        fontWeight: FontWeight.w700,
      ),
      filled: true,
      fillColor: const Color(0xFF313131),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF222222),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.baloo2(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _SettingsInput extends StatelessWidget {
  const _SettingsInput({required this.controller, required this.label});

  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: GoogleFonts.baloo2(
        color: Colors.white,
        fontWeight: FontWeight.w700,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.baloo2(
          color: const Color(0xFFC1C1C1),
          fontWeight: FontWeight.w700,
        ),
        filled: true,
        fillColor: const Color(0xFF313131),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _ReadOnlyTile extends StatelessWidget {
  const _ReadOnlyTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF313131),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.baloo2(
              color: const Color(0xFFC1C1C1),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.baloo2(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SliderTile extends StatelessWidget {
  const _SliderTile({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String valueLabel;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.baloo2(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              valueLabel,
              style: GoogleFonts.baloo2(
                color: const Color(0xFFFFC9B5),
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        Slider(
          value: value.clamp(0.0, 1.0),
          activeColor: const Color(0xFFFD6827),
          inactiveColor: const Color(0xFF5A5A5A),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
