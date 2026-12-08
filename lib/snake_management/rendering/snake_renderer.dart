import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../game_world/camera/world_camera.dart';
import '../models/snake_types.dart';
import 'snake_geometry.dart';

class SnakeRenderer extends StatelessWidget {
  const SnakeRenderer({
    super.key,
    required this.geometry,
    required this.camera,
    required this.cameraCenter,
  });

  final SnakeGeometryResult geometry;
  final WorldCamera camera;
  final SnakePosition cameraCenter;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: SnakeContinuousPainter(
        geometry: geometry,
        camera: camera,
        cameraCenter: cameraCenter,
      ),
    );
  }
}

class SnakeContinuousPainter extends CustomPainter {
  const SnakeContinuousPainter({
    required this.geometry,
    required this.camera,
    required this.cameraCenter,
  });

  final SnakeGeometryResult geometry;
  final WorldCamera camera;
  final SnakePosition cameraCenter;

  @override
  void paint(Canvas canvas, Size size) {
    if (geometry.isEmpty) return;

    final points = geometry.centerline
        .map((point) => Offset(
              camera
                  .worldToScreen(
                    point.position.x,
                    point.position.y,
                    cameraCenter.x,
                    cameraCenter.y,
                  )
                  .x,
              camera
                  .worldToScreen(
                    point.position.x,
                    point.position.y,
                    cameraCenter.x,
                    cameraCenter.y,
                  )
                  .y,
            ))
        .toList(growable: false);

    if (points.length == 1) {
      final point = points.first;
      final width = geometry.centerline.first.width * camera.scale;
      canvas.drawCircle(point, width / 2,
          Paint()..color = const Color(0xFF1A7F78));
      return;
    }

    final left = geometry.leftContour
        .map((point) => _toScreen(point))
        .toList(growable: false);
    final right = geometry.rightContour
        .map((point) => _toScreen(point))
        .toList(growable: false);

    final bodyPath = Path()..moveTo(left.first.dx, left.first.dy);
    _drawSmoothSegment(bodyPath, left);

    for (var index = right.length - 1; index >= 0; index--) {
      if (index == right.length - 1) {
        bodyPath.lineTo(right[index].dx, right[index].dy);
      } else {
        bodyPath.lineTo(right[index].dx, right[index].dy);
      }
    }
    bodyPath.close();

    canvas.drawPath(
      bodyPath,
      Paint()
        ..color = const Color(0xFF126D68)
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );

    _drawOuterScales(canvas, points);
    _drawGoldenBelly(canvas);
  }

  Offset _toScreen(SnakePosition point) {
    final result = camera.worldToScreen(
      point.x,
      point.y,
      cameraCenter.x,
      cameraCenter.y,
    );
    return Offset(result.x, result.y);
  }

  void _drawSmoothSegment(Path path, List<Offset> points) {
    if (points.length < 2) return;
    for (var index = 1; index < points.length; index++) {
      final from = points[index - 1];
      final to = points[index];
      final mid = Offset((from.dx + to.dx) / 2, (from.dy + to.dy) / 2);
      path.quadraticBezierTo(from.dx, from.dy, mid.dx, mid.dy);
    }
  }

  void _drawOuterScales(Canvas canvas, List<Offset> points) {
    final gold = Paint()
      ..color = const Color(0xFFE0B84B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..isAntiAlias = false;
    final tealLight = Paint()
      ..color = const Color(0xFF2DA58F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..isAntiAlias = false;

    for (var index = 4; index < geometry.centerline.length - 2; index += 5) {
      final point = geometry.centerline[index];
      final center = points[index.clamp(0, points.length - 1)];
      final normal = Offset(
        -math.sin(point.orientation),
        math.cos(point.orientation),
      );
      final half = math.max(point.width * camera.scale * 0.42, 4.0);

      final left = center + normal * half;
      final right = center - normal * half;
      canvas.drawLine(left, right, gold);
      final rear = center - Offset(
        math.cos(point.orientation) * 5,
        math.sin(point.orientation) * 5,
      );
      canvas.drawArc(
        Rect.fromCircle(center: rear, radius: half * 0.72),
        point.orientation - math.pi * 0.55,
        math.pi * 1.1,
        false,
        tealLight,
      );
    }
  }

  void _drawGoldenBelly(Canvas canvas) {
    final left = <Offset>[];
    final right = <Offset>[];

    for (final point in geometry.centerline) {
      if (point.width < 3) continue;
      final tangent = Offset(
        math.cos(point.orientation),
        math.sin(point.orientation),
      );
      final normal = Offset(-tangent.dy, tangent.dx);
      final bellyWidth = point.width * 0.18 * camera.scale;
      final center = _toScreen(point.position);
      left.add(center + normal * bellyWidth);
      right.add(center - normal * bellyWidth);
    }

    if (left.length < 2) return;

    final path = Path()..moveTo(left.first.dx, left.first.dy);
    for (var index = 1; index < left.length; index++) {
      final from = left[index - 1];
      final to = left[index];
      final mid = Offset((from.dx + to.dx) / 2, (from.dy + to.dy) / 2);
      path.quadraticBezierTo(from.dx, from.dy, mid.dx, mid.dy);
    }
    for (var index = right.length - 1; index >= 0; index--) {
      final point = right[index];
      if (index == right.length - 1) {
        path.lineTo(point.dx, point.dy);
      } else {
        final from = right[index + 1];
        final mid = Offset((from.dx + point.dx) / 2,
            (from.dy + point.dy) / 2);
        path.quadraticBezierTo(from.dx, from.dy, mid.dx, mid.dy);
      }
    }
    path.close();

    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFF1C75B)
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );

    final ringPaint = Paint()
      ..color = const Color(0xFFE9A93F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..isAntiAlias = false;
    for (var index = 6; index < geometry.centerline.length - 2; index += 8) {
      final point = geometry.centerline[index];
      final center = _toScreen(point.position);
      final tangent = Offset(
        math.cos(point.orientation),
        math.sin(point.orientation),
      );
      final normal = Offset(-tangent.dy, tangent.dx);
      final half = point.width * 0.13 * camera.scale;
      canvas.drawLine(
        center - normal * half,
        center + normal * half,
        ringPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant SnakeContinuousPainter oldDelegate) {
    return oldDelegate.geometry != geometry ||
        oldDelegate.camera != camera ||
        oldDelegate.cameraCenter != cameraCenter;
  }
}
