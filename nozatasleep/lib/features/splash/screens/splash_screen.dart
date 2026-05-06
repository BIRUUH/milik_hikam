import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/router/app_routes.dart';
import '../../auth/data/auth_api_client.dart';
import '../../auth/data/auth_session_store.dart';
import '../../onboarding/data/onboarding_prefs_store.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const List<String> _frames = <String>[
    'assets/figma/iPhone 16 Pro Max - 1.png',
    'assets/figma/iPhone 16 Pro Max - 2.png',
    'assets/figma/iPhone 16 Pro Max - 3.png',
  ];

  final _authApiClient = AuthApiClient();
  final _authSessionStore = AuthSessionStore();
  final _onboardingPrefsStore = OnboardingPrefsStore();

  Timer? _autoFrameTimer;
  int _currentFrameIndex = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final frame in _frames) {
        precacheImage(AssetImage(frame), context);
      }
      _startAutoFrames();
    });
  }

  void _startAutoFrames() {
    _autoFrameTimer?.cancel();
    _autoFrameTimer = Timer.periodic(const Duration(milliseconds: 700), (_) {
      if (!mounted) {
        return;
      }

      final nextIndex = _currentFrameIndex + 1;
      if (nextIndex >= _frames.length) {
        _autoFrameTimer?.cancel();
        _resolveNextRoute();
        return;
      }

      setState(() {
        _currentFrameIndex = nextIndex;
      });
    });
  }

  Future<void> _resolveNextRoute() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) {
      return;
    }

    final route = await _pickInitialRoute();
    if (!mounted) {
      return;
    }
    Navigator.of(context).pushReplacementNamed(route);
  }

  Future<String> _pickInitialRoute() async {
    final session = await _authSessionStore.read();
    if (session != null && session.hasValidToken) {
      try {
        await _authApiClient.getMyProfile(token: session.token);
        return AppRoutes.home;
      } catch (_) {
        await _authSessionStore.clear();
      }
    }

    final isOnboardingSeen = await _onboardingPrefsStore.isSeen();
    if (isOnboardingSeen) {
      return AppRoutes.auth;
    }

    return AppRoutes.onboarding;
  }

  @override
  void dispose() {
    _autoFrameTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: AspectRatio(
          aspectRatio: 440 / 956,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              return FadeTransition(opacity: animation, child: child);
            },
            child: Image.asset(
              _frames[_currentFrameIndex],
              key: ValueKey<int>(_currentFrameIndex),
              fit: BoxFit.cover,
              filterQuality: FilterQuality.medium,
            ),
          ),
        ),
      ),
    );
  }
}
