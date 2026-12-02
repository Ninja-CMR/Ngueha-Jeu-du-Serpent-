import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../shared/widgets/maquette_page.dart';

class GameModeSelectionPage extends StatelessWidget {
  const GameModeSelectionPage({super.key});

  @override
  Widget build(BuildContext context) => MaquettePage(
    pageNumber: 2,
    hotspots: <MaquetteHotspot>[
      MaquetteHotspot(
        bounds: const Rect.fromLTRB(0.06, 0.05, 0.18, 0.12),
        label: 'Retour à l’accueil',
        onTap: () => context.go('/'),
      ),
      MaquetteHotspot(
        bounds: const Rect.fromLTRB(0.08, 0.46, 0.92, 0.70),
        label: 'Mode histoire',
        onTap: () => context.go('/story'),
      ),
      MaquetteHotspot(
        bounds: const Rect.fromLTRB(0.08, 0.72, 0.92, 0.96),
        label: 'Mode classique',
        onTap: () => context.go('/classic'),
      ),
    ],
  );
}

class StoryProloguePage extends StatelessWidget {
  const StoryProloguePage({super.key});

  @override
  Widget build(BuildContext context) => MaquettePage(
    pageNumber: 3,
    hotspots: <MaquetteHotspot>[
      MaquetteHotspot(
        bounds: const Rect.fromLTRB(0.74, 0.02, 0.96, 0.08),
        label: 'Passer le prologue',
        onTap: () => context.go('/story/map'),
      ),
      MaquetteHotspot(
        bounds: const Rect.fromLTRB(0.10, 0.88, 0.90, 0.98),
        label: 'Partir à l’aventure',
        onTap: () => context.go('/story/map'),
      ),
    ],
  );
}

class StoryFinalChapterPage extends StatelessWidget {
  const StoryFinalChapterPage({super.key});

  @override
  Widget build(BuildContext context) => MaquettePage(
    pageNumber: 9,
    hotspots: <MaquetteHotspot>[
      MaquetteHotspot(
        bounds: const Rect.fromLTRB(0.56, 0.91, 0.93, 0.99),
        label: 'Continuer vers le dialogue final',
        onTap: () => context.go('/story/epilogue'),
      ),
    ],
  );
}
