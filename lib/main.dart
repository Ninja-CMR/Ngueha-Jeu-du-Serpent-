import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/app_initializer.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final startup = await AppInitializer().initialize();

  runApp(NgehaApp(playerId: startup.player.id, pseudo: startup.player.pseudo));
}
