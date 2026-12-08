import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.playerId,
    required this.pseudo,
  });

  final int playerId;
  final String pseudo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF173323),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: SizedBox(
                  width: double.infinity,
                  height: constraints.maxHeight,
                  child: ClipRect(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // ARRIÈRE-PLAN PERSONNALISÉ
                        Image.asset(
                          'assets/fonts/fontback.jpg',
                          fit: BoxFit.cover,
                          alignment: Alignment.center,
                        ),

                        // VOILE DE LISIBILITÉ
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.08),
                                Colors.transparent,
                                const Color(0xFF102719)
                                    .withValues(alpha: 0.48),
                              ],
                            ),
                          ),
                        ),

                        // CADRE AFRICAIN
                        const Positioned.fill(
                          child: IgnorePointer(
                            child: CustomPaint(
                              painter: AfricanBorderPainter(),
                            ),
                          ),
                        ),

                        // TITRE
                        Positioned(
                          top: 22,
                          left: 25,
                          right: 25,
                          child: Column(
                            children: [
                              const Text(
                                'NGUEHA',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color(0xFFFFD477),
                                  fontSize: 34,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 5,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black87,
                                      blurRadius: 5,
                                      offset: Offset(3, 4),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 5),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF472719)
                                      .withValues(alpha: 0.88),
                                  border: Border.all(
                                    color: const Color(0xFFD8A64E),
                                    width: 1.5,
                                  ),
                                ),
                                child: const Text(
                                  'À LA RECHERCHE DE L’ÂME SŒUR',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Color(0xFFFFE6B3),
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // ORNEMENT AFRICAIN
                        const Positioned(
                          top: 112,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: _AfricanOrnament(),
                          ),
                        ),

                        // SERPENT NGUEHA
                        // SERPENT NGUEHA
                        Positioned(
                          left: 0,
                          right: 0,
                          top: constraints.maxHeight * 0.19,
                          bottom: constraints.maxHeight * 0.20,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15,
                            ),
                            child: Image.asset(
                              'assets/images/Ngueha.png',
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) {
                                return const Center(
                                  child: Icon(
                                    Icons.image_not_supported,
                                    color: Colors.white,
                                    size: 45,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),

                        // BULLE DE DIALOGUE
                        Positioned(
                          left: 22,
                          right: 22,
                          bottom: constraints.maxHeight * 0.19,
                          child: const _DialogueBubble(),
                        ),

                        // BOUTON JOUER
                        Positioned(
                          left: 42,
                          right: 42,
                          bottom: 24,
                          child: _PlayButton(
                            onPressed: () => context.go('/modes'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ============================================================
// BULLE DE DIALOGUE
// ============================================================

class _DialogueBubble extends StatelessWidget {
  const _DialogueBubble();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 14,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFFFE8B9),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFF9C5427),
              width: 3,
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.black54,
                blurRadius: 8,
                offset: Offset(2, 4),
              ),
            ],
          ),
          child: const Text(
            'Allons-y, ne me perds pas le temps hein !',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF4A2918),
              fontSize: 15,
              fontWeight: FontWeight.w900,
              height: 1.3,
            ),
          ),
        ),
        CustomPaint(
          size: const Size(30, 15),
          painter: _BubbleTailPainter(),
        ),
      ],
    );
  }
}

class _BubbleTailPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();

    canvas.drawPath(
      path,
      Paint()..color = const Color(0xFFFFE8B9),
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF9C5427)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ============================================================
// BOUTON JOUER
// ============================================================

class _PlayButton extends StatelessWidget {
  const _PlayButton({
    required this.onPressed,
  });

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 62,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFDC83),
              Color(0xFFD99A36),
              Color(0xFF9C5725),
            ],
          ),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: const Color(0xFFFFE7A5),
            width: 3,
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black87,
              blurRadius: 9,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Positioned.fill(
              child: CustomPaint(
                painter: AfricanButtonPatternPainter(),
              ),
            ),
            const Text(
              'JOUER',
              style: TextStyle(
                color: Color(0xFF492513),
                fontSize: 23,
                fontWeight: FontWeight.w900,
                letterSpacing: 4,
                shadows: [
                  Shadow(
                    color: Colors.white54,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// CADRE AFRICAIN
// ============================================================

class AfricanBorderPainter extends CustomPainter {
  const AfricanBorderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final gold = Paint()
      ..color = const Color(0xFFE7B85D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final terracotta = Paint()
      ..color = const Color(0xFF8B472A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawRect(
      Rect.fromLTWH(
        9,
        9,
        size.width - 18,
        size.height - 18,
      ),
      gold,
    );

    canvas.drawRect(
      Rect.fromLTWH(
        15,
        15,
        size.width - 30,
        size.height - 30,
      ),
      terracotta,
    );

    // Motifs géométriques aux quatre coins
    for (final x in [23.0, size.width - 23]) {
      for (final y in [23.0, size.height - 23]) {
        final path = Path()
          ..moveTo(x, y - 9)
          ..lineTo(x + 9, y)
          ..lineTo(x, y + 9)
          ..lineTo(x - 9, y)
          ..close();

        canvas.drawPath(path, gold);
      }
    }

    // Motifs répétitifs sur les côtés
    for (double y = 48; y < size.height - 45; y += 35) {
      _drawDiamond(canvas, Offset(11, y), gold);
      _drawDiamond(canvas, Offset(size.width - 11, y), gold);
    }
  }

  void _drawDiamond(Canvas canvas, Offset center, Paint paint) {
    final path = Path()
      ..moveTo(center.dx, center.dy - 5)
      ..lineTo(center.dx + 5, center.dy)
      ..lineTo(center.dx, center.dy + 5)
      ..lineTo(center.dx - 5, center.dy)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ============================================================
// ORNEMENT AFRICAIN
// ============================================================

class _AfricanOrnament extends StatelessWidget {
  const _AfricanOrnament();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(90, 25),
      painter: _OrnamentPainter(),
    );
  }
}

class _OrnamentPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFD477)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(0, 12)
      ..lineTo(30, 12)
      ..lineTo(45, 0)
      ..lineTo(60, 12)
      ..lineTo(90, 12);

    canvas.drawPath(path, paint);

    canvas.drawCircle(
      Offset(size.width / 2, 12),
      5,
      Paint()..color = const Color(0xFFB65C32),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ============================================================
// MOTIF DU BOUTON
// ============================================================

class AfricanButtonPatternPainter extends CustomPainter {
  const AfricanButtonPatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF8B4A24).withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (double x = 8; x < size.width; x += 22) {
      final path = Path()
        ..moveTo(x, 0)
        ..lineTo(x + 9, size.height / 2)
        ..lineTo(x, size.height)
        ..moveTo(x + 9, size.height / 2)
        ..lineTo(x + 18, 0)
        ..moveTo(x + 9, size.height / 2)
        ..lineTo(x + 18, size.height);

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
