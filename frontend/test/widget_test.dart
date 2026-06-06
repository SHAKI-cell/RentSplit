// test/widget_test.dart
// Widget tests for RentSplit authentication screens.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:rentsplit_proof/screens/auth/signup_screen.dart';
import 'package:rentsplit_proof/screens/auth/login_screen.dart';
import 'package:rentsplit_proof/controllers/auth_controller.dart';

/// Wraps a widget inside GetMaterialApp so GetX works during tests.
Widget _wrap(Widget child) {
  return GetMaterialApp(home: child);
}

void main() {
  setUp(() {
    Get.put(AuthController());
  });

  tearDown(() {
    Get.reset();
  });

  // ── Signup Screen ──────────────────────────────────────────────────────────

  group('SignupScreen', () {
    testWidgets('renders all form fields and submit button',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(const SignupScreen()));

      expect(find.byKey(const Key('signup_name')), findsOneWidget);
      expect(find.byKey(const Key('signup_email')), findsOneWidget);
      expect(find.byKey(const Key('signup_password')), findsOneWidget);
      expect(find.byKey(const Key('signup_confirm_password')), findsOneWidget);
      expect(find.byKey(const Key('signup_submit_btn')), findsOneWidget);
    });

    testWidgets('shows validation error when name is empty',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(const SignupScreen()));

      // Tap submit without filling anything
      await tester.tap(find.byKey(const Key('signup_submit_btn')));
      await tester.pump();

      // Validator returns 'Name is required'
      expect(find.text('Name is required'), findsOneWidget);
    });

    testWidgets('shows validation error when email is invalid',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(const SignupScreen()));

      await tester.enterText(find.byKey(const Key('signup_name')), 'Test User');
      await tester.enterText(
          find.byKey(const Key('signup_email')), 'not-an-email');
      await tester.tap(find.byKey(const Key('signup_submit_btn')));
      await tester.pump();

      expect(find.text('Enter a valid email address'), findsOneWidget);
    });

    testWidgets('shows error when passwords do not match',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(const SignupScreen()));

      await tester.enterText(find.byKey(const Key('signup_name')), 'Test User');
      await tester.enterText(
          find.byKey(const Key('signup_email')), 'test@example.com');
      await tester.enterText(
          find.byKey(const Key('signup_password')), 'password123');
      await tester.enterText(
          find.byKey(const Key('signup_confirm_password')), 'different456');

      await tester.tap(find.byKey(const Key('signup_submit_btn')));
      await tester.pump();

      expect(find.text('Passwords do not match'), findsOneWidget);
    });

    testWidgets('go_to_login_link is present', (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(const SignupScreen()));
      expect(find.byKey(const Key('go_to_login_link')), findsOneWidget);
    });
  });

  // ── Login Screen ───────────────────────────────────────────────────────────

  group('LoginScreen', () {
    testWidgets('renders email, password fields and login button',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(const LoginScreen()));

      expect(find.byKey(const Key('login_email')), findsOneWidget);
      expect(find.byKey(const Key('login_password')), findsOneWidget);
      expect(find.byKey(const Key('login_submit_btn')), findsOneWidget);
    });

    testWidgets('shows validation error when email is empty',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(const LoginScreen()));

      await tester.tap(find.byKey(const Key('login_submit_btn')));
      await tester.pump();

      // Validator returns 'Email is required'
      expect(find.text('Email is required'), findsOneWidget);
    });

    testWidgets('shows validation error when password is empty',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(const LoginScreen()));

      await tester.enterText(
          find.byKey(const Key('login_email')), 'test@example.com');
      await tester.tap(find.byKey(const Key('login_submit_btn')));
      await tester.pump();

      expect(find.text('Password is required'), findsOneWidget);
    });

    testWidgets('go_to_signup_link is present', (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(const LoginScreen()));
      expect(find.byKey(const Key('go_to_signup_link')), findsOneWidget);
    });
  });
}
