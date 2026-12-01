import '../models/world_object_definition.dart';
import '../environment/object_placement.dart';

class WorldConfiguration {
  const WorldConfiguration({
    required this.worldWidth,
    required this.worldHeight,
    this.definitions = const <WorldObjectDefinition>[],
    this.placements = const <ObjectPlacement>[],
    this.groups = const <ObjectPlacementGroup>[],
  });

  final double worldWidth;
  final double worldHeight;
  final List<WorldObjectDefinition> definitions;
  final List<ObjectPlacement> placements;
  final List<ObjectPlacementGroup> groups;

  bool get isValid => worldWidth > 0 && worldHeight > 0;

  WorldConfiguration copyWith({
    double? worldWidth,
    double? worldHeight,
    List<WorldObjectDefinition>? definitions,
    List<ObjectPlacement>? placements,
    List<ObjectPlacementGroup>? groups,
  }) {
    return WorldConfiguration(
      worldWidth: worldWidth ?? this.worldWidth,
      worldHeight: worldHeight ?? this.worldHeight,
      definitions: definitions ?? this.definitions,
      placements: placements ?? this.placements,
      groups: groups ?? this.groups,
    );
  }
}
