import 'package:flutter/material.dart';

import '../../../../core/formatting/phone_number.dart';
import '../../../../core/widgets/button_spinner.dart';
import '../../../../core/widgets/notice_box.dart';
import '../../../../core/widgets/password_field.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../application/auth_controller.dart';
import 'forgot_password_dialog.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key, required this.authController});

  final AuthController authController;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (widget.authController.isBusy) return;
    if (_formKey.currentState?.validate() != true) return;
    FocusScope.of(context).unfocus();
    await widget.authController.login(
      normalizeSignInIdentifier(_identifierController.text),
      _passwordController.text,
    );
  }

  Future<void> _showForgotPassword() async {
    await showDialog<void>(
      context: context,
      builder: (_) =>
          ForgotPasswordDialog(authController: widget.authController),
    );
    // The last input gets the focus back, and its keyboard would cover the
    // confirmation message.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => FocusManager.instance.primaryFocus?.unfocus(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = widget.authController.isBusy;
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteractionIfError,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.authController.errorMessage case final message?) ...[
              NoticeBox(
                message: message,
                tone: StatusTone.danger,
                icon: Icons.error_outline_rounded,
              ),
              const SizedBox(height: 16),
            ],
            TextFormField(
              controller: _identifierController,
              enabled: !isBusy,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              autofillHints: const [
                AutofillHints.username,
                AutofillHints.telephoneNumber,
              ],
              decoration: const InputDecoration(
                labelText: 'Username or phone number',
                helperText: 'Jina la mtumiaji au namba ya simu',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              validator: _validateIdentifier,
            ),
            const SizedBox(height: 14),
            PasswordField(
              controller: _passwordController,
              enabled: !isBusy,
              onSubmitted: _signIn,
              validator: _validatePassword,
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: isBusy ? null : _signIn,
              icon: isBusy
                  ? const ButtonSpinner()
                  : const Icon(Icons.login_rounded),
              label: Text(
                isBusy ? 'Signing in · Inaingia...' : 'Sign in · Ingia',
              ),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: isBusy ? null : _showForgotPassword,
              child: const Text(
                'Forgot password? · Umesahau nenosiri?',
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String? _validateIdentifier(String? value) {
    return (value ?? '').trim().isEmpty
        ? 'Enter your username or phone · Weka jina au simu'
        : null;
  }

  static String? _validatePassword(String? value) {
    return (value ?? '').isEmpty ? 'Enter your password · Weka nenosiri' : null;
  }
}
