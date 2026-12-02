import 'package:flutter/material.dart';

import '../camera/world_camera.dart';
import '../configuration/world_configuration.dart';
import '../terrain/terrain_zone.dart';

class GameWorldPainter extends CustomPainter {
  const GameWorldPainter({
    required this.configuration,
    required this.cameraCenter,
  });

  final WorldConfiguration configuration;
  final Offset cameraCenter;

  @override
  void paint(Canvas canvas, Size size) {
    final camera = WorldCamera(
      worldWidth: configuration.worldWidth,
      worldHeight: configuration.worldHeight,
      viewportWidth: size.width,
      viewportHeight: size.height,
      scale: configuration.cameraConfiguration.initialScale,
    );

    final center = camera.constrainCenter(cameraCenter.dx, cameraCenter.dy);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF74A85A),
    );

    for (final TerrainZone zone in configuration.terrainZones) {
      final topLeft = camera.worldToScreen(
        zone.topLeft.x,
        zone.topLeft.y,
        center.x,
        center.y,
      );
      final bottomRight = camera.worldToScreen(
        zone.topLeft.x + zone.width,
        zone.topLeft.y + zone.height,
        center.x,
        center.y,
      );
      final rect = Rect.fromLTRB(
        topLeft.x,
        topLeft.y,
        bottomRight.x,
        bottomRight.y,
      );
      canvas.drawRect(rect, Paint()..color = _terrainColor(zone.surface));
    }

    for (final placement in configuration.placements) {
      final instance = placement.instance;
      final point = camera.worldToScreen(
        instance.position.x,
        instance.position.y,
        center.x,
        center.y,
      );
      if (point.x < -80 ||
          point.x > size.width + 80 ||
          point.y < -80 ||
          point.y > size.height + 80) {
        continue;
      }
      final width = instance.size?.width ?? 32;
      final height = instance.size?.height ?? 32;
      canvas.save();
      canvas.translate(point.x, point.y);
      canvas.rotate(instance.rotationRadians);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: width, height: height),
        Paint()..color = _objectColor(instance.definitionId),
      );
      canvas.restore();
    }
  }

  Color _terrainColor(String surface) {
    switch (surface) {
      case 'river':
        return const Color(0xFF4A9FCC);
      case 'sand':
        return const Color(0xFFE2C47D);
      case 'forest':
        return const Color(0xFF4D7D43);
      default:
        return const Color(0xFF86B85A);
    }
  }

  Color _objectColor(String definitionId) {
    if (definitionId.contains('rock')) return const Color(0xFF77766F);
    if (definitionId.contains('tree')) return const Color(0xFF356E3A);
    if (definitionId.contains('house') || definitionId.contains('hut')) {
      return const Color(0xFFC68A42);
    }
    if (definitionId.contains('flower')) return const Color(0xFFE49CA5);
    return const Color(0xFF9AAE55);
  }

  @override
  bool shouldRepaint(covariant GameWorldPainter oldDelegate) {
    return oldDelegate.configuration != configuration ||
        oldDelegate.cameraCenter != cameraCenter;
  }
}
