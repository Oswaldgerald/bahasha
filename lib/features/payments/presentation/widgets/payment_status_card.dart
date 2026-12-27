import 'package:flutter/material.dart';

import '../../../../core/widgets/button_spinner.dart';
import '../../../../core/widgets/notice_box.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../contributions/presentation/contribution_ui.dart';
import '../../domain/payment_data.dart';
import '../payment_provider_name.dart';
import 'payment_outcome.dart';

/// Replaces the form once a request is sent: what happened, the receipt
/// details, and the one action that makes sense next.
class PaymentStatusCard extends StatelessWidget {
  const PaymentStatusCard({
    super.key,
    required this.intent,
    required this.checking,
    required this.error,
    required this.onCheckStatus,
    required this.onDone,
    required this.onRetry,
  });

  final PaymentIntent intent;
  final bool checking;
  final String? error;
  final VoidCallback onCheckStatus;
  final VoidCallback onDone;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final outcome = PaymentOutcome.of(intent);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 26, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _OutcomeHeading(outcome: outcome, message: outcome.message(intent)),
            const SizedBox(height: 22),
            const Divider(),
            _ReceiptRow(
              label: 'Amount · Kiasi',
              value: formatMoney(intent.amount),
            ),
            _ReceiptRow(
              label: 'Method · Njia',
              value: paymentProviderName(intent.provider),
            ),
            _ReceiptRow(label: 'Reference · Namba', value: intent.reference),
            const SizedBox(height: 16),
            if (error case final message?) ...[
              NoticeBox(
                message: message,
                tone: StatusTone.danger,
                icon: Icons.error_outline_rounded,
              ),
              const SizedBox(height: 16),
            ],
            switch (outcome) {
              PaymentOutcome.succeeded => FilledButton(
                onPressed: onDone,
                child: const Text('Done · Maliza'),
              ),
              PaymentOutcome.failed => FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.replay_rounded),
                label: const Text('Try again · Jaribu tena'),
              ),
              PaymentOutcome.waiting => OutlinedButton.icon(
                onPressed: checking ? null : onCheckStatus,
                icon: checking
                    ? const ButtonSpinner()
                    : const Icon(Icons.refresh_rounded),
                label: const Text('Check status · Angalia hali'),
              ),
            },
          ],
        ),
      ),
    );
  }
}

class _OutcomeHeading extends StatelessWidget {
  const _OutcomeHeading({required this.outcome, required this.message});

  final PaymentOutcome outcome;
  final String message;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      liveRegion: true,
      child: Column(
        children: [
          CircleAvatar(
            radius: 34,
            backgroundColor: outcome.tone.background,
            foregroundColor: outcome.tone.foreground,
            child: Icon(outcome.icon, size: 34),
          ),
          const SizedBox(height: 14),
          Text(
            outcome.title,
            textAlign: TextAlign.center,
            style: textTheme.titleLarge,
          ),
          Text(
            outcome.swahiliTitle,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: textTheme.bodySmall)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
