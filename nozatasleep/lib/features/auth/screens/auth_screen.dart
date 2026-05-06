import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../app/router/app_routes.dart';
import '../data/auth_api_client.dart';
import '../data/auth_session_store.dart';
import '../models/auth_session.dart';

enum _AuthMode { signUp, signIn }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  static const double _designWidth = 440;
  static const double _designHeight = 956;

  final _apiClient = AuthApiClient();
  final _authSessionStore = AuthSessionStore();

  final _signUpNameController = TextEditingController();
  final _signUpEmailController = TextEditingController();
  final _signUpPasswordController = TextEditingController();
  final _signUpConfirmPasswordController = TextEditingController();

  final _signInEmailController = TextEditingController();
  final _signInPasswordController = TextEditingController();

  _AuthMode _mode = _AuthMode.signUp;
  bool _isSubmitting = false;

  bool get _isSignUp => _mode == _AuthMode.signUp;

  @override
  void dispose() {
    _signUpNameController.dispose();
    _signUpEmailController.dispose();
    _signUpPasswordController.dispose();
    _signUpConfirmPasswordController.dispose();
    _signInEmailController.dispose();
    _signInPasswordController.dispose();
    super.dispose();
  }

  void _switchMode(_AuthMode mode) {
    if (_isSubmitting || _mode == mode) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _mode = mode;
    });
  }

  String? _validateSignUp() {
    final name = _signUpNameController.text.trim();
    final email = _signUpEmailController.text.trim();
    final password = _signUpPasswordController.text;
    final confirmPassword = _signUpConfirmPasswordController.text;

    if (name.length < 2) {
      return 'Nama minimal 2 karakter.';
    }
    if (!_isValidEmail(email)) {
      return 'Format email tidak valid.';
    }
    if (password.length < 8) {
      return 'Password minimal 8 karakter.';
    }
    if (confirmPassword != password) {
      return 'Confirm password belum sama.';
    }
    return null;
  }

  String? _validateSignIn() {
    final email = _signInEmailController.text.trim();
    final password = _signInPasswordController.text;

    if (!_isValidEmail(email)) {
      return 'Format email tidak valid.';
    }
    if (password.isEmpty) {
      return 'Password wajib diisi.';
    }
    return null;
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email);
  }

  Future<void> _submitSignUp() async {
    if (_isSubmitting) {
      return;
    }

    final validationError = _validateSignUp();
    if (validationError != null) {
      _showMessage(validationError);
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final response = await _apiClient.signUp(
        name: _signUpNameController.text,
        email: _signUpEmailController.text,
        password: _signUpPasswordController.text,
      );

      if (response.token.trim().isEmpty) {
        throw const AuthApiException('Token kosong dari server.');
      }

      await _authSessionStore.save(
        AuthSession(
          token: response.token,
          expiresAt: response.expiresAt,
          userName: response.userName,
          email: response.email,
        ),
      );

      if (!mounted) {
        return;
      }
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    } on AuthApiException catch (error) {
      _showMessage(error.message);
    } catch (_) {
      _showMessage('Terjadi kesalahan tak terduga. Coba lagi.');
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Future<void> _submitSignIn() async {
    if (_isSubmitting) {
      return;
    }

    final validationError = _validateSignIn();
    if (validationError != null) {
      _showMessage(validationError);
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final response = await _apiClient.signIn(
        email: _signInEmailController.text,
        password: _signInPasswordController.text,
      );

      if (response.token.trim().isEmpty) {
        throw const AuthApiException('Token kosong dari server.');
      }

      await _authSessionStore.save(
        AuthSession(
          token: response.token,
          expiresAt: response.expiresAt,
          userName: response.userName,
          email: response.email,
        ),
      );

      if (!mounted) {
        return;
      }
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    } on AuthApiException catch (error) {
      _showMessage(error.message);
    } catch (_) {
      _showMessage('Terjadi kesalahan tak terduga. Coba lagi.');
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final config = _AuthVisualConfig.forMode(_mode, _isSubmitting);

    return Scaffold(
      backgroundColor: Colors.black,
      resizeToAvoidBottomInset: false,
      body: Center(
        child: AspectRatio(
          aspectRatio: _designWidth / _designHeight,
          child: Stack(
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: Image.asset(
                  config.backgroundAssetPath,
                  key: ValueKey<String>(config.backgroundAssetPath),
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.medium,
                ),
              ),
              IgnorePointer(
                ignoring: _isSubmitting,
                child: _AuthDesignOverlay(
                  config: config,
                  signUpNameController: _signUpNameController,
                  signUpEmailController: _signUpEmailController,
                  signUpPasswordController: _signUpPasswordController,
                  signUpConfirmPasswordController:
                      _signUpConfirmPasswordController,
                  signInEmailController: _signInEmailController,
                  signInPasswordController: _signInPasswordController,
                  onSignUpSubmit: _submitSignUp,
                  onSignInSubmit: _submitSignIn,
                  onSwitchMode: () {
                    _switchMode(
                      _isSignUp ? _AuthMode.signIn : _AuthMode.signUp,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthVisualConfig {
  const _AuthVisualConfig({
    required this.backgroundAssetPath,
    required this.primaryButtonRect,
    required this.primaryButtonText,
    required this.switchLabel,
    required this.switchRect,
    required this.signUpFieldRects,
    required this.signInFieldRects,
  });

  final String backgroundAssetPath;
  final Rect primaryButtonRect;
  final String primaryButtonText;
  final String switchLabel;
  final Rect switchRect;
  final List<Rect> signUpFieldRects;
  final List<Rect> signInFieldRects;

  static _AuthVisualConfig forMode(_AuthMode mode, bool isSubmitting) {
    if (mode == _AuthMode.signUp) {
      return _AuthVisualConfig(
        backgroundAssetPath: 'assets/figma/iPhone 16 Pro Max - 7.png',
        primaryButtonRect: const Rect.fromLTWH(119, 637, 202, 53),
        primaryButtonText: isSubmitting ? 'PROCESSING...' : 'SIGN UP',
        switchLabel: 'Sign In',
        switchRect: const Rect.fromLTWH(278, 600, 120, 36),
        signUpFieldRects: const <Rect>[
          Rect.fromLTWH(69, 343, 301, 53),
          Rect.fromLTWH(69, 409, 301, 53),
          Rect.fromLTWH(69, 478, 301, 53),
          Rect.fromLTWH(69, 546, 301, 53),
        ],
        signInFieldRects: const <Rect>[],
      );
    }

    return _AuthVisualConfig(
      backgroundAssetPath: 'assets/figma/iPhone 16 Pro Max - 8.png',
      primaryButtonRect: const Rect.fromLTWH(119, 519, 202, 53),
      primaryButtonText: isSubmitting ? 'PROCESSING...' : 'SIGN IN',
      switchLabel: 'Sign Up',
      switchRect: const Rect.fromLTWH(272, 472, 120, 36),
      signUpFieldRects: const <Rect>[],
      signInFieldRects: const <Rect>[
        Rect.fromLTWH(69, 343, 301, 53),
        Rect.fromLTWH(69, 409, 301, 53),
      ],
    );
  }
}

class _AuthDesignOverlay extends StatelessWidget {
  const _AuthDesignOverlay({
    required this.config,
    required this.signUpNameController,
    required this.signUpEmailController,
    required this.signUpPasswordController,
    required this.signUpConfirmPasswordController,
    required this.signInEmailController,
    required this.signInPasswordController,
    required this.onSignUpSubmit,
    required this.onSignInSubmit,
    required this.onSwitchMode,
  });

  static const double _designWidth = 440;
  static const double _designHeight = 956;

  final _AuthVisualConfig config;
  final TextEditingController signUpNameController;
  final TextEditingController signUpEmailController;
  final TextEditingController signUpPasswordController;
  final TextEditingController signUpConfirmPasswordController;
  final TextEditingController signInEmailController;
  final TextEditingController signInPasswordController;
  final VoidCallback onSignUpSubmit;
  final VoidCallback onSignInSubmit;
  final VoidCallback onSwitchMode;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scaleX = constraints.maxWidth / _designWidth;
        final scaleY = constraints.maxHeight / _designHeight;

        Rect scaleRect(Rect rect) {
          return Rect.fromLTWH(
            rect.left * scaleX,
            rect.top * scaleY,
            rect.width * scaleX,
            rect.height * scaleY,
          );
        }

        final isSignUp = config.signUpFieldRects.isNotEmpty;

        return Stack(
          children: [
            if (isSignUp) ...[
              _AuthInputField(
                rect: scaleRect(config.signUpFieldRects[0]),
                controller: signUpNameController,
                icon: Icons.person,
                hintText: 'Name',
                keyboardType: TextInputType.name,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
              ),
              _AuthInputField(
                rect: scaleRect(config.signUpFieldRects[1]),
                controller: signUpEmailController,
                icon: Icons.email_outlined,
                hintText: 'Email',
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
              ),
              _AuthInputField(
                rect: scaleRect(config.signUpFieldRects[2]),
                controller: signUpPasswordController,
                icon: Icons.key_outlined,
                hintText: 'Password',
                keyboardType: TextInputType.visiblePassword,
                obscureText: true,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
              ),
              _AuthInputField(
                rect: scaleRect(config.signUpFieldRects[3]),
                controller: signUpConfirmPasswordController,
                icon: Icons.key_outlined,
                hintText: 'Confirm Password',
                keyboardType: TextInputType.visiblePassword,
                obscureText: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                onSubmitted: onSignUpSubmit,
              ),
            ] else ...[
              _AuthInputField(
                rect: scaleRect(config.signInFieldRects[0]),
                controller: signInEmailController,
                icon: Icons.email_outlined,
                hintText: 'Email',
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
              ),
              _AuthInputField(
                rect: scaleRect(config.signInFieldRects[1]),
                controller: signInPasswordController,
                icon: Icons.key_outlined,
                hintText: 'Password',
                keyboardType: TextInputType.visiblePassword,
                obscureText: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onSubmitted: onSignInSubmit,
              ),
            ],
            _AuthPrimaryButton(
              rect: scaleRect(config.primaryButtonRect),
              text: config.primaryButtonText,
              onTap: isSignUp ? onSignUpSubmit : onSignInSubmit,
            ),
            _AuthSwitchLink(
              rect: scaleRect(config.switchRect),
              label: config.switchLabel,
              onTap: onSwitchMode,
            ),
          ],
        );
      },
    );
  }
}

class _AuthInputField extends StatelessWidget {
  const _AuthInputField({
    required this.rect,
    required this.controller,
    required this.icon,
    required this.hintText,
    required this.keyboardType,
    required this.textInputAction,
    required this.autofillHints,
    this.obscureText = false,
    this.onSubmitted,
  });

  final Rect rect;
  final TextEditingController controller;
  final IconData icon;
  final String hintText;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final Iterable<String> autofillHints;
  final bool obscureText;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Positioned.fromRect(
      rect: rect,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        child: Row(
          children: [
            const SizedBox(width: 16),
            Icon(icon, color: Colors.black, size: 21),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: controller,
                obscureText: obscureText,
                textInputAction: textInputAction,
                keyboardType: keyboardType,
                autofillHints: autofillHints,
                cursorColor: Colors.black,
                style: GoogleFonts.baloo2(
                  color: Colors.black,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                ),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isCollapsed: true,
                  hintText: hintText,
                  hintStyle: GoogleFonts.baloo2(
                    color: Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                onSubmitted: (_) => onSubmitted?.call(),
              ),
            ),
            const SizedBox(width: 16),
          ],
        ),
      ),
    );
  }
}

class _AuthPrimaryButton extends StatelessWidget {
  const _AuthPrimaryButton({
    required this.rect,
    required this.text,
    required this.onTap,
  });

  final Rect rect;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Positioned.fromRect(
      rect: rect,
      child: FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: Colors.black,
          shape: const StadiumBorder(),
          padding: EdgeInsets.zero,
        ),
        child: Text(
          text,
          style: GoogleFonts.baloo2(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}

class _AuthSwitchLink extends StatelessWidget {
  const _AuthSwitchLink({
    required this.rect,
    required this.label,
    required this.onTap,
  });

  final Rect rect;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Positioned.fromRect(
      rect: rect,
      child: Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            label,
            style: GoogleFonts.baloo2(
              color: Colors.white,
              fontSize: 29 * 0.52,
              fontWeight: FontWeight.w900,
              shadows: const <Shadow>[
                Shadow(
                  offset: Offset(0, 4),
                  blurRadius: 4,
                  color: Color(0x40000000),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
