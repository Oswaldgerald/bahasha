import 'package:bahasha/core/network/api_exception.dart';
import 'package:bahasha/core/widgets/password_field.dart';
import 'package:bahasha/features/account/domain/contact_profile.dart';
import 'package:bahasha/features/account/domain/member_details.dart';
import 'package:bahasha/features/auth/application/auth_controller.dart';
import 'package:bahasha/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_gateways.dart';

const _accountTab = 'Account · Akaunti';
const _welcome = 'Welcome, Amina Mushi';

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.pumpAndSettle();
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _openAccount(
  WidgetTester tester, {
  FakeAuthGateway? auth,
  FakeContactProfileGateway? contacts,
  FakeMemberDetailsGateway? details,
  FakeMemberDataGateway? members,
  FakePaymentGateway? payments,
}) async {
  await tester.pumpWidget(
    BahashaApp(
      authController: AuthController(auth ?? FakeAuthGateway()),
      memberDataGateway: members ?? FakeMemberDataGateway(),
      contactProfileGateway: contacts ?? FakeContactProfileGateway(),
      memberDetailsGateway: details ?? FakeMemberDetailsGateway(),
      paymentGateway: payments ?? FakePaymentGateway(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField).at(0), 'amina');
  await tester.enterText(find.byType(TextFormField).at(1), 'secret-password');
  await _tap(tester, find.text('Sign in · Ingia'));
  await _tap(tester, find.text(_accountTab).last);
}

const _contacts = 'Name, phone and email';
const _save = 'Save changes · Hifadhi';
final _profilePassword = find.byKey(const ValueKey('profile-password'));

Finder _contact(ProfileField field) => find.byKey(ValueKey(field));

Finder _field(DetailField field) => find.byKey(ValueKey(field));

Future<void> _enterPasswords(
  WidgetTester tester, {
  String next = 'New-Pass-2027',
  String? repeated,
}) async {
  await _tap(tester, find.text('Change password'));
  for (final (key, value) in [
    ('current-password', 'secret-password'),
    ('new-password', next),
    ('confirm-password', repeated ?? next),
  ]) {
    await tester.enterText(find.byKey(ValueKey(key)), value);
  }
  await _tap(tester, find.text('Change password · Badili'));
}

void main() {
  testWidgets('saves only the details that changed', (tester) async {
    final details = FakeMemberDetailsGateway();
    await _openAccount(tester, details: details);
    await _tap(tester, find.text('My details'));
    expect(find.text('Teacher'), findsOneWidget);

    await tester.enterText(_field(DetailField.occupation), ' Nurse ');
    await tester.enterText(_field(DetailField.area), '');
    await _tap(tester, find.text('Diploma · Stashahada'));
    await _tap(tester, find.text('Degree · Shahada').last);
    await _tap(tester, find.text('Save changes · Hifadhi'));

    expect(details.lastChanges, {
      'education': 'Degree',
      'occupation': 'Nurse',
      'residence_area': '',
    });
    expect(find.textContaining('Your details are saved'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
  });

  testWidgets('keeps an education answer that is not in the list', (
    tester,
  ) async {
    final details = FakeMemberDetailsGateway()
      ..details = MemberDetails.fromJson(const {'education': 'Form Six'});
    await _openAccount(tester, details: details);
    await _tap(tester, find.text('My details'));
    expect(find.text('Form Six'), findsOneWidget);
  });

  testWidgets('shows a rejected detail and keeps the typed text', (
    tester,
  ) async {
    final details = FakeMemberDetailsGateway()
      ..error = const ApiException(
        code: 'VALIDATION_ERROR',
        message: 'Your details could not be updated.',
        fields: {
          'occupation': ['Too long.'],
        },
      );
    await _openAccount(tester, details: details);
    await _tap(tester, find.text('My details'));
    await tester.enterText(_field(DetailField.occupation), 'Nurse');
    await _tap(tester, find.text('Save changes · Hifadhi'));
    expect(find.text('Too long.'), findsOneWidget);
    expect(find.text('Nurse'), findsOneWidget);
  });

  testWidgets('asks before unsaved details are lost', (tester) async {
    await _openAccount(tester);
    await _tap(tester, find.text('My details'));
    await tester.enterText(_field(DetailField.occupation), 'Nurse');
    await tester.pumpAndSettle();
    await _tap(tester, find.byTooltip('Home · Nyumbani'));
    await _tap(tester, find.text('Keep editing · Endelea'));
    expect(find.text('Nurse'), findsOneWidget);

    await _tap(tester, find.byTooltip('Home · Nyumbani'));
    await _tap(tester, find.text('Discard · Acha'));
    expect(find.text(_welcome), findsOneWidget);
  });

  testWidgets('changes the name and phone without a password', (tester) async {
    final contacts = FakeContactProfileGateway();
    await _openAccount(tester, contacts: contacts);
    await _tap(tester, find.text(_contacts));
    await tester.enterText(_contact(ProfileField.fullName), ' Amina Juma ');
    await tester.enterText(_contact(ProfileField.phoneNumber), '0711222333');
    await tester.pumpAndSettle();
    expect(_profilePassword, findsNothing);
    await _tap(tester, find.text(_save));

    expect(contacts.saves.single.$1, {
      'full_name': 'Amina Juma',
      'phone_number': '0711222333',
    });
    expect(contacts.saves.single.$2, isNull);
    expect(find.text('Amina Juma'), findsOneWidget);
    await _tap(tester, find.text('Home · Nyumbani').last);
    expect(find.text('Welcome, Amina Juma'), findsOneWidget);
  });

  testWidgets('a new email needs the current password', (tester) async {
    final contacts = FakeContactProfileGateway()
      ..error = const ApiException(
        code: 'VALIDATION_ERROR',
        message: 'The profile could not be updated.',
        statusCode: 422,
        fields: {
          'current_password': ['Enter your current password to change it.'],
        },
      );
    await _openAccount(tester, contacts: contacts);
    await _tap(tester, find.text(_contacts));
    await tester.enterText(_contact(ProfileField.email), 'new@example.test');
    await _tap(tester, find.text(_save));
    expect(contacts.saves, isEmpty);

    await tester.enterText(_profilePassword, 'wrong');
    await _tap(tester, find.text(_save));
    expect(find.textContaining('to change it.'), findsOneWidget);

    contacts.error = null;
    await tester.enterText(_profilePassword, 'secret-password');
    await tester.pumpAndSettle();
    await _tap(tester, find.text(_save));
    expect(contacts.saves.last.$1, {'email': 'new@example.test'});
    expect(contacts.saves.last.$2, 'secret-password');
    expect(find.textContaining('Your details are saved'), findsOneWidget);
  });

  testWidgets('asks before unsaved contacts are lost', (tester) async {
    final contacts = FakeContactProfileGateway();
    await _openAccount(tester, contacts: contacts);
    await _tap(tester, find.text(_contacts));
    await tester.enterText(_contact(ProfileField.fullName), '');
    await _tap(tester, find.text(_save));
    expect(find.textContaining('Enter your full name'), findsOneWidget);
    expect(contacts.saves, isEmpty);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Discard · Acha'), findsOneWidget);
  });

  testWidgets('changes the password', (tester) async {
    final auth = FakeAuthGateway();
    await _openAccount(tester, auth: auth);
    await _enterPasswords(tester);
    expect(auth.passwordChanges, [('secret-password', 'New-Pass-2027')]);
    expect(find.textContaining('Your password is changed'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
  });

  testWidgets('the Next key moves between the password inputs', (tester) async {
    await _openAccount(tester);
    await _tap(tester, find.text('Change password'));
    await tester.showKeyboard(find.byKey(const ValueKey('current-password')));
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    tester.testTextInput.enterText('New-Pass-2027');
    await tester.pumpAndSettle();
    final field = tester.widget<PasswordField>(
      find.byKey(const ValueKey('new-password')),
    );
    expect(field.controller.text, 'New-Pass-2027');
  });

  testWidgets('checks new passwords before sending them', (tester) async {
    final auth = FakeAuthGateway();
    await _openAccount(tester, auth: auth);
    await _enterPasswords(tester, next: 'short', repeated: 'other');
    expect(find.textContaining('Use at least 8 characters'), findsOneWidget);
    expect(find.textContaining('do not match'), findsOneWidget);
    expect(auth.passwordChanges, isEmpty);
  });

  testWidgets('a wrong current password can be corrected', (tester) async {
    final auth = FakeAuthGateway()
      ..passwordError = const ApiException(
        code: 'VALIDATION_ERROR',
        message: 'The password could not be changed.',
        statusCode: 422,
        fields: {
          'current_password': ['Your old password was entered incorrectly.'],
        },
      );
    await _openAccount(tester, auth: auth);
    await _enterPasswords(tester);
    expect(find.textContaining('entered incorrectly'), findsOneWidget);

    auth.passwordError = null;
    await tester.enterText(
      find.byKey(const ValueKey('current-password')),
      'right-password',
    );
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Change password · Badili'));
    expect(auth.passwordChanges.last.$1, 'right-password');
    expect(find.textContaining('Your password is changed'), findsOneWidget);
  });

  testWidgets('back returns from Account to Home', (tester) async {
    await _openAccount(tester);
    expect(find.text(_welcome), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(_welcome), findsOneWidget);
  });

  testWidgets('signs out from the Account page', (tester) async {
    await _openAccount(tester);
    await _tap(tester, find.text('Sign out'));
    await _tap(tester, find.text('Sign out · Ondoka'));
    expect(find.text('Sign in · Ingia'), findsOneWidget);
  });

  testWidgets('the Home button after a payment refreshes the totals', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final members = FakeMemberDataGateway();
    await _openAccount(
      tester,
      members: members,
      payments: FakePaymentGateway(onSucceeded: () => members.paid = true),
    );
    await _tap(tester, find.text('Home · Nyumbani').last);
    await _tap(tester, find.text('Ahadi'));
    await _tap(tester, find.byKey(const ValueKey('contribution-week-week-41')));
    await tester.enterText(
      find.byKey(const ValueKey('payment-phone')),
      '0712345678',
    );
    await _tap(tester, find.byKey(const ValueKey('continue-payment')));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await _tap(tester, find.byTooltip('Home · Nyumbani'));
    expect(find.text('217,000 TZS'), findsOneWidget);
  });

  for (final (size, textScale) in [
    (const Size(320, 568), 1.0),
    (const Size(360, 640), 2.0),
    (const Size(800, 360), 1.0),
  ]) {
    testWidgets('account pages fit $size at text scale $textScale', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _openAccount(tester);
      await _tap(tester, find.text(_contacts));
      await tester.enterText(_contact(ProfileField.email), 'new@example.test');
      await _tap(tester, find.text(_save));
      await _tap(tester, find.byTooltip('Home · Nyumbani'));
      await _tap(tester, find.text('Discard · Acha'));
      await _tap(tester, find.text(_accountTab).last);
      await _tap(tester, find.text('My details'));
      await _tap(tester, find.text('Save changes · Hifadhi'));
      await _enterPasswords(tester, next: 'short');
      expect(tester.takeException(), isNull);
    });
  }
}
