import 'package:flutter/material.dart';

import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/home_button.dart';
import '../../../core/widgets/state_message.dart';
import '../data/member_details_service.dart';
import '../domain/member_details.dart';
import 'widgets/discard_dialog.dart';
import 'widgets/member_details_form.dart';

class MemberDetailsPage extends StatefulWidget {
  const MemberDetailsPage({
    super.key,
    required this.gateway,
    required this.onHome,
  });

  final MemberDetailsGateway gateway;
  final VoidCallback onHome;

  @override
  State<MemberDetailsPage> createState() => _MemberDetailsPageState();
}

class _MemberDetailsPageState extends State<MemberDetailsPage> {
  MemberDetails? _details;
  bool _failed = false;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_failed) setState(() => _failed = false);
    try {
      final details = await widget.gateway.load();
      if (mounted) setState(() => _details = details);
    } on Exception {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _setHasChanges(bool hasChanges) {
    if (hasChanges != _hasChanges) setState(() => _hasChanges = hasChanges);
  }

  void _showSaved() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Your details are saved · Taarifa zimehifadhiwa.'),
      ),
    );
    Navigator.of(context).pop();
  }

  Future<void> _leave(VoidCallback leave) async {
    final canLeave = !_hasChanges || await confirmDiscard(context);
    if (mounted && canLeave) leave();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<void>(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave(Navigator.of(context).pop);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My details · Taarifa zangu'),
          actions: [HomeButton(onPressed: () => _leave(widget.onHome))],
        ),
        body: SafeArea(child: ContentWidth(child: _body)),
      ),
    );
  }

  Widget get _body {
    if (_details case final details?) {
      return MemberDetailsForm(
        saved: details,
        onSave: widget.gateway.save,
        onChanged: _setHasChanges,
        onSaved: _showSaved,
      );
    }
    if (!_failed) return const Center(child: CircularProgressIndicator());
    return Center(
      child: SingleChildScrollView(
        child: StateMessage(
          icon: Icons.cloud_off_rounded,
          title: 'Could not load your details.',
          swahiliTitle: 'Imeshindikana kupakia taarifa zako.',
          onRetry: _load,
        ),
      ),
    );
  }
}
