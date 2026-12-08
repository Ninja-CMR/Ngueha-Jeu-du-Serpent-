import 'snake_types.dart';

class SnakeSegment {
  const SnakeSegment({
    required this.id,
    required this.position,
    required this.order,
    required this.type,
    this.orientation = SnakeOrientation.right,
    this.shape = SnakeSegmentShape.straightHorizontal,
  });

  final String id;
  final SnakePosition position;
  final int order;
  final SnakeSegmentType type;
  final SnakeOrientation orientation;
  final SnakeSegmentShape shape;

  SnakeSegment copyWith({
    SnakePosition? position,
    SnakeSegmentType? type,
    SnakeOrientation? orientation,
    SnakeSegmentShape? shape,
  }) {
    return SnakeSegment(
      id: id,
      position: position ?? this.position,
      order: order,
      type: type ?? this.type,
      orientation: orientation ?? this.orientation,
      shape: shape ?? this.shape,
    );
  }
}
