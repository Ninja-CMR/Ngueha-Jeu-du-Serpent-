import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class StoryPlaceholderPage extends StatelessWidget {
  const StoryPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mode histoire')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text('Sélection des chapitres et missions à développer'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.go('/'),
              child: const Text('Retour'),
            ),
          ],
        ),
      ),
    );
  }
}
