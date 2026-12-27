import 'package:flutter/material.dart';

import '../data/contact_profile_service.dart';
import '../domain/contact_profile.dart';
import 'widgets/contact_profile_form.dart';
import 'widgets/editor_page.dart';

class ContactProfilePage extends StatelessWidget {
  const ContactProfilePage({
    super.key,
    required this.gateway,
    required this.onNameSaved,
    required this.onHome,
  });

  final ContactProfileGateway gateway;

  /// Receives the member's name as the server saved it.
  final ValueChanged<String> onNameSaved;
  final VoidCallback onHome;

  Future<void> _save(
    Map<String, String> changes, {
    String? currentPassword,
  }) async {
    final saved = await gateway.save(changes, currentPassword: currentPassword);
    onNameSaved(saved[ProfileField.fullName]);
  }

  @override
  Widget build(BuildContext context) {
    return EditorPage<ContactProfile>(
      title: 'Contacts · Mawasiliano',
      load: gateway.load,
      onHome: onHome,
      formBuilder: (saved, onChanged, onSaved) => ContactProfileForm(
        saved: saved,
        onSave: _save,
        onChanged: onChanged,
        onSaved: onSaved,
      ),
    );
  }
}
