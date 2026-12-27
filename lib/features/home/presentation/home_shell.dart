import 'package:flutter/material.dart';

import '../../account/data/contact_profile_service.dart';
import '../../account/data/member_details_service.dart';
import '../../account/presentation/account_page.dart';
import '../../auth/application/auth_controller.dart';
import '../../contributions/data/member_api_service.dart';
import '../../dashboard/presentation/landing_page.dart';
import '../../payments/data/payment_api_service.dart';

/// Signed-in frame with the Home and Account destinations.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.authController,
    required this.memberData,
    required this.contactProfile,
    required this.memberDetails,
    required this.paymentGateway,
  });

  final AuthController authController;
  final MemberDataGateway memberData;
  final ContactProfileGateway contactProfile;
  final MemberDetailsGateway memberDetails;
  final PaymentGateway paymentGateway;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _homeTab = 0;
  static const _accountTab = 1;

  int _tab = _homeTab;

  void _selectTab(int tab) => setState(() => _tab = tab);

  void _goHome() {
    Navigator.of(context).popUntil((route) => route.isFirst);
    _selectTab(_homeTab);
  }

  @override
  Widget build(BuildContext context) {
    // Android's back button returns to Home before it leaves the app.
    return PopScope<void>(
      canPop: _tab == _homeTab,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _selectTab(_homeTab);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _tab,
          children: [
            LandingPage(
              memberName: widget.authController.session?.member.fullName ?? '',
              memberData: widget.memberData,
              paymentGateway: widget.paymentGateway,
              onOpenAccount: () => _selectTab(_accountTab),
            ),
            AccountPage(
              authController: widget.authController,
              contactProfile: widget.contactProfile,
              memberDetails: widget.memberDetails,
              onHome: _goHome,
            ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: _selectTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home · Nyumbani',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Account · Akaunti',
            ),
          ],
        ),
      ),
    );
  }
}
