import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nozatasleep/features/auth/screens/auth_screen.dart';

void main() {
  testWidgets('auth form can be typed in sign up mode', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(const MaterialApp(home: AuthScreen()));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(4));

    await tester.enterText(fields.at(0), 'Hikam');
    await tester.enterText(fields.at(1), 'hikam@example.com');
    await tester.enterText(fields.at(2), 'nozata123');
    await tester.enterText(fields.at(3), 'nozata123');
    await tester.pump();

    expect(find.text('Hikam'), findsOneWidget);
    expect(find.text('hikam@example.com'), findsOneWidget);
  });

  testWidgets('auth mode switches via small sign in/up text link', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(const MaterialApp(home: AuthScreen()));
    await tester.pumpAndSettle();

    expect(find.text('SIGN UP'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);

    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('SIGN IN'), findsOneWidget);
    expect(find.text('Sign Up'), findsOneWidget);

    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();

    expect(find.text('SIGN UP'), findsOneWidget);
  });
}
