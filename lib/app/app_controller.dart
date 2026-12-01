import 'package:flutter/foundation.dart';

import 'app_initializer.dart';
import 'app_state.dart';

class AppController extends ChangeNotifier {
  AppController({required AppInitializer initializer})
    : _initializer = initializer,
      _state = const AppStartupState.initializing();

  final AppInitializer _initializer;
  AppStartupState _state;
  Future<void>? _starting;

  AppStartupState get state => _state;

  Future<void> start() {
    if (_starting != null) return _starting!;

    final starting = _run();
    _starting = starting;
    return starting.whenComplete(() {
      _starting = null;
    });
  }

  Future<void> retry() async {
    if (_state.status == AppStartupStatus.error) await start();
  }

  Future<void> _run() async {
    _update(const AppStartupState.initializing());

    try {
      _update(const AppStartupState.databaseInitializing());
      final result = await _initializer.initialize(
        onDatabaseInitialized: () {},
        onPlayerLoading: () {
          _update(const AppStartupState.playerLoading());
        },
        onLoadingData: () {
          _update(const AppStartupState.loadingData());
        },
      );
      _update(AppStartupState.ready(result.player));
    } catch (_) {
      _update(
        const AppStartupState.error(
          'NGEHA n’a pas pu être initialisé. Vérifiez votre appareil puis réessayez.',
        ),
      );
    }
  }

  void _update(AppStartupState state) {
    _state = state;
    notifyListeners();
  }
}
