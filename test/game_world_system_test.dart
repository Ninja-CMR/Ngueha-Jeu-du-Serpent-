import 'package:flutter_test/flutter_test.dart';

import 'package:ngeha/game_world/assets/asset_definition.dart';
import 'package:ngeha/game_world/assets/asset_registry.dart';
import 'package:ngeha/game_world/assets/environment_asset_catalog.dart';
import 'package:ngeha/game_world/boundaries/world_bounds.dart';
import 'package:ngeha/game_world/camera/world_camera.dart';
import 'package:ngeha/game_world/configuration/ngueha_world_configuration.dart';
import 'package:ngeha/game_world/coordinates/world_coordinates.dart';
import 'package:ngeha/game_world/terrain/terrain_layer.dart';
import 'package:ngeha/game_world/terrain/terrain_zone.dart';

void main() {
  test('le registre retrouve une définition et résout le fallback', () {
    const registry = AssetRegistry(
      fallbackPath: 'assets/images/fallback.png',
      definitions: <AssetDefinition>[
        AssetDefinition(
          id: 'rock',
          category: 'rock',
          primaryPath: 'assets/images/rock.png',
          fallbackPath: 'assets/images/rock-fallback.png',
        ),
      ],
    );

    expect(registry.findById('rock')?.primaryPath, 'assets/images/rock.png');
    expect(registry.resolvePath('unknown'), 'assets/images/fallback.png');
  });

  test('le catalogue signale les ressources manquantes', () {
    const registry = AssetRegistry(
      fallbackPath: 'assets/images/fallback.png',
      definitions: <AssetDefinition>[
        AssetDefinition(
          id: 'rock',
          category: 'rock',
          primaryPath: 'assets/images/rock.png',
        ),
        AssetDefinition(
          id: 'tree',
          category: 'tree',
          primaryPath: 'assets/images/tree.png',
        ),
      ],
    );

    expect(
      registry.findMissingReferences(<String>{'assets/images/rock.png'}),
      <String>['assets/images/tree.png'],
    );

    final catalog = EnvironmentAssetCatalog(registry: registry);
    catalog.registerAvailability('assets/images/rock.png', true);
    expect(catalog.resolveAsset('rock'), 'assets/images/rock.png');
    expect(catalog.resolveAsset('tree'), 'assets/images/fallback.png');
  });

  test('la caméra distingue monde et écran et respecte les limites', () {
    const camera = WorldCamera(
      worldWidth: 1536,
      worldHeight: 1024,
      viewportWidth: 390,
      viewportHeight: 844,
      scale: 1,
    );

    final screen = camera.worldToScreen(768, 512, 768, 512);
    expect(screen.x, 195);
    expect(screen.y, 422);

    final world = camera.screenToWorld(195, 422, 768, 512);
    expect(world.x, 768);
    expect(world.y, 512);

    final constrained = camera.constrainCenter(-100, 2000);
    expect(constrained.x, 195);
    expect(constrained.y, 602);
  });

  test('les bornes du monde contraignent les coordonnées', () {
    const bounds = WorldBounds(width: 1536, height: 1024);

    expect(bounds.contains(1536, 1024), isTrue);
    expect(bounds.contains(-1, 10), isFalse);

    final constrained = bounds.constrain(const WorldCoordinates(2000, -10));
    expect(constrained.x, 1536);
    expect(constrained.y, 0);
  });

  test('une zone de terrain retourne sa surface à une coordonnée', () {
    const river = TerrainZone(
      id: 'river-center',
      surface: 'river',
      topLeft: WorldCoordinates(700, 0),
      width: 120,
      height: 1024,
      walkable: false,
    );
    const terrain = TerrainLayer(id: 'base', zones: <TerrainZone>[river]);

    expect(terrain.zoneAt(750, 500)?.id, 'river-center');
    expect(terrain.zoneAt(100, 500), isNull);
  });

  test('la configuration centrale conserve ses dimensions de référence', () {
    final configuration = NguehaWorldConfiguration.create();

    expect(configuration.worldWidth, 1536);
    expect(configuration.worldHeight, 1024);
    expect(configuration.definitions, hasLength(4));
    expect(configuration.terrainZones, hasLength(2));
    expect(configuration.terrainZones[0].id, 'ground-base');
    expect(configuration.terrainZones[0].surface, 'ground');
    expect(configuration.terrainZones[1].id, 'river-center');
    expect(configuration.terrainZones[1].topLeft.x, 700);
    expect(configuration.terrainZones[1].topLeft.y, 0);
    expect(configuration.terrainZones[1].width, 120);
    expect(configuration.terrainZones[1].height, 1024);
    expect(configuration.terrainZones[1].walkable, false);
    expect(configuration.placements, hasLength(8));
    expect(
      configuration.placements.map((placement) => placement.instance.assetPath),
      containsAll(<String?>[
        'assets/images/rock.png',
        'assets/images/buisson.png',
        'assets/images/hut.jpeg',
        'assets/images/tree.png',
      ]),
    );
  });
}
