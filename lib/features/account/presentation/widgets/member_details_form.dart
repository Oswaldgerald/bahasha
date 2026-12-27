import 'package:flutter/material.dart';

import '../../../../core/constants/app_layout.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/widgets/notice_box.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../domain/member_details.dart';
import 'education_field.dart';
import 'form_section.dart';
import 'submit_button.dart';

class MemberDetailsForm extends StatefulWidget {
  const MemberDetailsForm({
    super.key,
    required this.saved,
    required this.onSave,
    required this.onChanged,
    required this.onSaved,
  });

  final MemberDetails saved;
  final Future<MemberDetails> Function(Map<String, String> changes) onSave;

  /// Reports whether the form differs from [saved].
  final ValueChanged<bool> onChanged;
  final VoidCallback onSaved;

  @override
  State<MemberDetailsForm> createState() => _MemberDetailsFormState();
}

class _MemberDetailsFormState extends State<MemberDetailsForm> {
  late final Map<DetailField, TextEditingController> _controllers = {
    for (final field in DetailField.values)
      field: TextEditingController(text: widget.saved[field])
        ..addListener(_reportChanges),
  };
  bool _submitting = false;
  String? _error;
  Map<String, List<String>> _fieldErrors = const {};

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Map<String, String> get _changes {
    final edited = MemberDetails({
      for (final MapEntry(key: field, value: controller)
          in _controllers.entries)
        field: controller.text.trim(),
    });
    return edited.changesFrom(widget.saved);
  }

  void _reportChanges() => widget.onChanged(_changes.isNotEmpty);

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final changes = _changes;
    if (changes.isEmpty) {
      widget.onSaved();
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
      _fieldErrors = const {};
    });
    try {
      await widget.onSave(changes);
      if (!mounted) return;
      widget.onSaved();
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

  @override
  Widget build(BuildContext context) {
    // A Column keeps every input alive, unlike a lazy ListView.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppLayout.pagePadding,
        8,
        AppLayout.pagePadding,
        28,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FormSection(
            title: 'Education and work',
            swahiliTitle: 'Elimu na kazi',
            children: [
              EducationField(
                controller: _controllerFor(DetailField.education),
                savedValue: widget.saved[DetailField.education],
                enabled: !_submitting,
              ),
              _input(DetailField.occupation, Icons.work_outline_rounded),
              _input(DetailField.workplace, Icons.business_outlined),
              _input(DetailField.skills, Icons.handyman_outlined),
            ],
          ),
          const SizedBox(height: 14),
          FormSection(
            title: 'Residence',
            swahiliTitle: 'Mahali unapoishi',
            children: [
              _input(DetailField.area, Icons.location_on_outlined),
              _input(DetailField.neighborhood, Icons.holiday_village_outlined),
              _input(DetailField.street, Icons.signpost_outlined),
              _input(DetailField.houseNumber, Icons.home_work_outlined),
              _input(DetailField.directions, Icons.directions_outlined),
            ],
          ),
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
    );
  }

  TextEditingController _controllerFor(DetailField field) =>
      _controllers[field] ?? (throw StateError('No input for ${field.key}'));

  Widget _input(DetailField field, IconData icon) {
    return _DetailInput(
      field: field,
      icon: icon,
      controller: _controllerFor(field),
      enabled: !_submitting,
      error: _fieldErrors[field.key]?.join(' '),
    );
  }
}

class _DetailInput extends StatelessWidget {
  const _DetailInput({
    required this.field,
    required this.icon,
    required this.controller,
    required this.enabled,
    required this.error,
  });

  final DetailField field;
  final IconData icon;
  final TextEditingController controller;
  final bool enabled;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: ValueKey(field),
      controller: controller,
      enabled: enabled,
      maxLength: field.maxLength,
      textInputAction: TextInputAction.next,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        labelText: field.label,
        prefixIcon: Icon(icon),
        errorText: error,
        counterText: '',
      ),
    );
  }
}
