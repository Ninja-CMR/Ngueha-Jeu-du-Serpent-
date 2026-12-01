import 'package:flutter_test/flutter_test.dart';

import 'package:ngeha/app/app.dart';
import 'package:ngeha/app/app_controller.dart';
import 'package:ngeha/app/app_dependencies.dart';
import 'package:ngeha/app/app_initializer.dart';
import 'package:ngeha/app/app_state.dart';
import 'package:ngeha/models/player.dart';

class WidgetFakeDependencies implements AppDependencies {
  WidgetFakeDependencies({this.databaseError, this.playerError, this.player});

  final Object? databaseError;
  final Object? playerError;
  final Player? player;

  @override
  Future<void> initializeDatabase() async {
    if (databaseError != null) throw databaseError!;
  }

  @override
  Future<Player> loadLocalPlayer() async {
    if (playerError != null) throw playerError!;
    return player ??
        const Player(id: 1, pseudo: 'Joueur 1', createdAt: '2026-12-01');
  }

  @override
  Future<void> close() async {}
}

void main() {
  testWidgets('affiche l’écran de démarrage avant la HomePage', (
    WidgetTester tester,
  ) async {
    final controller = AppController(
      initializer: AppInitializer(dependencies: WidgetFakeDependencies()),
    );

    await tester.pumpWidget(NgehaApp(controller: controller));

    expect(find.text('NGEHA'), findsOneWidget);
    expect(find.text('Préparation du jeu'), findsOneWidget);
    expect(find.text('Mode classique'), findsNothing);

    await tester.pump();
    await tester.pump();

    expect(controller.state.status, AppStartupStatus.ready);
    expect(find.text('Mode classique'), findsOneWidget);
  });

  testWidgets('affiche l’écran d’erreur avec une option Réessayer', (
    WidgetTester tester,
  ) async {
    final controller = AppController(
      initializer: AppInitializer(
        dependencies: WidgetFakeDependencies(
          databaseError: Exception('SQLite indisponible'),
        ),
      ),
    );

    await tester.pumpWidget(NgehaApp(controller: controller));
    await tester.pump();

    expect(find.text('Impossible de démarrer NGEHA'), findsOneWidget);
    expect(find.text('Réessayer'), findsOneWidget);
  });
}
