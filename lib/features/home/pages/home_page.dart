import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../shared/widgets/maquette_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.playerId, required this.pseudo});

  final int playerId;
  final String pseudo;

  @override
  Widget build(BuildContext context) => MaquettePage(
    pageNumber: 1,
    hotspots: <MaquetteHotspot>[
      MaquetteHotspot(
        bounds: const Rect.fromLTRB(0.18, 0.88, 0.82, 0.98),
        label: 'Jouer',
        onTap: () => context.go('/modes'),
      ),
      MaquetteHotspot(
        bounds: const Rect.fromLTRB(0.85, 0.02, 0.98, 0.09),
        label: 'Réglages',
        onTap: () => context.go('/settings'),
      ),
    ],
  );
}
