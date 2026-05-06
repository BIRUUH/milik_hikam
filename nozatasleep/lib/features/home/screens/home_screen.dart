import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../auth/data/auth_api_client.dart';
import '../../auth/data/auth_session_store.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _apiClient = AuthApiClient();
  final _sessionStore = AuthSessionStore();

  bool _isLoggingOut = false;
  String _greetingName = 'Sleep Explorer';

  @override
  void initState() {
    super.initState();
    _hydrateGreeting();
  }

  Future<void> _hydrateGreeting() async {
    final session = await _sessionStore.read();
    if (!mounted || session == null) {
      return;
    }

    final name = (session.userName ?? '').trim();
    final email = (session.email ?? '').trim();
    final greeting = name.isNotEmpty ? name : (email.isNotEmpty ? email : '');
    if (greeting.isEmpty) {
      return;
    }

    setState(() {
      _greetingName = greeting;
    });
  }

  Future<void> _logout() async {
    if (_isLoggingOut) {
      return;
    }

    setState(() {
      _isLoggingOut = true;
    });

    final session = await _sessionStore.read();
    try {
      if (session != null && session.token.trim().isNotEmpty) {
        await _apiClient.logout(token: session.token);
      }
    } catch (_) {
      // Keep logout resilient even when backend is temporarily unreachable.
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
    return Scaffold(
      backgroundColor: const Color(0xFF171717),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Nozata Sleep',
                style: GoogleFonts.baloo2(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Selamat datang, $_greetingName.\nKamu sudah berhasil melewati flow auth Node.js.',
                style: GoogleFonts.baloo2(
                  color: Color(0xFFE5E5E5),
                  fontSize: 16,
                  height: 1.45,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isLoggingOut ? null : _logout,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.brandOrange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    minimumSize: const Size.fromHeight(56),
                    textStyle: GoogleFonts.baloo2(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: Text(_isLoggingOut ? 'Logging out...' : 'Log Out'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonal(
                  onPressed: () {
                    Navigator.of(
                      context,
                    ).pushReplacementNamed(AppRoutes.onboarding);
                  },
                  style: FilledButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: const Color(0xFF343434),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    minimumSize: const Size.fromHeight(56),
                    textStyle: GoogleFonts.baloo2(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: const Text('Lihat Onboarding Lagi'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
