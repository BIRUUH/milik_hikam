import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nozatasleep/app/nozata_sleep_app.dart';

void main() {
  testWidgets('navigates from splash to onboarding', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(const NozataSleepApp());
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();

    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsNothing);
    expect(find.text('Get Started'), findsNothing);
  });
}
