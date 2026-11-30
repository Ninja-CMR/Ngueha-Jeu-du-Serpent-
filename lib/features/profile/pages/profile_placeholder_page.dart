import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ProfilePlaceholderPage extends StatelessWidget {
  const ProfilePlaceholderPage({
    super.key,
    required this.playerId,
    required this.pseudo,
  });

  final int playerId;
  final String pseudo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil / statistiques')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(pseudo),
            Text('Identifiant local : $playerId'),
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
