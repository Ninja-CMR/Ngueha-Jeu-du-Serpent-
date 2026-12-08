import '../models/snake_segment.dart';
import '../models/snake_types.dart';

class SnakeShapeResolver {
  const SnakeShapeResolver();

  List<SnakeSegment> resolve(List<SnakeSegment> segments) {
    if (segments.isEmpty) return const <SnakeSegment>[];

    final resolved = <SnakeSegment>[];
    for (var index = 0; index < segments.length; index++) {
      final segment = segments[index];
      if (index == 0) {
        resolved.add(
          segment.copyWith(
            type: SnakeSegmentType.head,
            shape: SnakeSegmentShape.head,
          ),
        );
        continue;
      }
      if (index == segments.length - 1) {
        resolved.add(
          segment.copyWith(
            type: SnakeSegmentType.tail,
            shape: SnakeSegmentShape.tail,
          ),
        );
        continue;
      }

      final previous = segments[index - 1].position;
      final current = segment.position;
      final next = segments[index + 1].position;

      final incoming = _axisBetween(previous, current);
      final outgoing = _axisBetween(current, next);
      final isCorner = incoming != outgoing;

      resolved.add(
        segment.copyWith(
          type: SnakeSegmentType.body,
          shape: isCorner
              ? SnakeSegmentShape.corner
              : incoming == SnakeSegmentAxis.horizontal
              ? SnakeSegmentShape.straightHorizontal
              : SnakeSegmentShape.straightVertical,
          orientation: _orientationBetween(current, next),
        ),
      );
    }

    if (segments.length > 1) {
      final head = resolved.first;
      final tail = resolved.last;
      final tailPrevious = segments[segments.length - 2].position;
      resolved[0] = head.copyWith(
        orientation: _orientationBetween(segments[1].position, head.position),
      );
      resolved[resolved.length - 1] = tail.copyWith(
        orientation: _orientationBetween(tailPrevious, tail.position),
      );
    }

    return List<SnakeSegment>.unmodifiable(resolved);
  }

  SnakeSegmentAxis _axisBetween(SnakePosition first, SnakePosition second) {
    return (first.x - second.x).abs() > (first.y - second.y).abs()
        ? SnakeSegmentAxis.horizontal
        : SnakeSegmentAxis.vertical;
  }

  SnakeOrientation _orientationBetween(SnakePosition from, SnakePosition to) {
    if (to.x > from.x) return SnakeOrientation.right;
    if (to.x < from.x) return SnakeOrientation.left;
    if (to.y > from.y) return SnakeOrientation.down;
    return SnakeOrientation.up;
  }
}

enum SnakeSegmentAxis { horizontal, vertical }
