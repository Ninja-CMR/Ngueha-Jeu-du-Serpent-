import '../models/snake_segment.dart';
import '../models/snake_types.dart';

class SnakeInterpolator {
  const SnakeInterpolator();

  List<SnakeSegment> interpolate(
    List<SnakeSegment> previous,
    List<SnakeSegment> current,
    double progress,
  ) {
    final clamped = progress.clamp(0.0, 1.0).toDouble();
    final count = previous.length < current.length
        ? previous.length
        : current.length;
    final result = <SnakeSegment>[];

    for (var index = 0; index < count; index++) {
      final from = previous[index];
      final to = current[index];
      result.add(
        to.copyWith(
          position: SnakePosition(
            from.position.x + (to.position.x - from.position.x) * clamped,
            from.position.y + (to.position.y - from.position.y) * clamped,
          ),
        ),
      );
    }

    return List<SnakeSegment>.unmodifiable(result);
  }
}
