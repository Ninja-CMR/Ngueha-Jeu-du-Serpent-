import '../models/world_object_definition.dart';
import '../models/world_object_instance.dart';
import '../models/object_properties.dart';

class ObjectFactory {
  const ObjectFactory();

  WorldObjectInstance create({
    required String id,
    required WorldObjectDefinition definition,
    required WorldPosition position,
    WorldSize? size,
    double rotationRadians = 0,
    String? assetPath,
    WorldObjectProperties? properties,
  }) {
    return WorldObjectInstance(
      id: id,
      definitionId: definition.id,
      position: position,
      size: size,
      rotationRadians: rotationRadians,
      assetPath: assetPath ?? definition.primaryAsset,
      properties: properties ?? definition.defaultProperties,
    );
  }
}
