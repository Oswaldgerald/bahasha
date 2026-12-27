import 'package:flutter/material.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/widgets/button_spinner.dart';
import '../../../../core/widgets/notice_box.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../application/auth_controller.dart';

class ForgotPasswordDialog extends StatefulWidget {
  const ForgotPasswordDialog({super.key, required this.authController});

  final AuthController authController;

  @override
  State<ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<ForgotPasswordDialog> {
  static const _retryMessage =
      'The link could not be requested. Please retry.\n'
      'Imeshindikana. Jaribu tena.';

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() != true) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final message = await widget.authController.requestPasswordReset(
        _emailController.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      messenger.showSnackBar(SnackBar(content: Text(message)));
    } on ApiException catch (error) {
      _showFailure(error.message);
    } on Exception {
      _showFailure(_retryMessage);
    }
  }

  void _showFailure(String message) {
    if (!mounted) return;
    setState(() {
      _submitting = false;
      _error = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('Reset password · Badili nenosiri'),
      content: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteractionIfError,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'We will email you a link to choose a new password.\n'
              'Tutakutumia kiungo kwa barua pepe.',
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _emailController,
              enabled: !_submitting,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              autofocus: true,
              onFieldSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Email · Barua pepe',
                prefixIcon: Icon(Icons.mail_outline_rounded),
              ),
              validator: _validateEmail,
            ),
            if (_error case final message?) ...[
              const SizedBox(height: 14),
              NoticeBox(
                message: message,
                tone: StatusTone.danger,
                icon: Icons.error_outline_rounded,
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel · Ghairi'),
        ),
        FilledButton(
          onPressed: _submitting ? null : _submit,
          child: _submitting
              ? const ButtonSpinner()
              : const Text('Send link · Tuma'),
        ),
      ],
    );
  }

  static String? _validateEmail(String? value) {
    final email = (value ?? '').trim();
    return email.contains('@') && email.contains('.')
        ? null
        : 'Enter a valid email · Weka barua pepe sahihi';
  }
}
