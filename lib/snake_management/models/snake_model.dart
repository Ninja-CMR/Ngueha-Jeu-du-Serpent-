import 'snake_segment.dart';
import 'snake_types.dart';

class SnakeModel {
  const SnakeModel({
    required this.id,
    required this.segments,
    required this.direction,
    this.status = SnakeStatus.idle,
  });

  final String id;
  final List<SnakeSegment> segments;
  final SnakeDirection direction;
  final SnakeStatus status;

  int get length => segments.length;
  SnakeSegment get head => segments.first;
  SnakeSegment get tail => segments.last;
  SnakePosition get headPosition => head.position;

  SnakeModel copyWith({
    List<SnakeSegment>? segments,
    SnakeDirection? direction,
    SnakeStatus? status,
  }) {
    return SnakeModel(
      id: id,
      segments: segments ?? this.segments,
      direction: direction ?? this.direction,
      status: status ?? this.status,
    );
  }

  factory SnakeModel.create({
    required String id,
    required SnakePosition headPosition,
    required SnakeDirection direction,
    required int initialLength,
    required double segmentSpacing,
  }) {
    if (initialLength < 2) {
      throw ArgumentError.value(
        initialLength,
        'initialLength',
        'Minimum length is 2',
      );
    }

    final positions = <SnakePosition>[];
    final backward = switch (direction) {
      SnakeDirection.right => const SnakePosition(-1, 0),
      SnakeDirection.left => const SnakePosition(1, 0),
      SnakeDirection.up => const SnakePosition(0, 1),
      SnakeDirection.down => const SnakePosition(0, -1),
    };

    for (var index = 0; index < initialLength; index++) {
      positions.add(
        SnakePosition(
          headPosition.x + backward.x * index * segmentSpacing,
          headPosition.y + backward.y * index * segmentSpacing,
        ),
      );
    }

    final segments = <SnakeSegment>[];
    for (var index = 0; index < positions.length; index++) {
      final type = index == 0
          ? SnakeSegmentType.head
          : index == positions.length - 1
          ? SnakeSegmentType.tail
          : SnakeSegmentType.body;
      segments.add(
        SnakeSegment(
          id: '$id-$index',
          position: positions[index],
          order: index,
          type: type,
          orientation: _orientationForDirection(direction),
          shape: type == SnakeSegmentType.head
              ? SnakeSegmentShape.head
              : type == SnakeSegmentType.tail
              ? SnakeSegmentShape.tail
              : SnakeSegmentShape.straightHorizontal,
        ),
      );
    }

    return SnakeModel(
      id: id,
      segments: List<SnakeSegment>.unmodifiable(segments),
      direction: direction,
    );
  }

  static SnakeOrientation _orientationForDirection(SnakeDirection direction) {
    return switch (direction) {
      SnakeDirection.up => SnakeOrientation.up,
      SnakeDirection.down => SnakeOrientation.down,
      SnakeDirection.left => SnakeOrientation.left,
      SnakeDirection.right => SnakeOrientation.right,
    };
  }

  SnakeModel grow(int count, double segmentSpacing) {
    if (count < 1 || segments.isEmpty) return this;

    final grown = List<SnakeSegment>.from(segments);
    var previous = grown[grown.length - 2 < 0 ? 0 : grown.length - 2];
    var tail = grown.last;

    for (var index = 0; index < count; index++) {
      final dx = tail.position.x - previous.position.x;
      final dy = tail.position.y - previous.position.y;
      final distance = dx.abs() + dy.abs();
      final step = distance == 0
          ? switch (direction) {
              SnakeDirection.up => SnakePosition(0, segmentSpacing),
              SnakeDirection.down => SnakePosition(0, -segmentSpacing),
              SnakeDirection.left => SnakePosition(segmentSpacing, 0),
              SnakeDirection.right => SnakePosition(-segmentSpacing, 0),
            }
          : SnakePosition(
              dx.abs() >= dy.abs()
                  ? (dx < 0 ? -segmentSpacing : segmentSpacing)
                  : 0,
              dy.abs() > dx.abs()
                  ? (dy < 0 ? -segmentSpacing : segmentSpacing)
                  : 0,
            );

      final newTailPosition = SnakePosition(
        tail.position.x + step.x,
        tail.position.y + step.y,
      );

      grown[grown.length - 1] = tail.copyWith(type: SnakeSegmentType.body);
      previous = tail;
      tail = SnakeSegment(
        id: '$id-tail-${grown.length}',
        position: newTailPosition,
        order: grown.length,
        type: SnakeSegmentType.tail,
        orientation: tail.orientation,
        shape: SnakeSegmentShape.tail,
      );
      grown.add(tail);
    }

    return copyWith(
      segments: List<SnakeSegment>.unmodifiable(grown),
      status: SnakeStatus.growing,
    );
  }
}
