import 'object_properties.dart';

enum WorldObjectCategory {
  terrain,
  vegetation,
  rock,
  structure,
  flower,
  bush,
  tree,
  boundary,
  decorative,
  functional,
  other,
}

class WorldObjectDefinition {
  const WorldObjectDefinition({
    required this.id,
    required this.category,
    required this.assetPaths,
    this.defaultProperties = const WorldObjectProperties(),
  });

  final String id;
  final WorldObjectCategory category;
  final List<String> assetPaths;
  final WorldObjectProperties defaultProperties;

  String? get primaryAsset => assetPaths.isEmpty ? null : assetPaths.first;
}
