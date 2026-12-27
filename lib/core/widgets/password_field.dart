import 'package:flutter/material.dart';

/// Password input whose text can be shown while typing.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.validator,
    this.label = 'Password · Nenosiri',
    this.helper,
    this.serverError,
    this.enabled = true,
    this.autofillHint = AutofillHints.password,
    this.textInputAction = TextInputAction.done,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final String label;
  final String? helper;
  final String? serverError;
  final bool enabled;
  final String autofillHint;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  /// Lets the keyboard's Next key reach the next input, not the eye button.
  final _toggleFocus = FocusNode(skipTraversal: true);
  bool _obscured = true;

  @override
  void dispose() {
    _toggleFocus.dispose();
    super.dispose();
  }

  void _toggle() => setState(() => _obscured = !_obscured);

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      enabled: widget.enabled,
      obscureText: _obscured,
      forceErrorText: widget.serverError,
      textInputAction: widget.textInputAction,
      autofillHints: [widget.autofillHint],
      onChanged: widget.onChanged,
      onFieldSubmitted: (_) => widget.onSubmitted?.call(),
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: widget.helper,
        prefixIcon: const Icon(Icons.lock_outline_rounded),
        suffixIcon: IconButton(
          focusNode: _toggleFocus,
          tooltip: _obscured
              ? 'Show password · Onyesha'
              : 'Hide password · Ficha',
          onPressed: _toggle,
          icon: Icon(
            _obscured
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
          ),
        ),
      ),
      validator: widget.validator,
    );
  }
}
