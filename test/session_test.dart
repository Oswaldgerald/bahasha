import 'dart:async';
import 'dart:convert';

import 'package:bahasha/core/network/api_client.dart';
import 'package:bahasha/core/network/api_exception.dart';
import 'package:bahasha/core/network/authenticated_api_client.dart';
import 'package:bahasha/core/storage/token_storage.dart';
import 'package:bahasha/features/auth/application/auth_controller.dart';
import 'package:bahasha/features/auth/data/auth_service.dart';
import 'package:bahasha/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/fake_gateways.dart';
import 'support/memory_token_storage.dart';

/// Rotates tokens like the server: a renewal token used twice ends the session.
class FakeServer {
  int generation = 0;
  int renewals = 0;
  bool offline = false;
  bool offlineForRenewals = false;
  bool sessionEnded = false;

  late final api = ApiClient(
    baseUrl: 'http://localhost:8000/api/v1',
    httpClient: MockClient(_handle),
  );

  void expireAccess() => _accessExpired = true;
  bool _accessExpired = false;

  Future<http.Response> _handle(http.Request request) async {
    await Future<void>.delayed(Duration.zero);
    final path = request.url.path.replaceFirst('/api/v1', '');
    final isRenewal = path == '/auth/token/refresh';
    if (offline || (offlineForRenewals && isRenewal)) {
      throw http.ClientException('offline');
    }
    if (isRenewal) return _renew(request);
    if (path == '/auth/token') return sessionEnded ? _rejected() : _tokens();
    final valid =
        request.headers['Authorization'] == 'Bearer access-$generation';
    return valid && !_accessExpired && !sessionEnded
        ? http.Response(jsonEncode({'full_name': 'Amina Mushi'}), 200)
        : _rejected();
  }

  http.Response _renew(http.Request request) {
    renewals++;
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    if (body['refresh_token'] != 'refresh-$generation') sessionEnded = true;
    if (sessionEnded) return _rejected();
    generation++;
    _accessExpired = false;
    return _tokens();
  }

  http.Response _tokens() => http.Response(
    jsonEncode({
      'access_token': 'access-$generation',
      'refresh_token': 'refresh-$generation',
      'member': {'id': 'member-id', 'full_name': 'Amina Mushi'},
    }),
    200,
  );

  http.Response _rejected() => http.Response(
    jsonEncode({
      'error': {'code': 'TOKEN_REVOKED', 'message': 'Revoked.'},
    }),
    401,
  );
}

class BrokenSecureStorage extends FlutterSecureStorage {
  const BrokenSecureStorage();

  Never _fail() => throw PlatformException(code: 'keystore');

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => _fail();

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => _fail();
}

