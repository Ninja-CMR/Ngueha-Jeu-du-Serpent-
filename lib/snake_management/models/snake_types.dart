enum SnakeDirection { up, down, left, right }

enum SnakeSegmentType { head, body, tail }

enum SnakeSegmentShape {
  straightHorizontal,
  straightVertical,
  corner,
  head,
  tail,
}

enum SnakeOrientation { up, down, left, right }

enum SnakeStatus { idle, moving, growing, paused, finished }

class SnakePosition {
  const SnakePosition(this.x, this.y);

  final double x;
  final double y;

  SnakePosition copyWith({double? x, double? y}) {
    return SnakePosition(x ?? this.x, y ?? this.y);
  }

  SnakePosition operator +(SnakePosition other) {
    return SnakePosition(x + other.x, y + other.y);
  }

  @override
  bool operator ==(Object other) {
    return other is SnakePosition && x == other.x && y == other.y;
  }

  @override
  int get hashCode => Object.hash(x, y);
}
