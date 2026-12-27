import 'package:flutter/material.dart';

import '../../../../core/widgets/content_width.dart';
import '../../../../core/widgets/home_button.dart';
import '../../../../core/widgets/state_message.dart';
import 'discard_dialog.dart';

/// Builds a form for [saved] that reports whether it has unsaved changes, and
/// when it has been saved.
typedef EditorFormBuilder<T> =
    Widget Function(
      T saved,
      ValueChanged<bool> onChanged,
      VoidCallback onSaved,
    );

/// Page that loads something the member may edit, and protects unsaved changes.
class EditorPage<T extends Object> extends StatefulWidget {
  const EditorPage({
    super.key,
    required this.title,
    required this.load,
    required this.onHome,
    required this.formBuilder,
  });

  final String title;
  final Future<T> Function() load;
  final VoidCallback onHome;
  final EditorFormBuilder<T> formBuilder;

  @override
  State<EditorPage<T>> createState() => _EditorPageState<T>();
}

class _EditorPageState<T extends Object> extends State<EditorPage<T>> {
  T? _saved;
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
      final saved = await widget.load();
      if (mounted) setState(() => _saved = saved);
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
          title: Text(widget.title),
          actions: [HomeButton(onPressed: () => _leave(widget.onHome))],
        ),
        body: SafeArea(child: ContentWidth(child: _body)),
      ),
    );
  }

  Widget get _body {
    if (_saved case final saved?) {
      return widget.formBuilder(saved, _setHasChanges, _showSaved);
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
