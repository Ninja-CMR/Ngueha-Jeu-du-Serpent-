import '../models/snake_model.dart';
import '../models/snake_segment.dart';
import '../models/snake_types.dart';

class SnakeMovementController {
  SnakeMovementController({
    required SnakeModel snake,
    required this.segmentSpacing,
    this.minX = 24,
    this.minY = 24,
    this.maxX = 1512,
    this.maxY = 1000,
  }) : _snake = snake;

  final double segmentSpacing;
  final double minX;
  final double minY;
  final double maxX;
  final double maxY;

  SnakeModel _snake;

  SnakeModel get snake => _snake;

  SnakePosition get headPosition => _snake.headPosition;

  SnakeDirection get direction => _snake.direction;

  bool changeDirection(SnakeDirection direction) {
    if (_areOpposite(_snake.direction, direction)) return false;
    _snake = _snake.copyWith(direction: direction);
    return true;
  }

  SnakeModel updatePositions(SnakeModel snake) {
    final movement = switch (_snake.direction) {
      SnakeDirection.up => const SnakePosition(0, -1),
      SnakeDirection.down => const SnakePosition(0, 1),
      SnakeDirection.left => const SnakePosition(-1, 0),
      SnakeDirection.right => const SnakePosition(1, 0),
    };

    final previous = snake.segments;
    final candidate = previous.first.position + movement * segmentSpacing;
    final constrainedHead = SnakePosition(
      candidate.x.clamp(minX, maxX),
      candidate.y.clamp(minY, maxY),
    );

    final moved = <SnakeSegment>[
      previous.first.copyWith(
        position: constrainedHead,
        type: SnakeSegmentType.head,
        shape: SnakeSegmentShape.head,
      ),
    ];

    for (var index = 1; index < previous.length; index++) {
      final isTail = index == previous.length - 1;
      moved.add(
        previous[index].copyWith(
          position: previous[index - 1].position,
          type: isTail ? SnakeSegmentType.tail : SnakeSegmentType.body,
          shape: isTail ? SnakeSegmentShape.tail : previous[index].shape,
        ),
      );
    }

    _snake = snake.copyWith(segments: List<SnakeSegment>.unmodifiable(moved));
    return _snake;
  }

  bool _areOpposite(SnakeDirection current, SnakeDirection next) {
    return (current == SnakeDirection.up && next == SnakeDirection.down) ||
        (current == SnakeDirection.down && next == SnakeDirection.up) ||
        (current == SnakeDirection.left && next == SnakeDirection.right) ||
        (current == SnakeDirection.right && next == SnakeDirection.left);
  }
}

extension _SnakePositionMultiply on SnakePosition {
  SnakePosition operator *(double factor) {
    return SnakePosition(x * factor, y * factor);
  }
}
