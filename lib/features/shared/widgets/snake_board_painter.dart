import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../game/game_engine.dart';
import '../../../game/game_level_layout.dart';

class SnakeBoardPainter extends CustomPainter {
  const SnakeBoardPainter({
    required this.columns,
    required this.rows,
    required this.snake,
    required this.food,
    required this.direction,
    this.obstacles = const <GridPoint>{},
    this.bossPosition,
  });

  final int columns;
  final int rows;
  final List<GridPoint> snake;
  final GridPoint? food;
  final Direction direction;
  final Set<GridPoint> obstacles;
  final GridPoint? bossPosition;

  @override
  void paint(Canvas canvas, Size size) {
    final cellWidth = size.width / columns;
    final cellHeight = size.height / rows;
    final cellSize = math.min(cellWidth, cellHeight).toDouble();
    final boardBounds = Offset.zero & size;

    canvas.drawRect(
      boardBounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF82D84D),
            Color(0xFF78CD45),
            Color(0xFF6FC13F),
          ],
        ).createShader(boardBounds),
    );

    final boss = bossPosition;
    final bossCells = boss == null ? const <GridPoint>{} : ngehaBossCellsAt(boss);
    for (final obstacle in obstacles) {
      if (bossCells.contains(obstacle)) continue;
      _paintObstacle(canvas, obstacle, cellWidth, cellHeight, cellSize);
    }
    if (boss != null) {
      _paintBoss(canvas, boss, cellWidth, cellHeight, cellSize);
    }

    final fruit = food;
    if (fruit != null) {
      _paintApple(
        canvas,
        Offset((fruit.x + 0.5) * cellWidth, (fruit.y + 0.5) * cellHeight),
        cellSize,
      );
    }

    void _paintBoss(
      Canvas canvas,
      GridPoint origin,
      double cellWidth,
      double cellHeight,
      double cellSize,
    ) {
      final center = Offset(
        (origin.x + 1.5) * cellWidth,
        (origin.y + 1.5) * cellHeight,
      );
      final radius = cellSize * 1.35;
      canvas.drawCircle(
        center.translate(0, cellSize * 0.16),
        radius,
        Paint()..color = const Color(0x77331B1A),
      );
      canvas.drawCircle(center, radius, Paint()..color = const Color(0xFF552324));
      canvas.drawCircle(
        center.translate(0, -cellSize * 0.05),
        radius * 0.83,
        Paint()..color = const Color(0xFFB63B32),
      );
      for (final side in <double>[-1, 1]) {
        final horn = Path()
          ..moveTo(center.dx + side * cellSize * 0.72, center.dy - cellSize * 0.56)
          ..lineTo(center.dx + side * cellSize * 1.13, center.dy - cellSize * 1.32)
          ..lineTo(center.dx + side * cellSize * 1.2, center.dy - cellSize * 0.39)
          ..close();
        canvas.drawPath(horn, Paint()..color = const Color(0xFFE7B94F));
        canvas.drawOval(
          Rect.fromCenter(
            center: center.translate(side * cellSize * 0.43, -cellSize * 0.12),
            width: cellSize * 0.27,
            height: cellSize * 0.34,
          ),
          Paint()..color = const Color(0xFFFFE6A3),
        );
        canvas.drawCircle(
          center.translate(side * cellSize * 0.47, -cellSize * 0.12),
          cellSize * 0.09,
          Paint()..color = const Color(0xFF271819),
        );
      }
      canvas.drawArc(
        Rect.fromCenter(
          center: center.translate(0, cellSize * 0.43),
          width: cellSize * 0.8,
          height: cellSize * 0.42,
        ),
        0.15,
        math.pi - 0.3,
        false,
        Paint()
          ..color = const Color(0xFF381A1B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = cellSize * 0.12
          ..strokeCap = StrokeCap.round,
      );
    }

    _paintSnake(canvas, cellWidth, cellHeight, cellSize);
  }

  void _paintObstacle(
    Canvas canvas,
    GridPoint point,
    double cellWidth,
    double cellHeight,
    double cellSize,
  ) {
    if (ngehaLogCells.contains(point)) {
      if (point != ngehaLogStart) return;
      final rect = Rect.fromLTWH(
        point.x * cellWidth + cellWidth * 0.04,
        point.y * cellHeight + cellHeight * 0.22,
        cellWidth * 2.92,
        cellHeight * 0.56,
      );
      final log = RRect.fromRectAndRadius(
        rect,
        Radius.circular(cellHeight * 0.27),
      );
      canvas.drawRRect(
        log.shift(Offset(0, cellHeight * 0.08)),
        Paint()..color = const Color(0x55391D0D),
      );
      canvas.drawRRect(
        log,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFF9A5E2E), Color(0xFF643718)],
          ).createShader(rect),
      );
      canvas.drawRRect(
        log,
        Paint()
          ..color = const Color(0xFFD4A05A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = cellSize * 0.07,
      );
      canvas.drawCircle(
        Offset(14.72 * cellWidth, 17.5 * cellHeight),
        cellHeight * 0.23,
        Paint()..color = const Color(0xFFD5AA69),
      );
      canvas.drawCircle(
        Offset(14.72 * cellWidth, 17.5 * cellHeight),
        cellHeight * 0.14,
        Paint()..color = const Color(0xFF9A6335),
      );
      return;
    }

    final center = Offset(
      (point.x + 0.5) * cellWidth,
      (point.y + 0.5) * cellHeight,
    );
    if (ngehaBerryBushes.contains(point)) {
      _paintBerryBush(canvas, center, cellSize);
      return;
    }

    final rect = Rect.fromCenter(
      center: center,
      width: cellWidth * 0.78,
      height: cellHeight * 0.72,
    );
    final rock = RRect.fromRectAndRadius(
      rect,
      Radius.circular(cellSize * 0.23),
    );
    canvas.drawRRect(
      rock.shift(Offset(0, cellSize * 0.1)),
      Paint()..color = const Color(0x55351F16),
    );
    canvas.drawRRect(
      rock,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFC9C6B9), Color(0xFF716E65)],
        ).createShader(rect),
    );
    canvas.drawRRect(
      rock,
      Paint()
        ..color = const Color(0xFF4A4942)
        ..style = PaintingStyle.stroke
        ..strokeWidth = cellSize * 0.08,
    );
  }

  void _paintBerryBush(Canvas canvas, Offset center, double cellSize) {
    canvas.drawCircle(
      center.translate(0, cellSize * 0.08),
      cellSize * 0.39,
      Paint()..color = const Color(0x55301D13),
    );
    canvas.drawCircle(center, cellSize * 0.37, Paint()..color = const Color(0xFF185B35));
    canvas.drawCircle(
      center.translate(-cellSize * 0.08, -cellSize * 0.07),
      cellSize * 0.27,
      Paint()..color = const Color(0xFF2D9147),
    );
    for (final berry in <Offset>[
      Offset(-0.15, 0.06),
      Offset(0.12, -0.02),
      Offset(0.08, 0.18),
    ]) {
      final berryCenter = center.translate(
        berry.dx * cellSize,
        berry.dy * cellSize,
      );
      canvas.drawCircle(
        berryCenter,
        cellSize * 0.075,
        Paint()..color = const Color(0xFF762820),
      );
      canvas.drawCircle(
        berryCenter.translate(-cellSize * 0.015, -cellSize * 0.018),
        cellSize * 0.047,
        Paint()..color = const Color(0xFFE9503B),
      );
    }
  }

  void _paintApple(Canvas canvas, Offset center, double cellSize) {
    final fruit = Path()
      ..moveTo(center.dx, center.dy - cellSize * 0.16)
      ..cubicTo(
        center.dx - cellSize * 0.24,
        center.dy - cellSize * 0.39,
        center.dx - cellSize * 0.53,
        center.dy - cellSize * 0.13,
        center.dx - cellSize * 0.42,
        center.dy + cellSize * 0.2,
      )
      ..quadraticBezierTo(
        center.dx - cellSize * 0.3,
        center.dy + cellSize * 0.51,
        center.dx,
        center.dy + cellSize * 0.42,
      )
      ..quadraticBezierTo(
        center.dx + cellSize * 0.3,
        center.dy + cellSize * 0.51,
        center.dx + cellSize * 0.42,
        center.dy + cellSize * 0.2,
      )
      ..cubicTo(
        center.dx + cellSize * 0.53,
        center.dy - cellSize * 0.13,
        center.dx + cellSize * 0.24,
        center.dy - cellSize * 0.39,
        center.dx,
        center.dy - cellSize * 0.16,
      )
      ..close();
    canvas.drawShadow(fruit, const Color(0x990E451F), cellSize * 0.08, true);
    canvas.drawPath(fruit, Paint()..color = const Color(0xFF9E3024));
    canvas.drawPath(
      fruit,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFFF7250), Color(0xFFE2392E)],
        ).createShader(
          Rect.fromCenter(
            center: center,
            width: cellSize,
            height: cellSize,
          ),
        ),
    );
    canvas.drawLine(
      center.translate(0, -cellSize * 0.25),
      center.translate(cellSize * 0.04, -cellSize * 0.47),
      Paint()
        ..color = const Color(0xFF593519)
        ..strokeWidth = cellSize * 0.07
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: center.translate(cellSize * 0.16, -cellSize * 0.39),
        width: cellSize * 0.22,
        height: cellSize * 0.12,
      ),
      Paint()..color = const Color(0xFF3B9C43),
    );
    canvas.drawCircle(
      center.translate(-cellSize * 0.2, -cellSize * 0.1),
      cellSize * 0.055,
      Paint()..color = const Color(0xFFFFD8A5),
    );
  }

  void _paintSnake(
    Canvas canvas,
    double cellWidth,
    double cellHeight,
    double cellSize,
  ) {
    if (snake.isEmpty) return;

    Offset centerOf(GridPoint point) => Offset(
      (point.x + 0.5) * cellWidth,
      (point.y + 0.5) * cellHeight,
    );

    final bodyPath = Path()..moveTo(centerOf(snake.last).dx, centerOf(snake.last).dy);
    for (var index = snake.length - 2; index >= 0; index--) {
      final center = centerOf(snake[index]);
      bodyPath.lineTo(center.dx, center.dy);
    }

    final outline = Paint()
      ..color = const Color(0xFF07543C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = cellSize * 0.82
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(bodyPath, outline);
    canvas.drawPath(
      bodyPath,
      Paint()
        ..color = const Color(0xFF39BC82)
        ..style = PaintingStyle.stroke
        ..strokeWidth = cellSize * 0.66
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    for (var index = 1; index < snake.length - 1; index++) {
      final previous = snake[index - 1];
      final current = snake[index];
      final next = snake[index + 1];
      final isHorizontal = previous.y == next.y;
      if (!isHorizontal && previous.x != next.x) continue;

      final center = centerOf(current);
      final perpendicular = isHorizontal ? const Offset(0, 1) : const Offset(1, 0);
      final grooveStart = center - perpendicular * cellSize * 0.24;
      final grooveEnd = center + perpendicular * cellSize * 0.24;
      canvas.drawLine(
        grooveStart,
        grooveEnd,
        Paint()
          ..color = const Color(0xBB075E49)
          ..strokeWidth = cellSize * 0.055,
      );
      canvas.drawLine(
        grooveStart.translate(-cellSize * 0.035, -cellSize * 0.035),
        grooveEnd.translate(-cellSize * 0.035, -cellSize * 0.035),
        Paint()
          ..color = const Color(0x8878E1B0)
          ..strokeWidth = cellSize * 0.025,
      );
    }

    _paintHead(canvas, centerOf(snake.first), cellSize);
  }

  void _paintHead(Canvas canvas, Offset center, double cellSize) {
    final angle = switch (direction) {
      Direction.right => 0.0,
      Direction.down => math.pi / 2,
      Direction.left => math.pi,
      Direction.up => -math.pi / 2,
    };
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    final head = Path()
      ..moveTo(-cellSize * 0.52, -cellSize * 0.22)
      ..cubicTo(
        -cellSize * 0.5,
        -cellSize * 0.54,
        -cellSize * 0.1,
        -cellSize * 0.56,
        cellSize * 0.15,
        -cellSize * 0.42,
      )
      ..cubicTo(
        cellSize * 0.39,
        -cellSize * 0.4,
        cellSize * 0.52,
        -cellSize * 0.2,
        cellSize * 0.65,
        -cellSize * 0.12,
      )
      ..quadraticBezierTo(
        cellSize * 0.9,
        -cellSize * 0.02,
        cellSize * 0.8,
        cellSize * 0.13,
      )
      ..lineTo(cellSize * 0.48, cellSize * 0.24)
      ..quadraticBezierTo(
        cellSize * 0.25,
        cellSize * 0.52,
        -cellSize * 0.18,
        cellSize * 0.4,
      )
      ..quadraticBezierTo(
        -cellSize * 0.58,
        cellSize * 0.29,
        -cellSize * 0.52,
        -cellSize * 0.22,
      )
      ..close();
    canvas.drawShadow(head, const Color(0xAA073C2D), cellSize * 0.14, true);
    canvas.drawPath(
      head,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF89C84A), Color(0xFF28864C)],
        ).createShader(
          Rect.fromCenter(
            center: Offset.zero,
            width: cellSize * 1.6,
            height: cellSize * 1.2,
          ),
        ),
    );
    canvas.drawPath(
      head,
      Paint()
        ..color = const Color(0xFF124D32)
        ..style = PaintingStyle.stroke
        ..strokeWidth = cellSize * 0.075,
    );

    for (final x in <double>[-0.3, -0.08, 0.13]) {
      final crest = Path()
        ..moveTo(cellSize * (x - 0.1), -cellSize * 0.34)
        ..lineTo(cellSize * (x - 0.04), -cellSize * 0.63)
        ..lineTo(cellSize * (x + 0.08), -cellSize * 0.38)
        ..close();
      canvas.drawPath(crest, Paint()..color = const Color(0xFFD6A83F));
      canvas.drawPath(
        crest,
        Paint()
          ..color = const Color(0xFF68451D)
          ..style = PaintingStyle.stroke
          ..strokeWidth = cellSize * 0.035,
      );
    }

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cellSize * 0.34, -cellSize * 0.2),
        width: cellSize * 0.23,
        height: cellSize * 0.18,
      ),
      Paint()..color = const Color(0xFFFFD76B),
    );
    canvas.drawCircle(
      Offset(cellSize * 0.39, -cellSize * 0.2),
      cellSize * 0.055,
      Paint()..color = const Color(0xFF211A10),
    );
    canvas.drawCircle(
      Offset(cellSize * 0.39, -cellSize * 0.22),
      cellSize * 0.018,
      Paint()..color = Colors.white,
    );
    canvas.drawLine(
      Offset(cellSize * 0.56, -cellSize * 0.015),
      Offset(cellSize * 0.7, -cellSize * 0.005),
      Paint()
        ..color = const Color(0xFF164A30)
        ..strokeWidth = cellSize * 0.055
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cellSize * 0.42, cellSize * 0.16),
        width: cellSize * 0.55,
        height: cellSize * 0.28,
      ),
      0.1,
      2.4,
      false,
      Paint()
        ..color = const Color(0xFFE4C76A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = cellSize * 0.065,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant SnakeBoardPainter oldDelegate) =>
      oldDelegate.columns != columns ||
      oldDelegate.rows != rows ||
      oldDelegate.snake != snake ||
      oldDelegate.food != food ||
      oldDelegate.direction != direction ||
      oldDelegate.obstacles != obstacles ||
      oldDelegate.bossPosition != bossPosition;
}
