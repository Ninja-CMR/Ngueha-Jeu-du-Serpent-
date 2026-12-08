
import 'dart:math' as math;

import 'package:flutter/material.dart';

// ======================================================
// CONFIGURATION
// ======================================================

class SnakePreviewConfig {
  const SnakePreviewConfig({
    this.columns = 16,
    this.rows = 26,
  });

  final int columns;
  final int rows;
}

// ======================================================
// PAGE DE PRÉVISUALISATION
// ======================================================

class SnakePreviewPage extends StatefulWidget {
  const SnakePreviewPage({
    super.key,
    this.config = const SnakePreviewConfig(),
  });

  final SnakePreviewConfig config;

  @override
  State<SnakePreviewPage> createState() => _SnakePreviewPageState();
}

class _SnakePreviewPageState extends State<SnakePreviewPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion;

  @override
  void initState() {
    super.initState();

    _motion = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF4E7618),
      body: SafeArea(
        bottom: false,
        child: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/ground.png'),
              fit: BoxFit.cover,
            ),
          ),
          child: Column(
            children: [
              const _GameHud(),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final availableWidth = constraints.maxWidth;
                    final availableHeight = constraints.maxHeight;

                    final boardWidth = math.min(
                      availableWidth * 0.70,
                      720.0,
                    );

                    final boardHeight = math.min(
                      availableHeight * 0.94,
                      boardWidth * 1.55,
                    );

                    final sideSpace =
                        (availableWidth - boardWidth) / 2;

                    final decorationSize = math.min(
                      sideSpace * 1.75,
                      112.0,
                    );

                    final smallDecoration =
                        decorationSize * 0.68;

                    return Stack(
                      clipBehavior: Clip.hardEdge,
                      children: [
                        // ==================================
                        // CÔTÉ GAUCHE
                        // ==================================

                        Positioned(
                          left: 2,
                          top: availableHeight * 0.025,
                          width: decorationSize,
                          height: decorationSize,
                          child: const _LandscapeDecoration(
                            imagePath: 'assets/images/hut.jpeg',
                            angle: -0.04,
                          ),
                        ),

                        Positioned(
                          left: 4,
                          top: availableHeight * 0.19,
                          width: smallDecoration,
                          height: smallDecoration,
                          child: const _LandscapeDecoration(
                            imagePath: 'assets/images/rock.png',
                            angle: 0.12,
                          ),
                        ),

                        Positioned(
                          left: 2,
                          top: availableHeight * 0.35,
                          width: decorationSize * 1.05,
                          height: decorationSize * 1.05,
                          child: const _LandscapeDecoration(
                            imagePath: 'assets/images/hut.jpeg',
                            angle: 0.06,
                          ),
                        ),

                        Positioned(
                          left: 4,
                          top: availableHeight * 0.56,
                          width: decorationSize * 0.85,
                          height: decorationSize * 0.85,
                          child: const _LandscapeDecoration(
                            imagePath: 'assets/images/rock.png',
                            angle: -0.10,
                          ),
                        ),

                        Positioned(
                          left: 2,
                          top: availableHeight * 0.75,
                          width: decorationSize,
                          height: decorationSize,
                          child: const _LandscapeDecoration(
                            imagePath: 'assets/images/tree.png',
                          ),
                        ),

                        Positioned(
                          left: sideSpace * 0.12,
                          top: availableHeight * 0.91,
                          width: smallDecoration,
                          height: smallDecoration,
                          child: const _LandscapeDecoration(
                            imagePath: 'assets/images/rock.png',
                          ),
                        ),

                        // ==================================
                        // CÔTÉ DROIT
                        // ==================================

                        Positioned(
                          right: 2,
                          top: availableHeight * 0.025,
                          width: decorationSize,
                          height: decorationSize,
                          child: const _LandscapeDecoration(
                            imagePath: 'assets/images/tree.png',
                          ),
                        ),

                        Positioned(
                          right: 3,
                          top: availableHeight * 0.19,
                          width: smallDecoration,
                          height: smallDecoration,
                          child: const _LandscapeDecoration(
                            imagePath: 'assets/images/rock.png',
                            angle: -0.15,
                          ),
                        ),

                        Positioned(
                          right: 2,
                          top: availableHeight * 0.36,
                          width: decorationSize * 1.05,
                          height: decorationSize * 1.05,
                          child: const _LandscapeDecoration(
                            imagePath: 'assets/images/hut.jpeg',
                            angle: 0.05,
                          ),
                        ),

                        Positioned(
                          right: 3,
                          top: availableHeight * 0.56,
                          width: decorationSize * 0.85,
                          height: decorationSize * 0.85,
                          child: const _LandscapeDecoration(
                            imagePath: 'assets/images/rock.png',
                            angle: 0.08,
                          ),
                        ),

                        Positioned(
                          right: 2,
                          top: availableHeight * 0.75,
                          width: decorationSize,
                          height: decorationSize,
                          child: const _LandscapeDecoration(
                            imagePath: 'assets/images/hut.jpeg',
                            angle: -0.05,
                          ),
                        ),

                        Positioned(
                          right: sideSpace * 0.12,
                          top: availableHeight * 0.91,
                          width: smallDecoration,
                          height: smallDecoration,
                          child: const _LandscapeDecoration(
                            imagePath: 'assets/images/rock.png',
                            angle: 0.10,
                          ),
                        ),

                        // ==================================
                        // BUISSONS
                        // ==================================

                        Positioned(
                          left: sideSpace * 0.30,
                          top: availableHeight * 0.28,
                          width: smallDecoration,
                          height: smallDecoration,
                          child: const _LandscapeDecoration(
                            imagePath: 'assets/images/buisson.png',
                          ),
                        ),

                        Positioned(
                          left: sideSpace * 0.30,
                          top: availableHeight * 0.67,
                          width: smallDecoration,
                          height: smallDecoration,
                          child: const _LandscapeDecoration(
                            imagePath: 'assets/images/buisson.png',
                          ),
                        ),

                        Positioned(
                          right: sideSpace * 0.30,
                          top: availableHeight * 0.27,
                          width: smallDecoration,
                          height: smallDecoration,
                          child: const _LandscapeDecoration(
                            imagePath: 'assets/images/buisson.png',
                          ),
                        ),

                        Positioned(
                          right: sideSpace * 0.30,
                          top: availableHeight * 0.68,
                          width: smallDecoration,
                          height: smallDecoration,
                          child: const _LandscapeDecoration(
                            imagePath: 'assets/images/buisson.png',
                          ),
                        ),

                        // ==================================
                        // PLATEAU CENTRAL
                        // ==================================

                        Center(
                          child: AfricanGameFrame(
                            width: boardWidth,
                            height: boardHeight,
                            child: AnimatedBuilder(
                              animation: _motion,
                              builder: (context, _) {
                                return CustomPaint(
                                  painter: _ClassicBoardPainter(
                                    config: widget.config,
                                    motion: _motion.value,
                                  ),
                                  child: const SizedBox.expand(),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ======================================================
// DÉCORATIONS DU PAYSAGE
// ======================================================

class _LandscapeDecoration extends StatelessWidget {
  const _LandscapeDecoration({
    required this.imagePath,
    this.angle = 0,
  });

  final String imagePath;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 0.98,
      child: Transform.rotate(
        angle: angle,
        child: Image.asset(
          imagePath,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

// ======================================================
// CADRE AFRICAIN
// ======================================================

class AfricanGameFrame extends StatelessWidget {
  const AfricanGameFrame({
    super.key,
    required this.width,
    required this.height,
    required this.child,
  });

  final double width;
  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: const Color(0xFF5B2F1D),
        border: Border.all(
          color: const Color(0xFFD9A441),
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.38),
            blurRadius: 16,
            spreadRadius: 2,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: CustomPaint(
        foregroundPainter: _AfricanPatternPainter(),
        child: Padding(
          padding: const EdgeInsets.all(9),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: const Color(0xFFE5C78C),
                width: 2,
              ),
            ),
            child: ClipRect(child: child),
          ),
        ),
      ),
    );
  }
}

// ======================================================
// MOTIFS GÉOMÉTRIQUES AFRICAINS
// ======================================================

class _AfricanPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const spacing = 18.0;
    const motifSize = 6.0;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    const colors = [
      Color(0xFFE5B75B),
      Color(0xFFF1D9A6),
      Color(0xFFB86B37),
    ];

    for (double x = 8; x < size.width - 8; x += spacing) {
      paint.color =
          colors[(x / spacing).floor() % colors.length];

      final topPath = Path()
        ..moveTo(x, 2)
        ..lineTo(x + motifSize, 8)
        ..lineTo(x + spacing / 2, 2)
        ..lineTo(x + spacing - motifSize, 8);

      canvas.drawPath(topPath, paint);

      final bottomPath = Path()
        ..moveTo(x, size.height - 2)
        ..lineTo(x + motifSize, size.height - 8)
        ..lineTo(x + spacing / 2, size.height - 2)
        ..lineTo(x + spacing - motifSize, size.height - 8);

      canvas.drawPath(bottomPath, paint);
    }

    for (double y = 8; y < size.height - 8; y += spacing) {
      paint.color = const Color(0xFFE5B75B);

      final leftPath = Path()
        ..moveTo(2, y)
        ..lineTo(8, y + 6)
        ..lineTo(2, y + 12);

      final rightPath = Path()
        ..moveTo(size.width - 2, y)
        ..lineTo(size.width - 8, y + 6)
        ..lineTo(size.width - 2, y + 12);

      canvas.drawPath(leftPath, paint);
      canvas.drawPath(rightPath, paint);
    }

    final diamondPaint = Paint()
      ..color = const Color(0xFFFFD77D)
      ..style = PaintingStyle.fill;

    final corners = [
      const Offset(9, 9),
      Offset(size.width - 9, 9),
      Offset(9, size.height - 9),
      Offset(size.width - 9, size.height - 9),
    ];

    for (final point in corners) {
      final diamond = Path()
        ..moveTo(point.dx, point.dy - 4)
        ..lineTo(point.dx + 4, point.dy)
        ..lineTo(point.dx, point.dy + 4)
        ..lineTo(point.dx - 4, point.dy)
        ..close();

      canvas.drawPath(diamond, diamondPaint);
    }
  }

  @override
  bool shouldRepaint(
    covariant _AfricanPatternPainter oldDelegate,
  ) {
    return false;
  }
}

// ======================================================
// HUD
// ======================================================

class _GameHud extends StatelessWidget {
  const _GameHud();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 104,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF243F20).withValues(alpha: 0.78),
        border: Border(
          bottom: BorderSide(
            color: const Color(0xFFD6C58B).withValues(alpha: 0.65),
            width: 1,
          ),
        ),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _HudItem(icon: '🍎', value: '28'),
          _HudItem(icon: '🏆', value: '28'),
          Icon(
            Icons.volume_off,
            color: Colors.white,
            size: 28,
          ),
        ],
      ),
    );
  }
}

