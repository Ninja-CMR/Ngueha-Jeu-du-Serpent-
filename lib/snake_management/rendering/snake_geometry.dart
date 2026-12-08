import 'dart:math' as math;

import '../models/snake_types.dart';

class SnakeGeometryPoint {
  const SnakeGeometryPoint({
    required this.position,
    required this.width,
    required this.orientation,
  });

  final SnakePosition position;
  final double width;
  final double orientation;
}

class SnakeGeometryResult {
  const SnakeGeometryResult({
    required this.centerline,
    required this.leftContour,
    required this.rightContour,
  });

  final List<SnakeGeometryPoint> centerline;
  final List<SnakePosition> leftContour;
  final List<SnakePosition> rightContour;

  bool get isEmpty => centerline.isEmpty;
}

class SnakeGeometry {
  const SnakeGeometry({
    this.neckWidth = 38,
    this.bodyWidth = 34,
    this.tailWidth = 28,
  });

  final double neckWidth;
  final double bodyWidth;
  final double tailWidth;

  SnakeGeometryResult build(List<SnakePosition> trajectory) {
    final unique = <SnakePosition>[];
    for (final point in trajectory) {
      if (unique.isEmpty ||
          (point.x - unique.last.x).abs() > 0.001 ||
          (point.y - unique.last.y).abs() > 0.001) {
        unique.add(point);
      }
    }

    if (unique.length == 1) {
      return SnakeGeometryResult(
        centerline: <SnakeGeometryPoint>[ 
          SnakeGeometryPoint(
            position: unique.first,
            width: neckWidth,
            orientation: 0,
          ),
        ],
        leftContour: <SnakePosition>[unique.first],
        rightContour: <SnakePosition>[unique.first],
      );
    }

    if (unique.length < 2) {
      return const SnakeGeometryResult(
        centerline: <SnakeGeometryPoint>[],
        leftContour: <SnakePosition>[],
        rightContour: <SnakePosition>[],
      );
    }

    final centers = _resample(unique, 8);
    final left = <SnakePosition>[];
    final right = <SnakePosition>[];
    final result = <SnakeGeometryPoint>[];

    for (var index = 0; index < centers.length; index++) {
      final previous = centers[index == 0 ? 0 : index - 1];
      final next = centers[index == centers.length - 1
          ? centers.length - 1
          : index + 1];
      final tangentX = next.x - previous.x;
      final tangentY = next.y - previous.y;
      final length = math.sqrt(tangentX * tangentX + tangentY * tangentY);
      final normalX = length == 0 ? 0.0 : -tangentY / length;
      final normalY = length == 0 ? 1.0 : tangentX / length;
      final orientation = length == 0
          ? 0.0
          : math.atan2(tangentY, tangentX);

      final t = index / (centers.length - 1);
      final width = _widthAt(t);
      left.add(SnakePosition(
        centers[index].x + normalX * width / 2,
        centers[index].y + normalY * width / 2,
      ).copyWith());
      right.add(SnakePosition(
        centers[index].x - normalX * width / 2,
        centers[index].y - normalY * width / 2,
      ).copyWith());
      result.add(SnakeGeometryPoint(
        position: centers[index],
        width: width,
        orientation: orientation,
      ));
    }

    return SnakeGeometryResult(
      centerline: List<SnakeGeometryPoint>.unmodifiable(result),
      leftContour: List<SnakePosition>.unmodifiable(left),
      rightContour: List<SnakePosition>.unmodifiable(right),
    );
  }

  double _widthAt(double t) {
    if (t < 0.12) {
      final local = (t / 0.12).clamp(0.0, 1.0);
      return neckWidth + (bodyWidth - neckWidth) * local;
    }
    if (t < 0.72) return bodyWidth;

    final local = ((t - 0.72) / 0.28).clamp(0.0, 1.0);
    final taper = math.pow(1 - local, 1.25).toDouble();
    return math.max(tailWidth * taper, 1.5);
  }

  List<SnakePosition> _resample(List<SnakePosition> points, int perSegment) {
    final result = <SnakePosition>[points.first];
    for (var segment = 0; segment < points.length - 1; segment++) {
      final from = points[segment];
      final to = points[segment + 1];
      for (var step = 1; step <= perSegment; step++) {
        final t = step / perSegment;
        result.add(SnakePosition(
          from.x + (to.x - from.x) * t,
          from.y + (to.y - from.y) * t,
        ));
      }
    }

    // Insert a midpoint pass to soften cardinal 90-degree turns without
    // changing the logical positions supplied by the movement system.
    final smoothed = <SnakePosition>[result.first];
    for (var index = 1; index < result.length - 1; index++) {
      final previous = result[index - 1];
      final current = result[index];
      final next = result[index + 1];
      smoothed.add(SnakePosition(
        current.x * 0.75 + (previous.x + next.x) * 0.125,
        current.y * 0.75 + (previous.y + next.y) * 0.125,
      ));
    }
    smoothed.add(result.last);
    return smoothed;
  }
}
