import 'package:flutter/material.dart';

import '../../../../core/constants/app_layout.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/widgets/notice_box.dart';
import '../../../../core/widgets/password_field.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../domain/contact_profile.dart';
import 'contact_input.dart';
import 'form_section.dart';
import 'submit_button.dart';

class ContactProfileForm extends StatefulWidget {
  const ContactProfileForm({
    super.key,
    required this.saved,
    required this.onSave,
    required this.onChanged,
    required this.onSaved,
  });

  final ContactProfile saved;
  final Future<void> Function(
    Map<String, String> changes, {
    String? currentPassword,
  })
  onSave;

  /// Reports whether the form differs from [saved].
  final ValueChanged<bool> onChanged;
  final VoidCallback onSaved;

  @override
  State<ContactProfileForm> createState() => _ContactProfileFormState();
}

class _ContactProfileFormState extends State<ContactProfileForm> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  late final _nameController = _controllerFor(ProfileField.fullName);
  late final _phoneController = _controllerFor(ProfileField.phoneNumber);
  late final _emailController = _controllerFor(ProfileField.email);
  bool _emailChanged = false;
  bool _submitting = false;
  String? _error;
  Map<String, List<String>> _fieldErrors = const {};

  TextEditingController _controllerFor(ProfileField field) =>
      TextEditingController(text: widget.saved[field]);

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Map<String, String> get _changes {
    return ContactProfile({
      ProfileField.fullName: _nameController.text.trim(),
      ProfileField.phoneNumber: _phoneController.text.trim(),
      ProfileField.email: _emailController.text.trim(),
    }).changesFrom(widget.saved);
  }

  /// A rejected value blocks validation until the member edits a field.
  void _handleEdit(String _) {
    final changes = _changes;
    setState(() {
      _emailChanged = changes.containsKey(ProfileField.email.key);
      _fieldErrors = const {};
    });
    widget.onChanged(changes.isNotEmpty);
  }

  Future<void> _submit() async {
    if (_submitting || _formKey.currentState?.validate() != true) return;
    FocusScope.of(context).unfocus();
    final changes = _changes;
    if (changes.isEmpty) {
      widget.onSaved();
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await widget.onSave(
        changes,
        currentPassword: _emailChanged ? _passwordController.text : null,
      );
      if (mounted) widget.onSaved();
    } on ApiException catch (error) {
      _showFailure(error.message, error.fields);
    } on Exception {
      _showFailure(
        'Your details could not be saved. Please retry.\n'
        'Imeshindikana kuhifadhi. Jaribu tena.',
      );
    }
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

  String? _serverError(String key) => _fieldErrors[key]?.join(' ');

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppLayout.pagePadding,
        8,
        AppLayout.pagePadding,
        28,
      ),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteractionIfError,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _fields,
            if (_error case final message?) ...[
              const SizedBox(height: 14),
              NoticeBox(
                message: message,
                tone: StatusTone.danger,
                icon: Icons.error_outline_rounded,
              ),
            ],
            const SizedBox(height: 18),
            SubmitButton(
              label: 'Save changes · Hifadhi',
              submitting: _submitting,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }

  Widget get _fields {
    return FormSection(
      title: 'Name and contacts',
      swahiliTitle: 'Jina na mawasiliano',
      children: [
        ContactInput(
          field: ProfileField.fullName,
          label: 'Full name · Jina kamili',
          icon: Icons.person_outline_rounded,
          controller: _nameController,
          enabled: !_submitting,
          keyboardType: TextInputType.name,
          textCapitalization: TextCapitalization.words,
          serverError: _serverError(ProfileField.fullName.key),
          onChanged: _handleEdit,
          validator: _validateName,
        ),
        ContactInput(
          field: ProfileField.phoneNumber,
          label: 'Phone number · Namba ya simu',
          helper:
              'Start with 0, or + and the country code · '
              'Anza na 0, au + na msimbo wa nchi',
          icon: Icons.phone_outlined,
          controller: _phoneController,
          enabled: !_submitting,
          keyboardType: TextInputType.phone,
          serverError: _serverError(ProfileField.phoneNumber.key),
          onChanged: _handleEdit,
          validator: _validatePhone,
        ),
        ContactInput(
          field: ProfileField.email,
          label: 'Email · Barua pepe',
          icon: Icons.mail_outline_rounded,
          controller: _emailController,
          enabled: !_submitting,
          keyboardType: TextInputType.emailAddress,
          serverError: _serverError(ProfileField.email.key),
          onChanged: _handleEdit,
        ),
        if (_emailChanged)
          PasswordField(
            key: const ValueKey('profile-password'),
            controller: _passwordController,
            label: 'Current password · Nenosiri la sasa',
            helper:
                'Needed to change your email · '
                'Inahitajika kubadili barua pepe',
            enabled: !_submitting,
            serverError: _serverError('current_password'),
            onChanged: _handleEdit,
            onSubmitted: _submit,
            validator: _validatePassword,
          ),
      ],
    );
  }

  static String? _validateName(String? value) {
    return (value ?? '').trim().isEmpty
        ? 'Enter your full name · Weka jina kamili'
        : null;
  }

  static String? _validatePhone(String? value) {
    return (value ?? '').trim().isEmpty
        ? 'Enter your phone number · Weka namba ya simu'
        : null;
  }

  static String? _validatePassword(String? value) {
    return (value ?? '').isEmpty
        ? 'Enter your current password · Weka nenosiri la sasa'
        : null;
  }
}
