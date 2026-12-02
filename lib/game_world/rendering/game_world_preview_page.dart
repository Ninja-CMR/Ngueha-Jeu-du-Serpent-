import 'package:flutter/material.dart';

import '../camera/world_camera.dart';
import '../configuration/ngueha_world_configuration.dart';

class GameWorldPreviewPage extends StatefulWidget {
  const GameWorldPreviewPage({super.key});

  @override
  State<GameWorldPreviewPage> createState() => _GameWorldPreviewPageState();
}

class _GameWorldPreviewPageState extends State<GameWorldPreviewPage> {
  Offset _cameraCenter = const Offset(768, 512);

  @override
  Widget build(BuildContext context) {
    final configuration = NguehaWorldConfiguration.create();

    return Scaffold(
      appBar: AppBar(title: const Text('Aperçu du monde')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final camera = WorldCamera(
            worldWidth: configuration.worldWidth,
            worldHeight: configuration.worldHeight,
            viewportWidth: constraints.maxWidth,
            viewportHeight: constraints.maxHeight,
            scale: configuration.cameraConfiguration.initialScale,
          );
          final center = camera.constrainCenter(
            _cameraCenter.dx,
            _cameraCenter.dy,
          );
          final children = <Widget>[
            SizedBox.expand(
              child: Image.asset('assets/images/ground.png', fit: BoxFit.cover),
            ),
          ];

          for (final zone in configuration.terrainZones) {
            if (zone.texturePath == null) continue;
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
            children.add(
              Positioned(
                left: topLeft.x,
                top: topLeft.y,
                width: (bottomRight.x - topLeft.x).clamp(
                  0,
                  constraints.maxWidth,
                ),
                height: (bottomRight.y - topLeft.y).clamp(
                  0,
                  constraints.maxHeight,
                ),
                child: Image.asset(zone.texturePath!, fit: BoxFit.fill),
              ),
            );
          }

          for (final placement in configuration.placements) {
            final instance = placement.instance;
            final point = camera.worldToScreen(
              instance.position.x,
              instance.position.y,
              center.x,
              center.y,
            );
            final size = instance.size;
            if (size == null) continue;
            children.add(
              Positioned(
                left: point.x - size.width / 2,
                top: point.y - size.height / 2,
                width: size.width,
                height: size.height,
                child: Image.asset(
                  instance.assetPath ?? 'assets/images/fallback.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) =>
                      Image.asset('assets/images/fallback.png'),
                ),
              ),
            );
          }

          return GestureDetector(
            onPanUpdate: (details) {
              setState(() {
                _cameraCenter = Offset(
                  (_cameraCenter.dx - details.delta.dx).clamp(0, 1536),
                  (_cameraCenter.dy - details.delta.dy).clamp(0, 1024),
                );
              });
            },
            child: Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.hardEdge,
              children: children,
            ),
          );
        },
      ),
    );
  }
}
