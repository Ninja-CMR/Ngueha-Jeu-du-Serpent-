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
    this.referenceWidth,
    this.referenceHeight,
    this.anchorX = 0.5,
    this.anchorY = 0.5,
    this.defaultProperties = const WorldObjectProperties(),
  });

  final String id;
  final WorldObjectCategory category;
  final List<String> assetPaths;
  final double? referenceWidth;
  final double? referenceHeight;
  final double anchorX;
  final double anchorY;
  final WorldObjectProperties defaultProperties;

  String? get primaryAsset => assetPaths.isEmpty ? null : assetPaths.first;
}
