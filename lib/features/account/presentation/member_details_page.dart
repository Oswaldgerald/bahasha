import 'package:flutter/material.dart';

import '../data/member_details_service.dart';
import '../domain/member_details.dart';
import 'widgets/editor_page.dart';
import 'widgets/member_details_form.dart';

class MemberDetailsPage extends StatelessWidget {
  const MemberDetailsPage({
    super.key,
    required this.gateway,
    required this.onHome,
  });

  final MemberDetailsGateway gateway;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    return EditorPage<MemberDetails>(
      title: 'My details · Taarifa zangu',
      load: gateway.load,
      onHome: onHome,
      formBuilder: (saved, onChanged, onSaved) => MemberDetailsForm(
        saved: saved,
        onSave: gateway.save,
        onChanged: onChanged,
        onSaved: onSaved,
      ),
    );
  }
}
