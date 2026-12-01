import 'package:flutter/material.dart';

import '../models/player.dart';
import 'app_controller.dart';
import 'app_initializer.dart';
import 'app_state.dart';
import 'router/app_router.dart';

class NgehaApp extends StatefulWidget {
  const NgehaApp({super.key, this.controller});

  final AppController? controller;

  @override
  State<NgehaApp> createState() => _NgehaAppState();
}

class _NgehaAppState extends State<NgehaApp> {
  late final AppController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        widget.controller ?? AppController(initializer: AppInitializer());
    _controller.addListener(_onStateChanged);
    _controller.start();
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onStateChanged);
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
      useMaterial3: true,
    );

    final state = _controller.state;
    if (state.status == AppStartupStatus.ready && state.player != null) {
      final Player player = state.player!;
      return MaterialApp.router(
        title: 'NGEHA',
        debugShowCheckedModeBanner: false,
        theme: theme,
        routerConfig: createAppRouter(
          playerId: player.id,
          pseudo: player.pseudo,
        ),
      );
    }

    return MaterialApp(
      title: 'NGEHA',
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: state.status == AppStartupStatus.error
          ? _ErrorScreen(
              message: state.errorMessage,
              onRetry: _controller.retry,
            )
          : const _StartupScreen(),
    );
  }
}

class _StartupScreen extends StatelessWidget {
  const _StartupScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.grid_on_rounded, size: 72, color: Colors.green),
            SizedBox(height: 16),
            Text(
              'NGEHA',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 24),
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Préparation du jeu'),
          ],
        ),
      ),
    );
  }
}

class _ErrorScreen extends StatelessWidget {
  const _ErrorScreen({required this.message, required this.onRetry});

  final String? message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                const Text(
                  'Impossible de démarrer NGEHA',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text(
                  message ?? 'Une erreur est survenue.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: onRetry,
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
