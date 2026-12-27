import 'package:flutter/material.dart';

import '../../domain/member_details.dart';

/// Education picker that writes the chosen level into [controller].
class EducationField extends StatelessWidget {
  const EducationField({
    super.key,
    required this.controller,
    required this.savedValue,
    required this.enabled,
  });

  final TextEditingController controller;
  final String savedValue;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: controller.text,
      isExpanded: true,
      style: Theme.of(context).textTheme.bodyLarge,
      decoration: InputDecoration(
        labelText: DetailField.education.label,
        prefixIcon: const Icon(Icons.school_outlined),
      ),
      items: [
        for (final MapEntry(key: value, value: label) in _choices.entries)
          DropdownMenuItem(
            value: value,
            child: Text(label, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: enabled ? (value) => controller.text = value ?? '' : null,
    );
  }

  bool get _isOlderAnswer =>
      savedValue.isNotEmpty && !educationLevels.containsKey(savedValue);

  /// Education is stored as text, so an older answer stays selectable.
  Map<String, String> get _choices {
    return {
      '': 'Not provided · Haijajazwa',
      for (final MapEntry(key: level, value: swahili)
          in educationLevels.entries)
        level: '$level · $swahili',
      if (_isOlderAnswer) savedValue: savedValue,
    };
  }
}
