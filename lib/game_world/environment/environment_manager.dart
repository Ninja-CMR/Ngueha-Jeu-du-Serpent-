import '../configuration/world_configuration.dart';
import '../models/world_object_definition.dart';
import '../models/world_object_instance.dart';
import 'object_factory.dart';

class EnvironmentManager {
  EnvironmentManager({required this.configuration, ObjectFactory? factory})
    : _factory = factory ?? const ObjectFactory();

  final WorldConfiguration configuration;
  final ObjectFactory _factory;

  final Map<String, WorldObjectInstance> _instances =
      <String, WorldObjectInstance>{};

  List<WorldObjectInstance> get instances {
    return List<WorldObjectInstance>.unmodifiable(_instances.values);
  }

  void initialize() {
    _instances.clear();

    final definitionsById = <String, WorldObjectDefinition>{
      for (final definition in configuration.definitions)
        definition.id: definition,
    };

    for (final placement in configuration.placements) {
      final instance = placement.instance;
      if (!definitionsById.containsKey(instance.definitionId)) {
        throw StateError(
          'Placement référence une définition inconnue : ${instance.definitionId}',
        );
      }
      if (_instances.containsKey(instance.id)) {
        throw StateError(
          'Identifiant d’instance du monde dupliqué : ${instance.id}',
        );
      }
      _instances[instance.id] = instance;
    }
  }

  WorldObjectInstance? findById(String id) => _instances[id];

  List<WorldObjectInstance> findByDefinition(String definitionId) {
    return _instances.values
        .where((instance) => instance.definitionId == definitionId)
        .toList(growable: false);
  }

  void addInstance(WorldObjectInstance instance) {
    if (_instances.containsKey(instance.id)) {
      throw StateError(
        'Identifiant d’instance du monde dupliqué : ${instance.id}',
      );
    }
    _instances[instance.id] = instance;
  }

  void updateInstance(WorldObjectInstance instance) {
    if (!_instances.containsKey(instance.id)) {
      throw StateError('Instance environnementale inconnue : ${instance.id}');
    }
    _instances[instance.id] = instance;
  }

  void removeInstance(String id) {
    _instances.remove(id);
  }

  ObjectFactory get factory => _factory;
}
