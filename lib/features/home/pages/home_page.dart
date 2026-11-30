import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.playerId, required this.pseudo});

  final int playerId;
  final String pseudo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('NGEHA')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                'Bonjour, $pseudo',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text('Profil local n°$playerId'),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => context.go('/classic'),
                child: const Text('Mode classique'),
              ),
              const SizedBox(height: 12),
              FilledButton.tonal(
                onPressed: () => context.go('/story'),
                child: const Text('Mode histoire'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => context.go('/profile'),
                child: const Text('Profil / statistiques'),
              ),
              OutlinedButton(
                onPressed: () => context.go('/settings'),
                child: const Text('Paramètres'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
