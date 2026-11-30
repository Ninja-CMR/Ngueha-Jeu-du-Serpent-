import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SettingsPlaceholderPage extends StatelessWidget {
  const SettingsPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: Center(
        child: FilledButton(
          onPressed: () => context.go('/'),
          child: const Text('Retour'),
        ),
      ),
    );
  }
}
