import 'package:flutter/material.dart';

import 'router/app_router.dart';

class NgehaApp extends StatelessWidget {
  const NgehaApp({super.key, required this.playerId, required this.pseudo});

  final int playerId;
  final String pseudo;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'NGEHA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      routerConfig: createAppRouter(playerId: playerId, pseudo: pseudo),
    );
  }
}
