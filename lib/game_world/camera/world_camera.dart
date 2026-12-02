class WorldCamera {
  const WorldCamera({
    required this.worldWidth,
    required this.worldHeight,
    required this.viewportWidth,
    required this.viewportHeight,
    this.scale = 1,
  });

  final double worldWidth;
  final double worldHeight;
  final double viewportWidth;
  final double viewportHeight;
  final double scale;

  double get visibleWorldWidth => viewportWidth / scale;
  double get visibleWorldHeight => viewportHeight / scale;

  ({double x, double y}) constrainCenter(double centerX, double centerY) {
    final halfWidth = visibleWorldWidth / 2;
    final halfHeight = visibleWorldHeight / 2;
    final x = visibleWorldWidth >= worldWidth
        ? worldWidth / 2
        : centerX.clamp(halfWidth, worldWidth - halfWidth).toDouble();
    final y = visibleWorldHeight >= worldHeight
        ? worldHeight / 2
        : centerY.clamp(halfHeight, worldHeight - halfHeight).toDouble();
    return (x: x, y: y);
  }

  ({double x, double y}) worldToScreen(
    double worldX,
    double worldY,
    double cameraCenterX,
    double cameraCenterY,
  ) {
    final center = constrainCenter(cameraCenterX, cameraCenterY);
    final screenX = (worldX - center.x) * scale + viewportWidth / 2;
    final screenY = (worldY - center.y) * scale + viewportHeight / 2;
    return (x: screenX, y: screenY);
  }

  ({double x, double y}) screenToWorld(
    double screenX,
    double screenY,
    double cameraCenterX,
    double cameraCenterY,
  ) {
    final center = constrainCenter(cameraCenterX, cameraCenterY);
    final worldX = (screenX - viewportWidth / 2) / scale + center.x;
    final worldY = (screenY - viewportHeight / 2) / scale + center.y;
    return (x: worldX, y: worldY);
  }

  bool containsWorldPoint(
    double worldX,
    double worldY,
    double cameraCenterX,
    double cameraCenterY,
  ) {
    final point = worldToScreen(worldX, worldY, cameraCenterX, cameraCenterY);
    return point.x >= 0 &&
        point.x <= viewportWidth &&
        point.y >= 0 &&
        point.y <= viewportHeight;
  }
}
