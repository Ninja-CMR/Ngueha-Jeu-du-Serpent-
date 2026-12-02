import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../data/repositories/mission_repository.dart';
import '../../../models/story_mission.dart';
import '../../../services/storage_service.dart';
import '../../shared/widgets/maquette_page.dart';

Future<List<StoryMissionProgress>> _loadCampaignProgress(int playerId) async {
  final storage = StorageService();
  try {
    final database = await storage.openDatabase();
    return await MissionRepository(
      database,
    ).getCampaignProgress(playerId);
  } finally {
    await storage.close();
  }
}

class StoryMapPage extends StatefulWidget {
  const StoryMapPage({super.key, required this.playerId});

  final int playerId;

  @override
  State<StoryMapPage> createState() => _StoryMapPageState();
}

class _StoryMapPageState extends State<StoryMapPage> {
  late Future<List<StoryMissionProgress>> _progressFuture;
  int? _selectedLevel;

  @override
  void initState() {
    super.initState();
    _progressFuture = _loadCampaignProgress(widget.playerId);
  }

  void _reload() {
    setState(() {
      _progressFuture = _loadCampaignProgress(widget.playerId);
    });
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<StoryMissionProgress>>(
    future: _progressFuture,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return _CampaignLoadError(error: snapshot.error, onRetry: _reload);
      }
      if (!snapshot.hasData) {
        return const _CampaignLoadingScreen();
      }
      final missions = snapshot.data!;
      final nextAvailable = missions.firstWhere(
        (mission) => mission.isUnlocked && !mission.isCompleted,
        orElse: () => missions.lastWhere(
          (mission) => mission.isUnlocked,
          orElse: () => missions.first,
        ),
      );
      final selected = missions.firstWhere(
        (mission) => mission.definition.level == _selectedLevel,
        orElse: () => nextAvailable,
      );

      return MaquettePage(
        pageNumber: 4,
        overlays: <MaquetteOverlay>[
          for (final mission in missions)
            MaquetteOverlay(
              bounds: _nodeBounds[mission.definition.level]!,
              child: _MissionMapNode(
                mission: mission,
                selected: mission.definition.level == selected.definition.level,
                onTap: () {
                  if (!mission.isUnlocked) {
                    final previousLevel = mission.definition.level - 1;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Terminez le niveau $previousLevel pour débloquer celui-ci.',
                        ),
                      ),
                    );
                    return;
                  }
                  setState(() => _selectedLevel = mission.definition.level);
                },
              ),
            ),
          MaquetteOverlay(
            bounds: const Rect.fromLTRB(0.025, 0.885, 0.64, 0.99),
            child: _SelectedMissionCard(mission: selected),
          ),
        ],
        hotspots: <MaquetteHotspot>[
          MaquetteHotspot(
            bounds: const Rect.fromLTRB(0.03, 0.02, 0.16, 0.10),
            label: 'Retour au choix des modes',
            onTap: () => context.go('/modes'),
          ),
          MaquetteHotspot(
            bounds: const Rect.fromLTRB(0.65, 0.90, 0.98, 0.99),
            label: 'Ouvrir ${selected.definition.title}',
            onTap: selected.isUnlocked
                ? () => context.go(
                    '/story/mission/${selected.definition.level}',
                  )
                : () {},
          ),
        ],
      );
    },
  );
}

const Map<int, Rect> _nodeBounds = <int, Rect>{
  1: Rect.fromLTRB(0.17, 0.15, 0.39, 0.30),
  2: Rect.fromLTRB(0.54, 0.235, 0.77, 0.37),
  3: Rect.fromLTRB(0.27, 0.375, 0.49, 0.52),
  4: Rect.fromLTRB(0.56, 0.475, 0.79, 0.625),
  5: Rect.fromLTRB(0.20, 0.58, 0.43, 0.73),
  6: Rect.fromLTRB(0.54, 0.69, 0.82, 0.85),
};

