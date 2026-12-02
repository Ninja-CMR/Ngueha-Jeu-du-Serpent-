import '../coordinates/world_coordinates.dart';

class WorldBounds {
  const WorldBounds({
    required this.width,
    required this.height,
    this.minX = 0,
    this.minY = 0,
  });

  final double width;
  final double height;
  final double minX;
  final double minY;

  double get maxX => minX + width;
  double get maxY => minY + height;

  bool get isValid => width > 0 && height > 0;

  bool contains(double x, double y) {
    return x >= minX && x <= maxX && y >= minY && y <= maxY;
  }

  bool containsCoordinates(WorldCoordinates point) {
    return contains(point.x, point.y);
  }

  WorldCoordinates constrain(WorldCoordinates point) {
    final x = point.x.clamp(minX, maxX).toDouble();
    final y = point.y.clamp(minY, maxY).toDouble();
    return WorldCoordinates(x, y);
  }
}
