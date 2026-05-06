import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/theme/app_theme.dart';
import '../data/onboarding_prefs_store.dart';
import '../data/onboarding_pages.dart';
import '../widgets/onboarding_page_content.dart';
import '../widgets/onboarding_progress_indicator.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _onboardingPrefsStore = OnboardingPrefsStore();

  late final PageController _pageController;
  int _currentIndex = 0;
  bool _isFinishing = false;

  bool get _isLastPage => _currentIndex == onboardingPages.length - 1;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _onNextOrFinish() async {
    if (_isLastPage) {
      _finishOnboarding();
      return;
    }

    await _pageController.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _onPreviousPressed() async {
    if (_currentIndex == 0) {
      return;
    }

    await _pageController.previousPage(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  void _handleTapNavigation(TapUpDetails details) {
    final width = MediaQuery.of(context).size.width;
    final tapX = details.globalPosition.dx;

    if (tapX < width * 0.35 && _currentIndex > 0) {
      _onPreviousPressed();
      return;
    }

    _onNextOrFinish();
  }

  Future<void> _finishOnboarding() async {
    if (_isFinishing) {
      return;
    }

    _isFinishing = true;
    await _onboardingPrefsStore.markSeen();
    if (!mounted) {
      return;
    }
    Navigator.of(context).pushReplacementNamed(AppRoutes.auth);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.brandOrange,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: OnboardingProgressIndicator(
                      total: onboardingPages.length,
                      currentIndex: _currentIndex,
                    ),
                  ),
                  const SizedBox(width: 14),
                  TextButton(
                    onPressed: _finishOnboarding,
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      textStyle: GoogleFonts.baloo2(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        shadows: const <Shadow>[
                          Shadow(
                            offset: Offset(0, 3),
                            blurRadius: 4,
                            color: Color(0x40000000),
                          ),
                        ],
                      ),
                    ),
                    child: const Text('Skip'),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: _handleTapNavigation,
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: onboardingPages.length,
                    onPageChanged: (index) {
                      setState(() {
                        _currentIndex = index;
                      });
                    },
                    itemBuilder: (_, index) {
                      return OnboardingPageContent(
                        page: onboardingPages[index],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
