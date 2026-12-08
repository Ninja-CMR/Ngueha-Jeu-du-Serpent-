import '../assets/asset_registry.dart';
import '../assets/asset_definition.dart';
import '../boundaries/world_bounds.dart';
import '../environment/object_placement.dart';
import '../models/object_properties.dart';
import '../camera/camera_configuration.dart';
import '../coordinates/world_coordinates.dart';
import '../models/world_object_definition.dart';
import '../models/world_object_instance.dart';
import '../terrain/terrain_zone.dart';
import 'world_configuration.dart';

class NguehaWorldConfiguration {
  const NguehaWorldConfiguration._();

  static const double referenceWidth = 1536;
  static const double referenceHeight = 1024;

  static WorldConfiguration create() {
    const rock = WorldObjectDefinition(
      id: 'rock-main',
      category: WorldObjectCategory.rock,
      assetPaths: <String>['assets/images/rock.png'],
      referenceWidth: 72,
      referenceHeight: 48,
      defaultProperties: WorldObjectProperties(
        behavior: WorldObjectBehavior.blocking,
      ),
    );

    const hut = WorldObjectDefinition(
      id: 'hut-main',
      category: WorldObjectCategory.structure,
      assetPaths: <String>['assets/images/hut.jpeg'],
      referenceWidth: 160,
      referenceHeight: 160,
      defaultProperties: WorldObjectProperties(
        behavior: WorldObjectBehavior.blocking,
      ),
    );

    const tree = WorldObjectDefinition(
      id: 'tree-main',
      category: WorldObjectCategory.tree,
      assetPaths: <String>['assets/images/tree.png'],
      referenceWidth: 96,
      referenceHeight: 128,
      defaultProperties: WorldObjectProperties(
        behavior: WorldObjectBehavior.blocking,
      ),
    );

    const bush = WorldObjectDefinition(
      id: 'bush-main',
      category: WorldObjectCategory.bush,
      assetPaths: <String>['assets/images/buisson.png'],
      referenceWidth: 64,
      referenceHeight: 64,
      defaultProperties: WorldObjectProperties(
        behavior: WorldObjectBehavior.blocking,
      ),
    );

    const placements = <ObjectPlacement>[
      ObjectPlacement(
        instance: WorldObjectInstance(
          id: 'rock-placement-1',
          definitionId: 'rock-main',
          position: WorldPosition(320, 280),
          size: WorldSize(72, 48),
          assetPath: 'assets/images/rock.png',
        ),
      ),
      ObjectPlacement(
        instance: WorldObjectInstance(
          id: 'bush-placement-1',
          definitionId: 'bush-main',
          position: WorldPosition(980, 420),
          size: WorldSize(64, 64),
          assetPath: 'assets/images/buisson.png',
        ),
      ),
      ObjectPlacement(
        instance: WorldObjectInstance(
          id: 'hut-placement-1',
          definitionId: 'hut-main',
          position: WorldPosition(1150, 760),
          size: WorldSize(160, 160),
          assetPath: 'assets/images/hut.jpeg',
        ),
      ),
      ObjectPlacement(
        instance: WorldObjectInstance(
          id: 'tree-placement-1',
          definitionId: 'tree-main',
          position: WorldPosition(600, 300),
          size: WorldSize(96, 128),
          assetPath: 'assets/images/tree.png',
        ),
      ),
      ObjectPlacement(
        instance: WorldObjectInstance(
          id: 'rock-placement-2',
          definitionId: 'rock-main',
          position: WorldPosition(400, 500),
          size: WorldSize(72, 48),
          assetPath: 'assets/images/rock.png',
        ),
      ),
      ObjectPlacement(
        instance: WorldObjectInstance(
          id: 'bush-placement-2',
          definitionId: 'bush-main',
          position: WorldPosition(900, 600),
          size: WorldSize(64, 64),
          assetPath: 'assets/images/buisson.png',
        ),
      ),
      ObjectPlacement(
        instance: WorldObjectInstance(
          id: 'hut-placement-2',
          definitionId: 'hut-main',
          position: WorldPosition(1300, 800),
          size: WorldSize(160, 160),
          assetPath: 'assets/images/hut.jpeg',
        ),
      ),
      ObjectPlacement(
        instance: WorldObjectInstance(
          id: 'tree-placement-2',
          definitionId: 'tree-main',
          position: WorldPosition(700, 400),
          size: WorldSize(96, 128),
          assetPath: 'assets/images/tree.png',
        ),
      ),
    ];

    return const WorldConfiguration(
      worldWidth: referenceWidth,
      worldHeight: referenceHeight,
      definitions: <WorldObjectDefinition>[rock, hut, tree, bush],
      placements: placements,
      groups: <ObjectPlacementGroup>[],
      assetRegistry: AssetRegistry(
        fallbackPath: 'assets/images/fallback.png',
        definitions: <AssetDefinition>[
          AssetDefinition(
            id: 'rock-main',
            category: 'rock',
            primaryPath: 'assets/images/rock.png',
            fallbackPath: 'assets/images/fallback.png',
          ),
          AssetDefinition(
            id: 'hut-main',
            category: 'structure',
            primaryPath: 'assets/images/hut.jpeg',
            fallbackPath: 'assets/images/fallback.png',
          ),
          AssetDefinition(
            id: 'tree-main',
            category: 'vegetation',
            primaryPath: 'assets/images/tree.png',
            fallbackPath: 'assets/images/fallback.png',
          ),
          AssetDefinition(
            id: 'bush-main',
            category: 'vegetation',
            primaryPath: 'assets/images/buisson.png',
            fallbackPath: 'assets/images/fallback.png',
          ),
        ],
      ),
      bounds: WorldBounds(width: referenceWidth, height: referenceHeight),
      cameraConfiguration: CameraConfiguration(initialScale: 1),
      terrainZones: <TerrainZone>[
        TerrainZone(
          id: 'ground-base',
          surface: 'ground',
          texturePath: 'assets/images/ground.png',
          topLeft: WorldCoordinates(0, 0),
          width: 1536,
          height: 1024,
        ),
        TerrainZone(
          id: 'river-center',
          surface: 'river',
          texturePath: 'assets/images/river.png',
          topLeft: WorldCoordinates(700, 0),
          width: 120,
          height: 1024,
          walkable: false,
        ),
      ],
    );
  }
}
