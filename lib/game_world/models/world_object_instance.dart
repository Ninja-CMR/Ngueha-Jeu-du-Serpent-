import 'object_properties.dart';

class WorldPosition {
  const WorldPosition(this.x, this.y);

  final double x;
  final double y;

  WorldPosition copyWith({double? x, double? y}) {
    return WorldPosition(x ?? this.x, y ?? this.y);
  }
}

class WorldSize {
  const WorldSize(this.width, this.height);

  final double width;
  final double height;

  WorldSize copyWith({double? width, double? height}) {
    return WorldSize(width ?? this.width, height ?? this.height);
  }
}

class WorldObjectInstance {
  const WorldObjectInstance({
    required this.id,
    required this.definitionId,
    required this.position,
    this.size,
    this.rotationRadians = 0,
    this.assetPath,
    this.properties = const WorldObjectProperties(),
    this.visible = true,
  });

  final String id;
  final String definitionId;
  final WorldPosition position;
  final WorldSize? size;
  final double rotationRadians;
  final String? assetPath;
  final WorldObjectProperties properties;
  final bool visible;

  bool get isPositionValid => position.x.isFinite && position.y.isFinite;

  bool get isSizeValid =>
      size == null || (size!.width >= 0 && size!.height >= 0);

  WorldObjectInstance copyWith({
    String? id,
    WorldPosition? position,
    WorldSize? size,
    double? rotationRadians,
    String? assetPath,
    WorldObjectProperties? properties,
    bool? visible,
  }) {
    return WorldObjectInstance(
      id: id ?? this.id,
      definitionId: definitionId,
      position: position ?? this.position,
      size: size ?? this.size,
      rotationRadians: rotationRadians ?? this.rotationRadians,
      assetPath: assetPath ?? this.assetPath,
      properties: properties ?? this.properties,
      visible: visible ?? this.visible,
    );
  }
}
