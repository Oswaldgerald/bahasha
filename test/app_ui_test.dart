import 'package:bahasha/core/widgets/status_pill.dart';
import 'package:bahasha/features/auth/application/auth_controller.dart';
import 'package:bahasha/features/dashboard/presentation/widgets/category_card.dart';
import 'package:bahasha/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_gateways.dart';

Future<void> _signIn(
  WidgetTester tester, {
  FakeAuthGateway? auth,
  FakePaymentGateway? payments,
  FakeMemberDataGateway? members,
}) async {
  await tester.pumpWidget(
    BahashaApp(
      authController: AuthController(auth ?? FakeAuthGateway()),
      memberDataGateway: members ?? FakeMemberDataGateway(),
      paymentGateway: payments ?? FakePaymentGateway(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField).at(0), '0712 345 678');
  await tester.enterText(find.byType(TextFormField).at(1), 'secret-password');
  await _tap(tester, find.text('Sign in · Ingia'));
}

Future<void> _reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.dragUntilVisible(
      finder,
      find.byType(ListView),
      const Offset(0, -100),
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await _reveal(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _pay(WidgetTester tester) async {
  await _tap(tester, find.text('Ahadi'));
  await _tap(tester, find.byKey(const ValueKey('contribution-week-week-41')));
  final phoneField = find.byKey(const ValueKey('payment-phone'));
  await _reveal(tester, phoneField);
  await tester.enterText(phoneField, '0712 345 678');
  await _tap(tester, find.byKey(const ValueKey('continue-payment')));
  await tester.pump(const Duration(seconds: 3));
  await tester.pumpAndSettle();
}

void _useScreen(WidgetTester tester, Size size, double textScale) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void main() {
  for (final (size, textScale) in [
    (const Size(320, 568), 1.0),
    (const Size(360, 640), 1.0),
    (const Size(360, 640), 2.0),
    (const Size(800, 360), 1.0),
  ]) {
    testWidgets('every screen fits $size at text scale $textScale', (
      tester,
    ) async {
      _useScreen(tester, size, textScale);
      await _signIn(tester);
      await _tap(tester, find.text('Ahadi'));
      await _tap(tester, find.text('History · Historia'));
      await tester.drag(find.byType(ListView), const Offset(0, -900));
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Weeks · Wiki'));
      await tester.drag(find.byType(ListView), const Offset(0, -900));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await _pay(tester);
      expect(find.text('Payment successful'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('phone numbers typed with spaces can sign in', (tester) async {
    final auth = FakeAuthGateway();
    await _signIn(tester, auth: auth);
    expect(auth.lastIdentifier, '0712345678');
  });

  testWidgets('only payable weekly categories show a weeks status', (
    tester,
  ) async {
    _useScreen(tester, const Size(400, 1600), 1);
    await _signIn(tester);
    expect(find.byType(CategoryCard), findsNWidgets(3));
    expect(find.byType(StatusPill), findsOneWidget);
    expect(find.text('3 missing · Hazijalipwa'), findsOneWidget);
  });

  testWidgets('categories without payable weeks say how to pay', (
    tester,
  ) async {
    await _signIn(tester);
    await _tap(tester, find.text('Jengo'));
    expect(
      find.text('Pay through your church · Lipa kupitia kanisa'),
      findsOne,
    );
    expect(find.byType(TabBar), findsNothing);
  });

  testWidgets('totals refresh after paying and leaving with back', (
    tester,
  ) async {
    _useScreen(tester, const Size(400, 1600), 1);
    final members = FakeMemberDataGateway();
    await _signIn(
      tester,
      members: members,
      payments: FakePaymentGateway(onSucceeded: () => members.paid = true),
    );
    await _pay(tester);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('130,000 TZS'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('2 missing · Hazijalipwa'), findsOneWidget);
    expect(find.text('217,000 TZS'), findsOneWidget);
  });

  testWidgets('a failed payment can be tried again with the same details', (
    tester,
  ) async {
    await _signIn(tester, payments: FakePaymentGateway(finalStatus: 'failed'));
    await _pay(tester);
    expect(find.text('Payment not completed'), findsOneWidget);

    await _tap(tester, find.text('Try again · Jaribu tena'));
    final phoneField = find.byKey(const ValueKey('payment-phone'));
    await _reveal(tester, phoneField);
    expect(
      tester.widget<TextFormField>(phoneField).controller?.text,
      '0712 345 678',
    );
  });
}
