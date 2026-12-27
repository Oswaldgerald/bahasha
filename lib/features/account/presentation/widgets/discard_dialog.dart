import 'package:flutter/material.dart';

/// Asks before unsaved changes are lost; true means they may be discarded.
Future<bool> confirmDiscard(BuildContext context) async {
  final discard = await showDialog<bool>(
    context: context,
    builder: (_) => const _DiscardDialog(),
  );
  return discard ?? false;
}

class _DiscardDialog extends StatelessWidget {
  const _DiscardDialog();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Discard changes? · Uache mabadiliko?'),
      content: const Text(
        'Your changes have not been saved.\n'
        'Mabadiliko yako hayajahifadhiwa.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Keep editing · Endelea'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Discard · Acha'),
        ),
      ],
    );
  }
}
