import 'package:flutter_test/flutter_test.dart';

import 'package:ngeha/game_world/configuration/world_configuration.dart';
import 'package:ngeha/game_world/environment/environment_manager.dart';
import 'package:ngeha/game_world/environment/object_factory.dart';
import 'package:ngeha/game_world/environment/object_placement.dart';
import 'package:ngeha/game_world/models/object_properties.dart';
import 'package:ngeha/game_world/models/world_object_definition.dart';
import 'package:ngeha/game_world/models/world_object_instance.dart';

void main() {
  const rockDefinition = WorldObjectDefinition(
    id: 'rock',
    category: WorldObjectCategory.rock,
    assetPaths: <String>['assets/images/rock.png'],
    defaultProperties: WorldObjectProperties(
      behavior: WorldObjectBehavior.blocking,
      interaction: WorldObjectInteraction.none,
    ),
  );

  const factory = ObjectFactory();

  test('une définition générique crée plusieurs instances', () {
    final first = factory.create(
      id: 'rock-1',
      definition: rockDefinition,
      position: const WorldPosition(120, 180),
    );
    final second = factory.create(
      id: 'rock-2',
      definition: rockDefinition,
      position: const WorldPosition(350, 240),
      size: const WorldSize(48, 36),
      rotationRadians: 0.5,
    );

    expect(first.definitionId, 'rock');
    expect(second.definitionId, 'rock');
    expect(first.position, const WorldPosition(120, 180));
    expect(second.position, const WorldPosition(350, 240));
    expect(second.assetPath, 'assets/images/rock.png');
  });

  test('chaque instance peut modifier taille, rotation et propriétés', () {
    final instance = factory.create(
      id: 'tree-1',
      definition: const WorldObjectDefinition(
        id: 'tree',
        category: WorldObjectCategory.tree,
        assetPaths: <String>['assets/images/tree.png'],
      ),
      position: const WorldPosition(500, 400),
      size: const WorldSize(64, 96),
      rotationRadians: 1.2,
      properties: const WorldObjectProperties(
        behavior: WorldObjectBehavior.interactive,
        interaction: WorldObjectInteraction.trigger,
      ),
    );

    expect(instance.size, const WorldSize(64, 96));
    expect(instance.rotationRadians, 1.2);
    expect(instance.properties.behavior, WorldObjectBehavior.interactive);
    expect(instance.properties.interaction, WorldObjectInteraction.trigger);
  });

  test('EnvironmentManager charge des placements manuels et des groupes', () {
    final first = factory.create(
      id: 'rock-1',
      definition: rockDefinition,
      position: const WorldPosition(120, 180),
    );
    final second = factory.create(
      id: 'rock-2',
      definition: rockDefinition,
      position: const WorldPosition(350, 240),
    );

    final placements = <ObjectPlacement>[
      ObjectPlacement(instance: first, groupId: 'rocks-west'),
      ObjectPlacement(instance: second, groupId: 'rocks-west'),
    ];
    final configuration = WorldConfiguration(
      worldWidth: 800,
      worldHeight: 600,
      definitions: const <WorldObjectDefinition>[rockDefinition],
      placements: placements,
      groups: <ObjectPlacementGroup>[
        ObjectPlacementGroup(id: 'rocks-west', placements: placements),
      ],
    );

    final manager = EnvironmentManager(configuration: configuration);
    manager.initialize();

    expect(manager.instances, hasLength(2));
    expect(manager.findByDefinition('rock'), hasLength(2));
    expect(manager.findById('rock-1')?.position.x, 120);
  });

  test('un placement avec une définition inconnue est rejeté', () {
    final instance = factory.create(
      id: 'flower-1',
      definition: const WorldObjectDefinition(
        id: 'flower',
        category: WorldObjectCategory.flower,
        assetPaths: <String>['assets/images/flower.png'],
      ),
      position: const WorldPosition(10, 20),
    );

    final configuration = WorldConfiguration(
      worldWidth: 800,
      worldHeight: 600,
      placements: <ObjectPlacement>[ObjectPlacement(instance: instance)],
    );
    final manager = EnvironmentManager(configuration: configuration);

    expect(manager.initialize, throwsStateError);
  });

  test('une instance peut être mise à jour puis supprimée', () {
    final original = factory.create(
      id: 'rock-1',
      definition: rockDefinition,
      position: const WorldPosition(120, 180),
    );
    final configuration = WorldConfiguration(
      worldWidth: 800,
      worldHeight: 600,
      definitions: const <WorldObjectDefinition>[rockDefinition],
      placements: <ObjectPlacement>[ObjectPlacement(instance: original)],
    );
    final manager = EnvironmentManager(configuration: configuration);
    manager.initialize();

    manager.updateInstance(
      original.copyWith(position: const WorldPosition(130, 190)),
    );
    expect(manager.findById('rock-1')?.position, const WorldPosition(130, 190));

    manager.removeInstance('rock-1');
    expect(manager.findById('rock-1'), isNull);
  });
}
