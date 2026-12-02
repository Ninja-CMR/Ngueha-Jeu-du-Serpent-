class CameraConfiguration {
  const CameraConfiguration({
    this.initialScale = 1,
    this.minScale = 0.5,
    this.maxScale = 2,
    this.followPosition = true,
  });

  final double initialScale;
  final double minScale;
  final double maxScale;
  final bool followPosition;

  bool get isValid => minScale > 0 && maxScale >= minScale;

  double clampScale(double scale) {
    if (scale < minScale) return minScale;
    if (scale > maxScale) return maxScale;
    return scale;
  }
}
