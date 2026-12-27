import 'package:flutter/material.dart';

import 'core/config/app_config.dart';
import 'core/network/api_client.dart';
import 'core/network/authenticated_api_client.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/startup_screen.dart';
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
    this.memberDetailsGateway,
    this.paymentGateway,
  });

  final AuthController? authController;
  final MemberDataGateway? memberDataGateway;
  final MemberDetailsGateway? memberDetailsGateway;
  final PaymentGateway? paymentGateway;

  @override
  State<BahashaApp> createState() => _BahashaAppState();
}

class _BahashaAppState extends State<BahashaApp> {
  late final AuthController _authController;
  late final bool _ownsController;
  late final MemberDataGateway _memberDataGateway;
  late final MemberDetailsGateway _memberDetailsGateway;
  late final PaymentGateway _paymentGateway;
  late final ApiClient _apiClient;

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
    _memberDetailsGateway =
        widget.memberDetailsGateway ??
        MemberDetailsService(authenticatedClient);
    _paymentGateway =
        widget.paymentGateway ?? PaymentApiService(authenticatedClient);
    _authController.initialize();
  }

  @override
  void dispose() {
    if (_ownsController) _authController.dispose();
    _apiClient.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bahasha',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: AnimatedBuilder(
        animation: _authController,
        builder: (context, _) {
          return switch (_authController.status) {
            AuthStatus.initializing => const StartupScreen(),
            AuthStatus.signedIn => HomeShell(
              authController: _authController,
              memberData: _memberDataGateway,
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
