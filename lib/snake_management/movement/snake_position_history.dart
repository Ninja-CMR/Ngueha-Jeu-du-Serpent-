import '../models/snake_types.dart';

class SnakePositionHistory {
  SnakePositionHistory({required this.spacing}) : assert(spacing > 0);

  final double spacing;
  final List<SnakePosition> _positions = <SnakePosition>[];

  List<SnakePosition> get positions =>
      List<SnakePosition>.unmodifiable(_positions);

  void reset(SnakePosition position) {
    _positions
      ..clear()
      ..add(position);
  }

  void record(SnakePosition position) {
    if (_positions.isEmpty) {
      _positions.add(position);
      return;
    }

    final latest = _positions.first;
    final dx = position.x - latest.x;
    final dy = position.y - latest.y;
    final distance = (dx * dx + dy * dy) * 0.5;

    if (distance >= spacing * spacing) {
      _positions.insert(0, position);
    }
  }

  SnakePosition positionForSegment(int index) {
    if (_positions.isEmpty) {
      throw StateError('Position history is empty');
    }
    final historyIndex = (index * spacing).floor().clamp(
      0,
      _positions.length - 1,
    );
    return _positions[historyIndex];
  }
}