class _HudItem extends StatelessWidget {
  const _HudItem({
    required this.icon,
    required this.value,
  });

  final String icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.20),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        children: [
          Text(
            icon,
            style: const TextStyle(fontSize: 25),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// PEINTURE DU PLATEAU ET DU SERPENT TEXTURÉ
// ======================================================

class _ClassicBoardPainter extends CustomPainter {
  const _ClassicBoardPainter({
    required this.config,
    required this.motion,
  });

  final SnakePreviewConfig config;
  final double motion;

  static const Color snakeBase = Color(0xFF126D68);
  static const Color snakeMain = Color(0xFF208F7D);
  static const Color snakeLight = Color(0xFF55C5A0);
  static const Color snakeDark = Color(0xFF0A4949);
  static const Color snakeGold = Color(0xFFE0B84B);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF73A54A),
    );

    final cw = size.width / config.columns;
    final ch = size.height / config.rows;

    _drawGrid(canvas, size, cw, ch);

    _drawApple(
      canvas,
      Offset(cw * 2.2, ch * 14.2),
      cw * 0.52,
    );

    // TRAJECTOIRE DU SERPENT

    final points = <Offset>[
      const Offset(3.5, 16.5),
      const Offset(3.5, 14.5),
      const Offset(3.5, 13.0),
      const Offset(4.5, 13.0),
      const Offset(6.5, 13.0),
      const Offset(8.0, 13.0),
      const Offset(8.0, 11.5),
      const Offset(8.0, 10.0),
      const Offset(9.0, 10.0),
      const Offset(11.0, 10.0),
      const Offset(12.5, 10.0),
      const Offset(13.5, 10.0),
    ].map((point) {
      return Offset(
        (point.dx + 0.5) * cw,
        (point.dy + 0.5) * ch,
      );
    }).toList();

    final bodyWidth = math.min(cw, ch) * 0.74;
    final snakePath = _createSnakePath(points);

    // OMBRE PORTÉE

    canvas.drawPath(
      snakePath.shift(const Offset(1.5, 2.5)),
      Paint()
        ..color = const Color(0xFF173B28).withValues(alpha: 0.38)
        ..style = PaintingStyle.stroke
        ..strokeWidth = bodyWidth * 1.12
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // CONTOUR SOMBRE

    canvas.drawPath(
      snakePath,
      Paint()
        ..color = snakeDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = bodyWidth * 1.12
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // CORPS PRINCIPAL

    canvas.drawPath(
      snakePath,
      Paint()
        ..color = snakeBase
        ..style = PaintingStyle.stroke
        ..strokeWidth = bodyWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // SURFACE LUMINEUSE

    canvas.drawPath(
      snakePath.shift(Offset(0, -bodyWidth * 0.12)),
      Paint()
        ..color = snakeMain
        ..style = PaintingStyle.stroke
        ..strokeWidth = bodyWidth * 0.65
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // REFLET DU DOS

    canvas.drawPath(
      snakePath.shift(Offset(0, -bodyWidth * 0.29)),
      Paint()
        ..color = snakeLight.withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = bodyWidth * 0.13
        ..strokeCap = StrokeCap.round,
    );

    // ÉCAILLES

    _drawSnakeScales(
      canvas,
      snakePath,
      bodyWidth,
    );

    // VENTRE DORÉ

    _drawSnakeBelly(
      canvas,
      snakePath,
      bodyWidth,
    );

    // QUEUE

    _drawTail(
      canvas,
      points.first,
      points[1],
      bodyWidth,
    );

    // TÊTE

    _drawSnakeHead(
      canvas,
      points.last,
      points[points.length - 2],
      bodyWidth,
    );
  }

  // ====================================================
  // GRILLE
  // ====================================================

  void _drawGrid(
    Canvas canvas,
    Size size,
    double cw,
    double ch,
  ) {
    final grid = Paint()
      ..color = const Color(0xFF91BC62).withValues(alpha: 0.48)
      ..strokeWidth = 1;

    for (var c = 0; c <= config.columns; c++) {
      final x = c * cw;

      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        grid,
      );
    }

    for (var r = 0; r <= config.rows; r++) {
      final y = r * ch;

      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        grid,
      );
    }
  }

  // ====================================================
  // CONSTRUCTION DU CORPS
  // ====================================================

  Path _createSnakePath(List<Offset> points) {
    final path = Path()
      ..moveTo(points.first.dx, points.first.dy);

    for (var i = 1; i < points.length; i++) {
      final from = points[i - 1];
      final to = points[i];

      final middle = Offset(
        (from.dx + to.dx) / 2,
        (from.dy + to.dy) / 2,
      );

      path.quadraticBezierTo(
        from.dx,
        from.dy,
        middle.dx,
        middle.dy,
      );
    }

    path.lineTo(
      points.last.dx,
      points.last.dy,
    );

    return path;
  }

  // ====================================================
  // TEXTURE D'ÉCAILLES
  // ====================================================

  void _drawSnakeScales(
    Canvas canvas,
    Path path,
    double bodyWidth,
  ) {
    final metrics = path.computeMetrics();

    for (final metric in metrics) {
      final spacing = bodyWidth * 0.34;

      for (double distance = bodyWidth * 0.35;
          distance < metric.length - bodyWidth * 0.45;
          distance += spacing) {
        final tangent = metric.getTangentForOffset(distance);

        if (tangent == null) continue;

        canvas.save();

        canvas.translate(
          tangent.position.dx,
          tangent.position.dy,
        );

        canvas.rotate(tangent.angle);

        for (var row = -1; row <= 1; row++) {
          final y = row * bodyWidth * 0.22;

          final scalePath = Path()
            ..moveTo(
              -bodyWidth * 0.11,
              y - bodyWidth * 0.075,
            )
            ..quadraticBezierTo(
              bodyWidth * 0.02,
              y - bodyWidth * 0.015,
              bodyWidth * 0.12,
              y + bodyWidth * 0.065,
            )
            ..quadraticBezierTo(
              bodyWidth * 0.02,
              y + bodyWidth * 0.10,
              -bodyWidth * 0.11,
              y - bodyWidth * 0.075,
            );

          canvas.drawPath(
            scalePath,
            Paint()
              ..color = row == 0
                  ? snakeLight.withValues(alpha: 0.78)
                  : snakeGold.withValues(alpha: 0.65)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.15
              ..strokeCap = StrokeCap.round,
          );
        }

        canvas.restore();
      }
    }
  }

  // ====================================================
  // VENTRE DORÉ
  // ====================================================

  void _drawSnakeBelly(
    Canvas canvas,
    Path path,
    double bodyWidth,
  ) {
    final metrics = path.computeMetrics();

    for (final metric in metrics) {
      for (double distance = bodyWidth;
          distance < metric.length - bodyWidth * 0.6;
          distance += bodyWidth * 0.95) {
        final tangent = metric.getTangentForOffset(distance);

        if (tangent == null) continue;

        final normal = Offset(
          -math.sin(tangent.angle),
          math.cos(tangent.angle),
        );

        final bellyPosition =
            tangent.position + normal * bodyWidth * 0.28;

        canvas.drawCircle(
          bellyPosition,
          bodyWidth * 0.065,
          Paint()
            ..color = snakeGold.withValues(alpha: 0.82),
        );
      }
    }
  }

  // ====================================================
  // QUEUE EFFILÉE
  // ====================================================

  void _drawTail(
    Canvas canvas,
    Offset tail,
    Offset next,
    double bodyWidth,
  ) {
    final angle = math.atan2(
      next.dy - tail.dy,
      next.dx - tail.dx,
    );

    canvas.save();
    canvas.translate(tail.dx, tail.dy);
    canvas.rotate(angle);

    final tailPath = Path()
      ..moveTo(-bodyWidth * 0.48, 0)
      ..quadraticBezierTo(
        -bodyWidth * 0.18,
        -bodyWidth * 0.34,
        bodyWidth * 0.42,
        0,
      )
      ..quadraticBezierTo(
        -bodyWidth * 0.18,
        bodyWidth * 0.34,
        -bodyWidth * 0.48,
        0,
      )
      ..close();

    canvas.drawPath(
      tailPath,
      Paint()..color = snakeBase,
    );

    canvas.restore();
  }

  // ====================================================
  // TÊTE TEXTURÉE
  // ====================================================

  void _drawSnakeHead(
    Canvas canvas,
    Offset head,
    Offset previous,
    double bodyWidth,
  ) {
    final angle = math.atan2(
      head.dy - previous.dy,
      head.dx - previous.dx,
    );

    canvas.save();
    canvas.translate(head.dx, head.dy);
    canvas.rotate(angle);

    final headSize = bodyWidth * 1.75;

    // OMBRE

    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(1.5, 2),
        width: headSize * 1.10,
        height: headSize * 0.92,
      ),
      Paint()..color = snakeDark,
    );

    // CONTOUR

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: headSize * 1.12,
        height: headSize * 0.92,
      ),
      Paint()..color = snakeDark,
    );

    // SURFACE

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: headSize * 1.02,
        height: headSize * 0.82,
      ),
      Paint()..color = const Color(0xFF2DA58F),
    );

    // REFLET

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-headSize * 0.04, -headSize * 0.19),
        width: headSize * 0.48,
        height: headSize * 0.12,
      ),
      Paint()..color = snakeLight,
    );

    // ÉCAILLES DE LA TÊTE

    final scalePaint = Paint()
      ..color = snakeGold.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    for (var i = -1; i <= 1; i++) {
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(
            -headSize * 0.17,
            i * headSize * 0.13,
          ),
          width: headSize * 0.22,
          height: headSize * 0.13,
        ),
        math.pi * 0.1,
        math.pi * 0.8,
        false,
        scalePaint,
      );
    }

    // YEUX

    for (final eyeY in <double>[
      -headSize * 0.23,
      headSize * 0.23,
    ]) {
      canvas.drawCircle(
        Offset(headSize * 0.18, eyeY),
        headSize * 0.105,
        Paint()..color = Colors.white,
      );

      canvas.drawCircle(
        Offset(headSize * 0.22, eyeY),
        headSize * 0.055,
        Paint()..color = const Color(0xFF163F55),
      );

      canvas.drawCircle(
        Offset(
          headSize * 0.235,
          eyeY - headSize * 0.018,
        ),
        headSize * 0.018,
        Paint()..color = Colors.white,
      );
    }

    // NARINES

    final nostrilPaint = Paint()..color = snakeDark;

    canvas.drawCircle(
      Offset(headSize * 0.42, -headSize * 0.10),
      headSize * 0.025,
      nostrilPaint,
    );

    canvas.drawCircle(
      Offset(headSize * 0.42, headSize * 0.10),
      headSize * 0.025,
      nostrilPaint,
    );

    canvas.restore();
  }

  // ====================================================
  // POMME
  // ====================================================

  void _drawApple(
    Canvas canvas,
    Offset center,
    double radius,
  ) {
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = const Color(0xFF9F2727),
    );

    canvas.drawCircle(
      center,
      radius * 0.88,
      Paint()..color = const Color(0xFFE84C43),
    );

    canvas.drawCircle(
      center - Offset(radius * 0.30, radius * 0.28),
      radius * 0.18,
      Paint()..color = const Color(0xFFFFA18A),
    );

    canvas.drawRect(
      Rect.fromCenter(
        center: center - Offset(0, radius * 1.05),
        width: radius * 0.12,
        height: radius * 0.38,
      ),
      Paint()..color = const Color(0xFF4F7F35),
    );
  }

  @override
  bool shouldRepaint(
    covariant _ClassicBoardPainter oldDelegate,
  ) {
    return oldDelegate.motion != motion ||
        oldDelegate.config.columns != config.columns ||
        oldDelegate.config.rows != config.rows;
  }
}
