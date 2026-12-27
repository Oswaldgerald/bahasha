import 'package:flutter/material.dart';

/// App-bar action that returns to the Home page from any page opened above it.
class HomeButton extends StatelessWidget {
  const HomeButton({super.key, this.onPressed});

  /// Replaces the default of closing every page above the first one.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Home · Nyumbani',
      onPressed:
          onPressed ??
          () => Navigator.of(context).popUntil((route) => route.isFirst),
      icon: const Icon(Icons.home_outlined),
    );
  }
}
