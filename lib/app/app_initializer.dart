import '../models/player.dart';
import 'app_dependencies.dart';

class AppStartupResult {
  const AppStartupResult({required this.player});

  final Player player;
}

class AppInitializer {
  AppInitializer({AppDependencies? dependencies})
    : _dependencies = dependencies ?? ProductionAppDependencies();

  final AppDependencies _dependencies;
  Future<AppStartupResult>? _initializing;

  Future<AppStartupResult> initialize({
    void Function()? onDatabaseInitialized,
    void Function()? onPlayerLoading,
    void Function()? onLoadingData,
  }) {
    if (_initializing != null) return _initializing!;

    final operation = _run(
      onDatabaseInitialized: onDatabaseInitialized,
      onPlayerLoading: onPlayerLoading,
      onLoadingData: onLoadingData,
    );

    _initializing = operation;
    operation.then<void>(
      (_) {
        _initializing = null;
      },
      onError: (Object error, StackTrace stackTrace) {
        _initializing = null;
      },
    );

    return operation;
  }

  Future<AppStartupResult> _run({
    void Function()? onDatabaseInitialized,
    void Function()? onPlayerLoading,
    void Function()? onLoadingData,
  }) async {
    await _dependencies.initializeDatabase();
    onDatabaseInitialized?.call();

    onPlayerLoading?.call();
    final Player player = await _dependencies.loadLocalPlayer();
    onLoadingData?.call();
    return AppStartupResult(player: player);
  }

  Future<AppStartupResult> retry({
    void Function()? onDatabaseInitialized,
    void Function()? onPlayerLoading,
    void Function()? onLoadingData,
  }) => initialize(
    onDatabaseInitialized: onDatabaseInitialized,
    onPlayerLoading: onPlayerLoading,
    onLoadingData: onLoadingData,
  );
}
