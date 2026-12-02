import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../data/repositories/game_repository.dart';
import '../../../models/game_progress.dart';
import '../../../services/storage_service.dart';

class ProfilePlaceholderPage extends StatefulWidget {
  const ProfilePlaceholderPage({
    super.key,
    required this.playerId,
    required this.pseudo,
  });

  final int playerId;
  final String pseudo;

  @override
  State<ProfilePlaceholderPage> createState() => _ProfilePlaceholderPageState();
}

class _ProfilePlaceholderPageState extends State<ProfilePlaceholderPage> {
  final StorageService _storage = StorageService();
  late Future<GameProgress?> _progress;

  @override
  void initState() {
    super.initState();
    _progress = _loadProgress();
  }

  Future<GameProgress?> _loadProgress() async {
    final database = await _storage.openDatabase();
    try {
      return await GameRepository(
        database,
      ).getClassicProgress(widget.playerId);
    } finally {
      await _storage.close();
    }
  }

  void _retry() {
    setState(() => _progress = _loadProgress());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3E7CD),
      appBar: AppBar(
        backgroundColor: const Color(0xFF3B261A),
        foregroundColor: const Color(0xFFFFE7A8),
        title: const Text(
          'MON PROFIL',
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: <Widget>[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3E633A),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: const Color(0xFFD8A94F),
                      width: 3,
                    ),
                  ),
                  child: Column(
                    children: <Widget>[
                      const CircleAvatar(
                        radius: 34,
                        backgroundColor: Color(0xFFFFE7A8),
                        child: Icon(
                          Icons.person_rounded,
                          size: 38,
                          color: Color(0xFF3E633A),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.pseudo,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Joueur local n°${widget.playerId}',
                        style: const TextStyle(color: Color(0xFFE7E0C8)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'MES STATISTIQUES CLASSIQUES',
                    style: TextStyle(
                      color: Color(0xFF4A3725),
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                FutureBuilder<GameProgress?>(
                  future: _progress,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Padding(
                        padding: EdgeInsets.all(28),
                        child: CircularProgressIndicator(
                          color: Color(0xFF4F7B37),
                        ),
                      );
                    }
                    if (snapshot.hasError) {
                      return _ProfileMessage(
                        message: 'Chargement impossible : ${snapshot.error}',
                        onRetry: _retry,
                      );
                    }
                    final progress = snapshot.data;
                    if (progress == null) {
                      return const _ProfileMessage(
                        message:
                            'Joue une première partie classique pour découvrir tes statistiques.',
                      );
                    }
                    return Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: <Widget>[
                        _StatCard(
                          label: 'MEILLEUR SCORE',
                          value: progress.bestScore.toString(),
                          icon: Icons.emoji_events_rounded,
                        ),
                        _StatCard(
                          label: 'PARTIES TERMINÉES',
                          value: progress.gamesPlayed.toString(),
                          icon: Icons.sports_esports_rounded,
                        ),
                        _StatCard(
                          label: 'POINTS CUMULÉS',
                          value: progress.totalScore.toString(),
                          icon: Icons.stars_rounded,
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: () => context.go('/'),
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: const Text('Retour à l’accueil'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF4A3725),
                    side: const BorderSide(color: Color(0xFFB99A69)),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 145,
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF8E8),
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: const Color(0xFFD8B875)),
    ),
    child: Column(
      children: <Widget>[
        Icon(icon, color: const Color(0xFF547B39), size: 26),
        const SizedBox(height: 9),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF39271B),
            fontSize: 24,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF806744),
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
      ],
    ),
  );
}

class _ProfileMessage extends StatelessWidget {
  const _ProfileMessage({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF8E8),
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: const Color(0xFFD8B875)),
    ),
    child: Column(
      children: <Widget>[
        Text(message, textAlign: TextAlign.center),
        if (onRetry != null) ...<Widget>[
          const SizedBox(height: 10),
          TextButton(onPressed: onRetry, child: const Text('Réessayer')),
        ],
      ],
    ),
  );
}
