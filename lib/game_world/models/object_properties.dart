enum WorldObjectInteraction { none, decorative, trigger }

enum WorldObjectBehavior { traversable, blocking, interactive }

class WorldObjectProperties {
  const WorldObjectProperties({
    this.behavior = WorldObjectBehavior.traversable,
    this.interaction = WorldObjectInteraction.none,
    this.extra = const <String, Object?>{},
  });

  final WorldObjectBehavior behavior;
  final WorldObjectInteraction interaction;
  final Map<String, Object?> extra;

  WorldObjectProperties copyWith({
    WorldObjectBehavior? behavior,
    WorldObjectInteraction? interaction,
    Map<String, Object?>? extra,
  }) {
    return WorldObjectProperties(
      behavior: behavior ?? this.behavior,
      interaction: interaction ?? this.interaction,
      extra: Map<String, Object?>.unmodifiable(extra ?? this.extra),
    );
  }
}
