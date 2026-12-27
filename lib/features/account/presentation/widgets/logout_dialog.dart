import 'package:flutter/material.dart';

class LogoutDialog extends StatelessWidget {
  const LogoutDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Sign out? · Ondoka?'),
      content: const Text(
        'You will need your password to sign in again.\n'
        'Utahitaji nenosiri kuingia tena.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel · Ghairi'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Sign out · Ondoka'),
        ),
      ],
    );
  }
}