void main() {
  late FakeServer server;
  late MemoryTokenStorage storage;
  late AuthController controller;
  late AuthenticatedApiClient client;

  setUp(() {
    server = FakeServer();
    storage = MemoryTokenStorage()
      ..tokens = const StoredTokens(
        accessToken: 'access-0',
        refreshToken: 'refresh-0',
      );
    controller = AuthController(
      AuthService(apiClient: server.api, tokenStorage: storage),
    );
    client = AuthenticatedApiClient(
      apiClient: server.api,
      accessToken: () => controller.session?.accessToken,
      refreshAccessToken: controller.refreshAccessToken,
    );
  });

  test('simultaneous requests renew an expired sign-in once', () async {
    await controller.initialize();
    server.expireAccess();
    await Future.wait([for (var i = 0; i < 5; i++) client.getJson('/me')]);
    expect(server.renewals, 1);
    expect(controller.status, AuthStatus.signedIn);
    expect(storage.tokens?.refreshToken, 'refresh-1');

    server.expireAccess();
    await client.getJson('/me');
    expect(server.renewals, 2);
  });

  test('a network drop during a renewal keeps the member signed in', () async {
    await controller.initialize();
    server
      ..expireAccess()
      ..offlineForRenewals = true;
    await expectLater(
      client.getJson('/me'),
      throwsA(
        isA<ApiException>().having((e) => e.code, 'code', 'NETWORK_ERROR'),
      ),
    );
    expect(controller.status, AuthStatus.signedIn);
    expect(storage.tokens, isNotNull);

    server.offlineForRenewals = false;
    await client.getJson('/me');
    expect(controller.status, AuthStatus.signedIn);
  });

  test('a refused renewal signs the member out with an explanation', () async {
    await controller.initialize();
    server.sessionEnded = true;
    await expectLater(client.getJson('/me'), throwsA(isA<ApiException>()));
    expect(controller.status, AuthStatus.signedOut);
    expect(controller.errorMessage, contains('Your session has ended'));
    expect(storage.tokens, isNull);
  });

  for (final turnsBeforeSignOut in [0, 1, 2]) {
    test('signing out during a renewal does not restore the sign-in '
        '($turnsBeforeSignOut)', () async {
      await controller.initialize();
      server.expireAccess();
      final request = client.getJson('/me').then<void>((_) {}, onError: (_) {});
      for (var i = 0; i < turnsBeforeSignOut; i++) {
        await Future<void>.delayed(Duration.zero);
      }
      await controller.logout();
      await request;
      expect(controller.status, AuthStatus.signedOut);
      expect(controller.errorMessage, isNull);
      expect(storage.tokens, isNull);
    });
  }

  test('sign-in works when secure storage fails', () async {
    final broken = AuthController(
      AuthService(
        apiClient: server.api,
        tokenStorage: SecureTokenStorage(storage: const BrokenSecureStorage()),
      ),
    );
    await broken.initialize();
    expect(broken.status, AuthStatus.signedOut);
    expect(broken.errorMessage, contains('could not be opened'));

    expect(await broken.login('amina', 'secret-password'), isTrue);
    expect(broken.status, AuthStatus.signedIn);
    expect(await broken.refreshAccessToken(), 'access-1');
  });

  testWidgets('sign-in errors clear once the input is corrected', (
    tester,
  ) async {
    storage.tokens = null;
    await tester.pumpWidget(BahashaApp(authController: controller));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in · Ingia'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Enter your username'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'amina');
    await tester.pumpAndSettle();
    expect(find.textContaining('Enter your username'), findsNothing);
  });

  testWidgets('the keyboard stays closed after a password reset', (
    tester,
  ) async {
    storage.tokens = null;
    await tester.pumpWidget(
      BahashaApp(authController: AuthController(FakeAuthGateway())),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, 'wrong');
    await tester.ensureVisible(find.textContaining('Forgot password?'));
    await tester.tap(find.textContaining('Forgot password?'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, 'a@example.test');
    await tester.tap(find.text('Send link · Tuma'));
    await tester.pumpAndSettle();
    expect(find.text('Reset instructions sent.'), findsOneWidget);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  test('a wrong password is explained in both languages', () async {
    server.sessionEnded = true;
    expect(await controller.login('amina', 'wrong'), isFalse);
    expect(controller.errorMessage, contains('Wrong username'));
    expect(controller.errorMessage, contains('si sahihi'));
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      BahashaApp(
        authController: controller,
        memberDataGateway: FakeMemberDataGateway(),
        paymentGateway: FakePaymentGateway(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('opening offline explains the problem and can be retried', (
    tester,
  ) async {
    server.offline = true;
    await pumpApp(tester);
    expect(find.textContaining('You are still signed in'), findsOneWidget);
    expect(find.text('Sign in · Ingia'), findsNothing);
    expect(storage.tokens, isNotNull);

    server.offline = false;
    await tester.tap(find.text('Retry · Jaribu tena'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome, Amina Mushi'), findsOneWidget);
  });

  testWidgets('an ended session closes the open category page', (tester) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester);
    await tester.tap(find.text('Ahadi'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('contribution-week-week-41')), findsOne);

    server.sessionEnded = true;
    unawaited(controller.refreshAccessToken());
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('contribution-week-week-41')),
      findsNothing,
    );
    expect(find.text('Sign in · Ingia'), findsOneWidget);
    expect(find.textContaining('Your session has ended'), findsOneWidget);
  });
}
