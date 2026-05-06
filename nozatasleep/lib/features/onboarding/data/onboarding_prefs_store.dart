import 'package:shared_preferences/shared_preferences.dart';

class OnboardingPrefsStore {
  static const _seenOnboardingKey = 'onboarding.seen';

  Future<void> markSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_seenOnboardingKey, true);
  }

  Future<bool> isSeen() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_seenOnboardingKey) ?? false;
  }
}
