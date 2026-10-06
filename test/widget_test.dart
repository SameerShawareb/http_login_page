import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_login_page/pages/login_page.dart';
import 'package:http_login_page/pages/register_page.dart';
import 'package:http_login_page/ProgressHUD.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget wrap(Widget child) => MaterialApp(home: child);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('LoginPage', () {
    testWidgets('shows two fields and a login button', (tester) async {
      await tester.pumpWidget(wrap(const LoginPage()));
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
    });

    testWidgets('password toggle changes the icon', (tester) async {
      await tester.pumpWidget(wrap(const LoginPage()));
      expect(find.byIcon(Icons.visibility_off), findsOneWidget);

      await tester.tap(find.byIcon(Icons.visibility_off));
      await tester.pump();

      expect(find.byIcon(Icons.visibility), findsOneWidget);
    });

    testWidgets('invalid input shows validation errors', (tester) async {
      await tester.pumpWidget(wrap(const LoginPage()));

      await tester.enterText(find.byType(TextFormField).first, 'not-an-email');
      await tester.enterText(find.byType(TextFormField).last, 'ab');
      final button = find.widgetWithText(ElevatedButton, 'Login');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump();

      expect(find.text('Email Id should be valid'), findsOneWidget);
      expect(find.text('Password should be at least 6 characters'),
          findsOneWidget);
    });

    testWidgets('5-character password is rejected', (tester) async {
      await tester.pumpWidget(wrap(const LoginPage()));

      await tester.enterText(find.byType(TextFormField).first, 'a@b.com');
      await tester.enterText(find.byType(TextFormField).last, '12345');
      final button = find.widgetWithText(ElevatedButton, 'Login');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump();

      expect(find.text('Email Id should be valid'), findsNothing);
      expect(find.text('Password should be at least 6 characters'),
          findsOneWidget);
    });

    testWidgets('has a link to the register page', (tester) async {
      await tester.pumpWidget(wrap(const LoginPage()));

      final link = find.text("Don't have an account? Create one");
      await tester.ensureVisible(link);
      await tester.tap(link);
      await tester.pumpAndSettle();

      expect(find.byType(RegisterPage), findsOneWidget);
    });

    testWidgets('remember email checkbox is unchecked by default',
            (tester) async {
          await tester.pumpWidget(wrap(const LoginPage()));
          await tester.pumpAndSettle();

          final checkbox =
          tester.widget<CheckboxListTile>(find.byType(CheckboxListTile));
          expect(find.text('Remember my email'), findsOneWidget);
          expect(checkbox.value, isFalse);
        });

    testWidgets('checkbox can be toggled', (tester) async {
      await tester.pumpWidget(wrap(const LoginPage()));
      await tester.pumpAndSettle();

      final tile = find.byType(CheckboxListTile);
      await tester.ensureVisible(tile);
      await tester.tap(tile);
      await tester.pump();

      expect(tester.widget<CheckboxListTile>(tile).value, isTrue);
    });

    testWidgets('prefills the saved email and checks the box', (tester) async {
      SharedPreferences.setMockInitialValues({'saved_email': 'a@b.com'});
      await tester.pumpWidget(wrap(const LoginPage()));
      await tester.pumpAndSettle();

      expect(find.text('a@b.com'), findsOneWidget);
      final checkbox =
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile));
      expect(checkbox.value, isTrue);
    });
  });

  group('RegisterPage', () {
    testWidgets('shows three fields and a sign up button', (tester) async {
      await tester.pumpWidget(wrap(const RegisterPage()));
      expect(find.byType(TextFormField), findsNWidgets(3));
      expect(find.widgetWithText(ElevatedButton, 'Sign Up'), findsOneWidget);
    });

    testWidgets('mismatched passwords show an error', (tester) async {
      await tester.pumpWidget(wrap(const RegisterPage()));

      await tester.enterText(find.byType(TextFormField).at(0), 'a@b.com');
      await tester.enterText(find.byType(TextFormField).at(1), '123456');
      await tester.enterText(find.byType(TextFormField).at(2), '654321');
      final button = find.widgetWithText(ElevatedButton, 'Sign Up');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump();

      expect(find.text('Passwords do not match'), findsOneWidget);
    });

    testWidgets('short password and bad email show errors', (tester) async {
      await tester.pumpWidget(wrap(const RegisterPage()));

      await tester.enterText(find.byType(TextFormField).at(0), 'nope');
      await tester.enterText(find.byType(TextFormField).at(1), '123');
      await tester.enterText(find.byType(TextFormField).at(2), '123');
      final button = find.widgetWithText(ElevatedButton, 'Sign Up');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump();

      expect(find.text('Email Id should be valid'), findsOneWidget);
      expect(find.text('Password should be at least 6 characters'),
          findsOneWidget);
    });

    testWidgets('login link goes back to the previous page', (tester) async {
      await tester.pumpWidget(wrap(const LoginPage()));

      final toRegister = find.text("Don't have an account? Create one");
      await tester.ensureVisible(toRegister);
      await tester.tap(toRegister);
      await tester.pumpAndSettle();
      expect(find.byType(RegisterPage), findsOneWidget);

      final back = find.text('Already have an account? Login');
      await tester.ensureVisible(back);
      await tester.tap(back);
      await tester.pumpAndSettle();

      expect(find.byType(RegisterPage), findsNothing);
      expect(find.byType(LoginPage), findsOneWidget);
    });
  });

  group('ProgressHUD', () {
    testWidgets('shows spinner only while loading', (tester) async {
      await tester.pumpWidget(
          wrap(const ProgressHUD(inAsyncCall: true, child: SizedBox())));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpWidget(
          wrap(const ProgressHUD(inAsyncCall: false, child: SizedBox())));
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });
}