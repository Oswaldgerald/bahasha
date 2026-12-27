import 'package:flutter/material.dart';

import '../../domain/contact_profile.dart';

/// Text input for one of the member's contact details.
class ContactInput extends StatelessWidget {
  const ContactInput({
    super.key,
    required this.field,
    required this.label,
    required this.icon,
    required this.controller,
    required this.enabled,
    required this.keyboardType,
    required this.onChanged,
    this.helper,
    this.serverError,
    this.textCapitalization = TextCapitalization.none,
    this.validator,
  });

  final ProfileField field;
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final bool enabled;
  final TextInputType keyboardType;
  final ValueChanged<String> onChanged;
  final String? helper;
  final String? serverError;
  final TextCapitalization textCapitalization;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: ValueKey(field),
      controller: controller,
      enabled: enabled,
      maxLength: field.maxLength,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      textInputAction: TextInputAction.next,
      autocorrect: false,
      forceErrorText: serverError,
      onChanged: onChanged,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        prefixIcon: Icon(icon),
        counterText: '',
      ),
    );
  }
}
