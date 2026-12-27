import 'package:flutter/material.dart';

import '../../../core/constants/app_layout.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/home_button.dart';
import '../../../core/widgets/notice_box.dart';
import '../../../core/widgets/password_field.dart';
import '../../../core/widgets/status_tone.dart';
import '../../auth/application/auth_controller.dart';
import 'widgets/form_section.dart';
import 'widgets/submit_button.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({
    super.key,
    required this.authController,
    required this.onHome,
  });

  final AuthController authController;
  final VoidCallback onHome;

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  static const _minimumLength = 8;
  static const _gap = SizedBox(height: 14);

  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _submitting = false;
  String? _error;
  Map<String, List<String>> _fieldErrors = const {};

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || _formKey.currentState?.validate() != true) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await widget.authController.changePassword(
        currentPassword: _currentController.text,
        newPassword: _newController.text,
      );
      if (mounted) _showChanged();
    } on ApiException catch (error) {
      _showFailure(error.message, error.fields);
    } on Exception {
      _showFailure(
        'The password could not be changed. Please retry.\n'
        'Imeshindikana kubadili nenosiri. Jaribu tena.',
      );
    }
  }

  void _showChanged() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Your password is changed · Nenosiri limebadilishwa.'),
      ),
    );
    Navigator.of(context).pop();
  }

  void _showFailure(
    String message, [
    Map<String, List<String>> fieldErrors = const {},
  ]) {
    if (!mounted) return;
    setState(() {
      _submitting = false;
      _error = message;
      _fieldErrors = fieldErrors;
    });
  }

  /// A rejected value blocks validation until the member edits a field.
  void _clearServerErrors(String _) {
    if (_fieldErrors.isEmpty) return;
    setState(() => _fieldErrors = const {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Change password · Nenosiri'),
        actions: [HomeButton(onPressed: widget.onHome)],
      ),
      body: SafeArea(
        child: ContentWidth(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppLayout.pagePadding,
              8,
              AppLayout.pagePadding,
              28,
            ),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteractionIfError,
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _fields,
                    if (_error case final message?) ...[
                      _gap,
                      NoticeBox(
                        message: message,
                        tone: StatusTone.danger,
                        icon: Icons.error_outline_rounded,
                      ),
                    ],
                    const SizedBox(height: 18),
                    SubmitButton(
                      label: 'Change password · Badili',
                      submitting: _submitting,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Other phones using this account will be signed out.\n'
                      'Simu nyingine zenye akaunti hii zitaondolewa.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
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

  Widget get _fields {
    return FormSection(
      title: 'Choose a new password',
      swahiliTitle: 'Chagua nenosiri jipya',
      children: [
        PasswordField(
          key: const ValueKey('current-password'),
          controller: _currentController,
          label: 'Current password · Nenosiri la sasa',
          enabled: !_submitting,
          textInputAction: TextInputAction.next,
          serverError: _fieldErrors['current_password']?.join(' '),
          onChanged: _clearServerErrors,
          validator: _validateCurrent,
        ),
        PasswordField(
          key: const ValueKey('new-password'),
          controller: _newController,
          label: 'New password · Nenosiri jipya',
          helper:
              'At least 8 characters, not only numbers · '
              'Angalau herufi 8, si namba tupu',
          enabled: !_submitting,
          autofillHint: AutofillHints.newPassword,
          textInputAction: TextInputAction.next,
          serverError: _fieldErrors['new_password']?.join(' '),
          onChanged: _clearServerErrors,
          validator: _validateNew,
        ),
        PasswordField(
          key: const ValueKey('confirm-password'),
          controller: _confirmController,
          label: 'Repeat new password · Rudia',
          enabled: !_submitting,
          autofillHint: AutofillHints.newPassword,
          onSubmitted: _submit,
          validator: _validateConfirmation,
        ),
      ],
    );
  }

  static String? _validateCurrent(String? value) {
    return (value ?? '').isEmpty
        ? 'Enter your current password · Weka nenosiri la sasa'
        : null;
  }

  static String? _validateNew(String? value) {
    return (value ?? '').length < _minimumLength
        ? 'Use at least 8 characters · Tumia angalau herufi 8'
        : null;
  }

  String? _validateConfirmation(String? value) {
    return value == _newController.text
        ? null
        : 'The passwords do not match · Manenosiri hayafanani';
  }
}
