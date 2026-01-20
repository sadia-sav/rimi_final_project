import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noteapp/main.dart';

void main() {
  testWidgets('SignInScreen shows email, password fields and Login button', (WidgetTester tester) async {
    // Build the app
    await tester.pumpWidget(const MyApp());

    // Wait for all widgets to settle
    await tester.pumpAndSettle();

    // Check that email and password fields exist
    expect(find.byKey(const Key('emailField')), findsOneWidget);
    expect(find.byKey(const Key('passwordField')), findsOneWidget);

    // Check that the Login button exists
    expect(find.byKey(const Key('loginButton')), findsOneWidget);

    // Enter text into email and password fields
    await tester.enterText(find.byKey(const Key('emailField')), 'test@example.com');
    await tester.enterText(find.byKey(const Key('passwordField')), 'password123');

    // Tap the Login button
    await tester.tap(find.byKey(const Key('loginButton')));
    await tester.pump(); // trigger frame

    // Check if CircularProgressIndicator appears (login loading state)
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
