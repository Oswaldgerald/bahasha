import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'content_width.dart';
import 'state_message.dart';

/// Shown at opening when the saved sign-in could not be checked.
class ConnectionProblemScreen extends StatelessWidget {
  const ConnectionProblemScreen({
    super.key,
    required this.onRetry,
    required this.onSignOut,
  });

  final VoidCallback onRetry;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(
          child: ContentWidth(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StateMessage(
                      icon: Icons.cloud_off_rounded,
                      title:
                          'Could not reach Bahasha. You are still signed in. '
                          'Check your connection and retry.',
                      swahiliTitle:
                          'Imeshindikana kuunganisha. Bado umeingia kwenye '
                          'akaunti yako. Angalia mtandao kisha jaribu tena.',
                      onRetry: onRetry,
                    ),
                    TextButton(
                      onPressed: onSignOut,
                      child: const Text('Sign out · Ondoka'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
