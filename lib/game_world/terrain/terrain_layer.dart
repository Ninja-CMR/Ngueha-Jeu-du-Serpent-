import 'terrain_zone.dart';

class TerrainLayer {
  const TerrainLayer({
    required this.id,
    required this.zones,
    this.visible = true,
  });

  final String id;
  final List<TerrainZone> zones;
  final bool visible;

  TerrainZone? zoneAt(double x, double y) {
    for (final zone in zones) {
      if (zone.containsCoordinates(x, y)) return zone;
    }
    return null;
  }
}
