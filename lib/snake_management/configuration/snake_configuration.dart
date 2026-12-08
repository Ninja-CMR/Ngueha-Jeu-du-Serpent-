class SnakeConfiguration {
  const SnakeConfiguration({
    this.initialLength = 3,
    this.minimumLength = 2,
    this.maximumLength = 40,
    this.segmentSpacing = 32,
    this.logicalSpeed = 4,
    this.turnTransitionSeconds = 0.08,
  });

  final int initialLength;
  final int minimumLength;
  final int maximumLength;
  final double segmentSpacing;
  final double logicalSpeed;
  final double turnTransitionSeconds;
}
