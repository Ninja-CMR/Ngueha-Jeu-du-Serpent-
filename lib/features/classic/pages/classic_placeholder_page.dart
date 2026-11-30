import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ClassicPlaceholderPage extends StatelessWidget {
  const ClassicPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mode classique')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text('Gameplay classique à développer'),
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
