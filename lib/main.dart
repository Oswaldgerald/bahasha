import 'package:flutter/material.dart';

import 'core/config/app_config.dart';
import 'core/network/api_client.dart';
import 'core/network/authenticated_api_client.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/connection_problem_screen.dart';
import 'core/widgets/startup_screen.dart';
import 'features/account/data/contact_profile_service.dart';
import 'features/account/data/member_details_service.dart';
import 'features/auth/application/auth_controller.dart';
import 'features/auth/data/auth_service.dart';
import 'features/auth/presentation/login_page.dart';
import 'features/contributions/data/member_api_service.dart';
import 'features/home/presentation/home_shell.dart';
import 'features/payments/data/payment_api_service.dart';

void main() {
  runApp(const BahashaApp());
}

class BahashaApp extends StatefulWidget {
  const BahashaApp({
    super.key,
    this.authController,
    this.memberDataGateway,
    this.contactProfileGateway,
    this.memberDetailsGateway,
    this.paymentGateway,
  });

  final AuthController? authController;
  final MemberDataGateway? memberDataGateway;
  final ContactProfileGateway? contactProfileGateway;
  final MemberDetailsGateway? memberDetailsGateway;
  final PaymentGateway? paymentGateway;

  @override
  State<BahashaApp> createState() => _BahashaAppState();
}

class _BahashaAppState extends State<BahashaApp> {
  late final AuthController _authController;
  late final bool _ownsController;
  late final MemberDataGateway _memberDataGateway;
  late final ContactProfileGateway _contactProfileGateway;
  late final MemberDetailsGateway _memberDetailsGateway;
  late final PaymentGateway _paymentGateway;
  late final ApiClient _apiClient;
  final _navigatorKey = GlobalKey<NavigatorState>();
  bool _wasSignedIn = false;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.authController == null;
    _authController =
        widget.authController ?? AuthController(AuthService.create());
    _apiClient = ApiClient(baseUrl: AppConfig.apiBaseUrl);
    final authenticatedClient = AuthenticatedApiClient(
      apiClient: _apiClient,
      accessToken: () => _authController.session?.accessToken,
      refreshAccessToken: _authController.refreshAccessToken,
    );
    _memberDataGateway =
        widget.memberDataGateway ?? MemberApiService(authenticatedClient);
    _contactProfileGateway =
        widget.contactProfileGateway ??
        ContactProfileService(authenticatedClient);
    _memberDetailsGateway =
        widget.memberDetailsGateway ??
        MemberDetailsService(authenticatedClient);
    _paymentGateway =
        widget.paymentGateway ?? PaymentApiService(authenticatedClient);
    _authController.addListener(_closePagesAfterSignOut);
    _authController.initialize();
  }

  /// Reveals the sign-in page, which replaces the page under all the others.
  void _closePagesAfterSignOut() {
    final signedIn = _authController.status == AuthStatus.signedIn;
    if (_wasSignedIn && !signedIn) {
      _navigatorKey.currentState?.popUntil((route) => route.isFirst);
    }
    _wasSignedIn = signedIn;
  }

  @override
  void dispose() {
    _authController.removeListener(_closePagesAfterSignOut);
    if (_ownsController) _authController.dispose();
    _apiClient.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bahasha',
      navigatorKey: _navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: AnimatedBuilder(
        animation: _authController,
        builder: (context, _) {
          return switch (_authController.status) {
            AuthStatus.initializing => const StartupScreen(),
            AuthStatus.unreachable => ConnectionProblemScreen(
              onRetry: _authController.initialize,
              onSignOut: _authController.logout,
            ),
            AuthStatus.signedIn => HomeShell(
              authController: _authController,
              memberData: _memberDataGateway,
              contactProfile: _contactProfileGateway,
              memberDetails: _memberDetailsGateway,
              paymentGateway: _paymentGateway,
            ),
            AuthStatus.signedOut || AuthStatus.authenticating => LoginPage(
              authController: _authController,
            ),
          };
        },
      ),
    );
  }
}
