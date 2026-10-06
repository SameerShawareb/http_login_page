import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_login_page/pages/login_page.dart';
import 'package:http_login_page/ProgressHUD.dart';

Widget wrap(Widget child) => MaterialApp(home: child);

void main() {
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
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();

    expect(find.text('Email Id should be valid'), findsOneWidget);
    expect(find.text('Password should be more than 3 characters'), findsOneWidget);
  });

  testWidgets('ProgressHUD shows spinner only while loading', (tester) async {
    await tester.pumpWidget(wrap(const ProgressHUD(inAsyncCall: true, child: SizedBox())));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpWidget(wrap(const ProgressHUD(inAsyncCall: false, child: SizedBox())));
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}