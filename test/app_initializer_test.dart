import 'package:flutter_test/flutter_test.dart';
import 'package:ngeha/app/app_controller.dart';
import 'package:ngeha/app/app_dependencies.dart';
import 'package:ngeha/app/app_initializer.dart';
import 'package:ngeha/app/app_state.dart';
import 'package:ngeha/models/player.dart';

class FakeAppDependencies implements AppDependencies {
  FakeAppDependencies({this.player, this.databaseError, this.playerError});

  final Player? player;
  final Object? databaseError;
  Object? playerError;
  int databaseCalls = 0;
  int playerCalls = 0;
  final List<String> order = <String>[];

  @override
  Future<void> initializeDatabase() async {
    databaseCalls++;
    order.add('database');
    if (databaseError != null) throw databaseError!;
  }

  @override
  Future<Player> loadLocalPlayer() async {
    playerCalls++;
    order.add('player');
    if (playerError != null) throw playerError!;
    return player!;
  }

  @override
  Future<void> close() async {}
}

void main() {
  final player = Player(id: 7, pseudo: 'Joueur Test', createdAt: '2026-12-01');

  test('initialisation réussie respecte l’ordre et devient READY', () async {
    final dependencies = FakeAppDependencies(player: player);
    final controller = AppController(
      initializer: AppInitializer(dependencies: dependencies),
    );

    await controller.start();

    expect(dependencies.order, <String>['database', 'player']);
    expect(controller.state.status, AppStartupStatus.ready);
    expect(controller.state.player, player);
  });

  test('joueur existant est récupéré sans nouvelle création', () async {
    final dependencies = FakeAppDependencies(player: player);
    final controller = AppController(
      initializer: AppInitializer(dependencies: dependencies),
    );

    await controller.start();

    expect(dependencies.playerCalls, 1);
    expect(controller.state.player?.id, 7);
  });

  test('joueur par défaut est récupéré via PlayerService', () async {
    final defaultPlayer = Player(
      id: 1,
      pseudo: 'Joueur 1',
      createdAt: '2026-12-01',
    );
    final dependencies = FakeAppDependencies(player: defaultPlayer);
    final controller = AppController(
      initializer: AppInitializer(dependencies: dependencies),
    );

    await controller.start();

    expect(controller.state.status, AppStartupStatus.ready);
    expect(controller.state.player?.pseudo, 'Joueur 1');
  });

  test('échec SQLite arrête avant le chargement du joueur', () async {
    final dependencies = FakeAppDependencies(
      databaseError: Exception('SQLite indisponible'),
    );
    final controller = AppController(
      initializer: AppInitializer(dependencies: dependencies),
    );

    await controller.start();

    expect(dependencies.databaseCalls, 1);
    expect(dependencies.playerCalls, 0);
    expect(controller.state.status, AppStartupStatus.error);
  });

  test('échec PlayerService conserve la base initialisée', () async {
    final dependencies = FakeAppDependencies(
      playerError: Exception('joueur indisponible'),
    );
    final controller = AppController(
      initializer: AppInitializer(dependencies: dependencies),
    );

    await controller.start();

    expect(dependencies.databaseCalls, 1);
    expect(dependencies.playerCalls, 1);
    expect(controller.state.status, AppStartupStatus.error);
  });

  test('retry rejoue la séquence après un échec', () async {
    final dependencies = FakeAppDependencies(
      player: player,
      playerError: Exception('premier échec'),
    );
    final controller = AppController(
      initializer: AppInitializer(dependencies: dependencies),
    );

    await controller.start();
    expect(controller.state.status, AppStartupStatus.error);

    dependencies.playerError = null;
    await controller.retry();

    expect(controller.state.status, AppStartupStatus.ready);
    expect(dependencies.databaseCalls, 2);
    expect(dependencies.playerCalls, 2);
  });

  test(
    'initialisations concurrentes ne dupliquent pas les opérations',
    () async {
      final dependencies = FakeAppDependencies(player: player);
      final initializer = AppInitializer(dependencies: dependencies);

      final first = initializer.initialize();
      final second = initializer.initialize();

      expect(first, same(second));
      await Future.wait(<Future<AppStartupResult>>[first, second]);

      expect(dependencies.databaseCalls, 1);
      expect(dependencies.playerCalls, 1);
    },
  );
}
