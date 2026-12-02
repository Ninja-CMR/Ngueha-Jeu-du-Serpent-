import '../coordinates/world_coordinates.dart';

class TerrainZone {
  const TerrainZone({
    required this.id,
    required this.surface,
    required this.topLeft,
    required this.width,
    required this.height,
    this.texturePath,
    this.walkable = true,
  });

  final String id;
  final String surface;
  final WorldCoordinates topLeft;
  final double width;
  final double height;
  final String? texturePath;
  final bool walkable;

  bool get isValid => id.isNotEmpty && width > 0 && height > 0;

  bool containsCoordinates(double x, double y) {
    return contains(WorldCoordinates(x, y));
  }

  bool contains(WorldCoordinates point) {
    return point.x >= topLeft.x &&
        point.x <= topLeft.x + width &&
        point.y >= topLeft.y &&
        point.y <= topLeft.y + height;
  }
}
