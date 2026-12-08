import '../models/snake_segment.dart';

class SnakeAnimationState {
  const SnakeAnimationState({
    this.renderSegments = const <SnakeSegment>[],
    this.progress = 0,
  });

  final List<SnakeSegment> renderSegments;
  final double progress;
}
