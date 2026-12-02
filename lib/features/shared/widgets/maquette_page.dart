import 'package:flutter/material.dart';

class MaquetteHotspot {
  const MaquetteHotspot({
    required this.bounds,
    required this.label,
    required this.onTap,
  });

  final Rect bounds;
  final String label;
  final VoidCallback onTap;
}

class MaquetteOverlay {
  const MaquetteOverlay({required this.bounds, required this.child});

  final Rect bounds;
  final Widget child;
}

class MaquettePage extends StatelessWidget {
  const MaquettePage({
    super.key,
    required this.pageNumber,
    this.hotspots = const <MaquetteHotspot>[],
    this.overlays = const <MaquetteOverlay>[],
  });

  final int pageNumber;
  final List<MaquetteHotspot> hotspots;
  final List<MaquetteOverlay> overlays;

  @override
  Widget build(BuildContext context) {
    final imagePath =
        'assets/images/maquettes/page-${pageNumber.toString().padLeft(2, '0')}.png';
    return Scaffold(
      backgroundColor: const Color(0xFF123A31),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Image.asset(
                imagePath,
                fit: BoxFit.fill,
                semanticLabel: _description,
              ),
              for (final overlay in overlays)
                Positioned(
                  left: overlay.bounds.left * constraints.maxWidth,
                  top: overlay.bounds.top * constraints.maxHeight,
                  width: overlay.bounds.width * constraints.maxWidth,
                  height: overlay.bounds.height * constraints.maxHeight,
                  child: overlay.child,
                ),
              for (final hotspot in hotspots)
                Positioned(
                  left: hotspot.bounds.left * constraints.maxWidth,
                  top: hotspot.bounds.top * constraints.maxHeight,
                  width: hotspot.bounds.width * constraints.maxWidth,
                  height: hotspot.bounds.height * constraints.maxHeight,
                  child: Semantics(
                    label: hotspot.label,
                    button: true,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: hotspot.onTap,
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  String get _description => switch (pageNumber) {
    1 => 'Ngeha, à la recherche de l’âme sœur. Écran d’accueil.',
    2 => 'Choix du mode de jeu : histoire ou classique.',
    3 => 'Prologue : le rêve de Ngeha.',
    4 => 'Carte des niveaux de l’aventure.',
    5 => 'Objectif de la mission sélectionnée.',
    6 => 'Partie Snake du mode histoire.',
    7 => 'Menu pause de la partie.',
    8 => 'Écran de niveau terminé.',
    9 => 'Chapitre final : les jardins du palais.',
    10 => 'Épilogue de l’aventure de Ngeha.',
    _ => 'Écran NGEHA',
  };
}
