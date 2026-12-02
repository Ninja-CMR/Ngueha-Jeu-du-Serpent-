class WorldCoordinates {
  const WorldCoordinates(this.x, this.y);

  final double x;
  final double y;

  WorldCoordinates copyWith({double? x, double? y}) {
    return WorldCoordinates(x ?? this.x, y ?? this.y);
  }
}

class ScreenCoordinates {
  const ScreenCoordinates(this.x, this.y);

  final double x;
  final double y;

  ScreenCoordinates copyWith({double? x, double? y}) {
    return ScreenCoordinates(x ?? this.x, y ?? this.y);
  }
}
