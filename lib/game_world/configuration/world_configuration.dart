import '../assets/asset_registry.dart';
import '../camera/camera_configuration.dart';
import '../boundaries/world_bounds.dart';
import '../models/world_object_definition.dart';
import '../environment/object_placement.dart';
import '../terrain/terrain_zone.dart';

class WorldConfiguration {
  const WorldConfiguration({
    required this.worldWidth,
    required this.worldHeight,
    this.definitions = const <WorldObjectDefinition>[],
    this.placements = const <ObjectPlacement>[],
    this.groups = const <ObjectPlacementGroup>[],
    this.assetRegistry = const AssetRegistry(),
    this.cameraConfiguration = const CameraConfiguration(),
    this.terrainZones = const <TerrainZone>[],
    this.bounds,
  });

  final double worldWidth;
  final double worldHeight;
  final List<WorldObjectDefinition> definitions;
  final List<ObjectPlacement> placements;
  final List<ObjectPlacementGroup> groups;
  final AssetRegistry assetRegistry;
  final CameraConfiguration cameraConfiguration;
  final List<TerrainZone> terrainZones;
  final WorldBounds? bounds;

  bool get isValid => worldWidth > 0 && worldHeight > 0;

  WorldConfiguration copyWith({
    double? worldWidth,
    double? worldHeight,
    List<WorldObjectDefinition>? definitions,
    List<ObjectPlacement>? placements,
    List<ObjectPlacementGroup>? groups,
    AssetRegistry? assetRegistry,
    CameraConfiguration? cameraConfiguration,
    List<TerrainZone>? terrainZones,
    WorldBounds? bounds,
  }) {
    return WorldConfiguration(
      worldWidth: worldWidth ?? this.worldWidth,
      worldHeight: worldHeight ?? this.worldHeight,
      definitions: definitions ?? this.definitions,
      placements: placements ?? this.placements,
      groups: groups ?? this.groups,
      assetRegistry: assetRegistry ?? this.assetRegistry,
      cameraConfiguration: cameraConfiguration ?? this.cameraConfiguration,
      terrainZones: terrainZones ?? this.terrainZones,
      bounds: bounds ?? this.bounds,
    );
  }
}
