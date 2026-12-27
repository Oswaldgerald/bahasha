import 'package:flutter/material.dart';

import '../../../../core/widgets/status_tone.dart';
import '../../domain/payment_data.dart';

/// How each stage of a payment is presented to the member.
enum PaymentOutcome {
  waiting(
    tone: StatusTone.info,
    icon: Icons.phone_android_rounded,
    title: 'Confirm on your phone',
    swahiliTitle: 'Thibitisha kwenye simu yako',
  ),
  succeeded(
    tone: StatusTone.success,
    icon: Icons.check_rounded,
    title: 'Payment successful',
    swahiliTitle: 'Malipo yamekamilika',
  ),
  failed(
    tone: StatusTone.danger,
    icon: Icons.close_rounded,
    title: 'Payment not completed',
    swahiliTitle: 'Malipo hayajakamilika',
  );

  const PaymentOutcome({
    required this.tone,
    required this.icon,
    required this.title,
    required this.swahiliTitle,
  });

  factory PaymentOutcome.of(PaymentIntent intent) {
    if (intent.isSuccessful) return succeeded;
    return intent.isTerminal ? failed : waiting;
  }

  final StatusTone tone;
  final IconData icon;
  final String title;
  final String swahiliTitle;

  String message(PaymentIntent intent) {
    return switch (this) {
      succeeded => 'Your contribution has been recorded.',
      failed =>
        intent.nextAction?.message ??
            'No contribution was recorded. You can try again.',
      waiting =>
        intent.nextAction?.message ??
            'Approve the payment request sent to your phone.',
    };
  }
}