class _MissionMapNode extends StatelessWidget {
  const _MissionMapNode({
    required this.mission,
    required this.selected,
    required this.onTap,
  });

  final StoryMissionProgress mission;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = !mission.isUnlocked
        ? const Color(0xFF68645A)
        : mission.isCompleted
        ? const Color(0xFF379447)
        : const Color(0xFFD49A32);
    final label = !mission.isUnlocked
        ? 'Niveau ${mission.definition.level} verrouillé'
        : mission.isCompleted
        ? 'Niveau ${mission.definition.level} terminé'
        : 'Niveau ${mission.definition.level} disponible';

    return Semantics(
      label: label,
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.96),
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? const Color(0xFFFFED8A) : Colors.white,
                width: selected ? 4 : 2,
              ),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: Color(0xAA28180E),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Center(
              child: !mission.isUnlocked
                  ? const Icon(
                      Icons.lock_rounded,
                      color: Colors.white,
                      size: 25,
                    )
                  : mission.isCompleted
                  ? const Icon(
                      Icons.check_circle_rounded,
                      color: Colors.white,
                      size: 29,
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        if (mission.definition.isBoss)
                          const Icon(
                            Icons.crisis_alert_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        Text(
                          '${mission.definition.level}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.w900,
                            shadows: <Shadow>[
                              Shadow(
                                color: Colors.black54,
                                offset: Offset(1, 2),
                                blurRadius: 2,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectedMissionCard extends StatelessWidget {
  const _SelectedMissionCard({required this.mission});

  final StoryMissionProgress mission;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(
      color: const Color(0xFFF4E4C2),
      borderRadius: BorderRadius.circular(9),
      border: Border.all(color: const Color(0xFF52321B), width: 2),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            '${mission.definition.title.toUpperCase()}'
            '${mission.isCompleted ? '  •  TERMINÉ' : ''}',
            style: const TextStyle(
              color: Color(0xFF52321B),
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(height: 1),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            '${mission.definition.foodTarget} pommes  •  08:00'
            '  •  Record ${mission.bestScore}',
            style: const TextStyle(
              color: Color(0xFF70451F),
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );
}

class StoryMissionDetailsPage extends StatefulWidget {
  const StoryMissionDetailsPage({
    super.key,
    required this.playerId,
    required this.level,
  });

  final int playerId;
  final int level;

  @override
  State<StoryMissionDetailsPage> createState() =>
      _StoryMissionDetailsPageState();
}

class _StoryMissionDetailsPageState extends State<StoryMissionDetailsPage> {
  late Future<List<StoryMissionProgress>> _progressFuture;

  @override
  void initState() {
    super.initState();
    _progressFuture = _loadCampaignProgress(widget.playerId);
  }

  void _reload() {
    setState(() {
      _progressFuture = _loadCampaignProgress(widget.playerId);
    });
  }

  @override
  Widget build(BuildContext context) =>
      FutureBuilder<List<StoryMissionProgress>>(
        future: _progressFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _CampaignLoadError(error: snapshot.error, onRetry: _reload);
          }
          if (!snapshot.hasData) return const _CampaignLoadingScreen();

          final mission = snapshot.data!.firstWhere(
            (item) => item.definition.level == widget.level,
          );
          final definition = mission.definition;
          final bossIntro = definition.isBoss
              ? 'Évitez le boss et récoltez ${definition.foodTarget} pommes avant la fin du temps.'
              : '${definition.description} Vous avez 8 minutes.';
          final reward =
              '+5 POMMES AVANT 02:00  •  RECORD ${mission.bestScore}';

          return MaquettePage(
            pageNumber: 5,
            overlays: <MaquetteOverlay>[
              MaquetteOverlay(
                bounds: const Rect.fromLTRB(0.44, 0.126, 0.56, 0.185),
                child: _DetailText(
                  text: '${definition.level}',
                  fontSize: 26,
                  color: const Color(0xFF3B2517),
                ),
              ),
              MaquetteOverlay(
                bounds: const Rect.fromLTRB(0.1, 0.252, 0.9, 0.338),
                child: _DetailText(
                  text: definition.title.toUpperCase(),
                  fontSize: 20,
                  color: const Color(0xFFFFD35E),
                  stroke: true,
                ),
              ),
              MaquetteOverlay(
                bounds: const Rect.fromLTRB(0.18, 0.374, 0.9, 0.448),
                child: _DetailText(
                  text: bossIntro,
                  fontSize: 13,
                  color: const Color(0xFF3B2517),
                ),
              ),
              MaquetteOverlay(
                bounds: const Rect.fromLTRB(0.19, 0.497, 0.43, 0.548),
                child: _DetailText(
                  text: '${definition.foodTarget}',
                  fontSize: 22,
                  color: const Color(0xFF3B2517),
                ),
              ),
              const MaquetteOverlay(
                bounds: Rect.fromLTRB(0.59, 0.497, 0.84, 0.548),
                child: _DetailText(
                  text: '08:00',
                  fontSize: 22,
                  color: Color(0xFF3B2517),
                ),
              ),
              MaquetteOverlay(
                bounds: const Rect.fromLTRB(0.13, 0.681, 0.77, 0.739),
                child: _DetailText(
                  text: reward,
                  fontSize: 11,
                  color: const Color(0xFF3B2517),
                ),
              ),
            ],
            hotspots: <MaquetteHotspot>[
              MaquetteHotspot(
                bounds: const Rect.fromLTRB(0.84, 0.12, 0.96, 0.20),
                label: 'Fermer les détails du niveau',
                onTap: () => context.go('/story/map'),
              ),
              MaquetteHotspot(
                bounds: const Rect.fromLTRB(0.09, 0.77, 0.91, 0.87),
                label: 'Commencer le niveau ${definition.level}',
                onTap: mission.isUnlocked
                    ? () => context.go('/story/game/${definition.level}')
                    : () => context.go('/story/map'),
              ),
            ],
          );
        },
      );
}

class _DetailText extends StatelessWidget {
  const _DetailText({
    required this.text,
    required this.fontSize,
    required this.color,
    this.stroke = false,
  });

  final String text;
  final double fontSize;
  final Color color;
  final bool stroke;

  @override
  Widget build(BuildContext context) => Center(
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          shadows: stroke
              ? const <Shadow>[
                  Shadow(
                    color: Color(0xFF43240D),
                    offset: Offset(2, 3),
                    blurRadius: 1,
                  ),
                ]
              : null,
        ),
      ),
    ),
  );
}

class StoryLevelCompletePage extends StatelessWidget {
  const StoryLevelCompletePage({
    super.key,
    required this.level,
    required this.score,
    required this.foodCollected,
    required this.bonusApples,
  });

  final int level;
  final int score;
  final int foodCollected;
  final int bonusApples;

  @override
  Widget build(BuildContext context) {
    final mission = StoryMissionDefinition.forLevel(level);
    return MaquettePage(
      pageNumber: 8,
      overlays: <MaquetteOverlay>[
        MaquetteOverlay(
          bounds: const Rect.fromLTRB(0.07, 0.074, 0.93, 0.155),
          child: ColoredBox(
            color: const Color(0xFFB63B32),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  level == 6 ? 'BOSS VAINCU !' : 'NIVEAU $level TERMINÉ !',
                  style: const TextStyle(
                    color: Color(0xFFFFD35E),
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
        ),
        MaquetteOverlay(
          bounds: const Rect.fromLTRB(0.35, 0.455, 0.66, 0.52),
          child: _ResultValue(value: score.toString()),
        ),
        MaquetteOverlay(
          bounds: const Rect.fromLTRB(0.73, 0.537, 0.89, 0.576),
          child: _ResultValue(
            value: '$foodCollected/${mission.foodTarget}',
            color: const Color(0xFF3B2517),
          ),
        ),
        MaquetteOverlay(
          bounds: const Rect.fromLTRB(0.73, 0.608, 0.89, 0.646),
          child: _ResultValue(
            value: '+$bonusApples',
            color: const Color(0xFF328445),
          ),
        ),
      ],
      hotspots: <MaquetteHotspot>[
        MaquetteHotspot(
          bounds: const Rect.fromLTRB(0.10, 0.75, 0.45, 0.83),
          label: 'Rejouer le niveau $level',
          onTap: () => context.go('/story/game/$level'),
        ),
        MaquetteHotspot(
          bounds: const Rect.fromLTRB(0.47, 0.75, 0.91, 0.83),
          label: level == 6
              ? 'Voir le chapitre final'
              : 'Continuer vers le niveau ${level + 1}',
          onTap: () => context.go(
            level == 6 ? '/story/final' : '/story/mission/${level + 1}',
          ),
        ),
      ],
    );
  }
}

class _ResultValue extends StatelessWidget {
  const _ResultValue({
    required this.value,
    this.color = Colors.white,
  });

  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xFFF4E4C2),
    child: Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 19,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    ),
  );
}

class StoryEpiloguePage extends StatelessWidget {
  const StoryEpiloguePage({super.key});

  @override
  Widget build(BuildContext context) => MaquettePage(
    pageNumber: 10,
    overlays: const <MaquetteOverlay>[
      MaquetteOverlay(
        bounds: Rect.fromLTRB(0.095, 0.354, 0.905, 0.49),
        child: _EndingDialogue(),
      ),
      MaquetteOverlay(
        bounds: Rect.fromLTRB(0.69, 0.586, 0.88, 0.641),
        child: _DetailText(
          text: '18/18',
          fontSize: 18,
          color: Color(0xFF3B2517),
        ),
      ),
    ],
    hotspots: <MaquetteHotspot>[
      MaquetteHotspot(
        bounds: const Rect.fromLTRB(0.08, 0.79, 0.92, 0.87),
        label: 'Rejouer l’histoire',
        onTap: () => context.go('/story'),
      ),
      MaquetteHotspot(
        bounds: const Rect.fromLTRB(0.08, 0.89, 0.92, 0.97),
        label: 'Explorer les niveaux',
        onTap: () => context.go('/story/map'),
      ),
    ],
  );
}

class _EndingDialogue extends StatelessWidget {
  const _EndingDialogue();

  @override
  Widget build(BuildContext context) => Container(
    alignment: Alignment.center,
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    color: const Color(0xFFF6E8C9),
    child: const FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Samantha : « Vous avez tenu bon. Votre chemin vous a réunis. »',
            style: TextStyle(
              color: Color(0xFF70451F),
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            'Ngeha : « Je t’ai enfin retrouvée. Je n’abandonnerai plus. »',
            style: TextStyle(
              color: Color(0xFF3B2517),
              fontSize: 11,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            'Âme sœur : « À présent, notre histoire commence ensemble. »',
            style: TextStyle(
              color: Color(0xFF3B2517),
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    ),
  );
}

class _CampaignLoadingScreen extends StatelessWidget {
  const _CampaignLoadingScreen();

  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: Color(0xFF123A31),
    body: Center(
      child: CircularProgressIndicator(color: Color(0xFFFFD35E)),
    ),
  );
}

class _CampaignLoadError extends StatelessWidget {
  const _CampaignLoadError({required this.error, required this.onRetry});

  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF123A31),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(
              Icons.error_outline_rounded,
              color: Color(0xFFFFD35E),
              size: 48,
            ),
            const SizedBox(height: 12),
            const Text(
              'Impossible de charger la progression.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              '$error',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFFFFD9A2)),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Réessayer')),
          ],
        ),
      ),
    ),
  );
}
