import 'package:flutter_test/flutter_test.dart';

import 'package:ngeha/data/repositories/player_repository.dart';
import 'package:ngeha/models/player.dart';
import 'package:ngeha/services/player_service.dart';

class FakePlayerRepository implements PlayerRepositoryInterface {
  FakePlayerRepository({this.player, this.error});

  Player? player;
  Object? error;
  int findFirstCalls = 0;
  int findByIdCalls = 0;
  int createCalls = 0;
  int updateCalls = 0;

  @override
  Future<Player?> findFirstPlayer() async {
    findFirstCalls++;
    if (error != null) throw error!;
    return player;
  }

  @override
  Future<Player?> findPlayerById(int id) async {
    findByIdCalls++;
    if (error != null) throw error!;
    return player?.id == id ? player : null;
  }

  @override
  Future<Player> createLocalPlayer({String pseudo = 'Joueur 1'}) async {
    createCalls++;
    if (error != null) throw error!;
    player = Player(id: 1, pseudo: pseudo, createdAt: '2026-12-01');
    return player!;
  }

  @override
  Future<Player?> updatePlayerPseudo(int id, String pseudo) async {
    updateCalls++;
    if (error != null) throw error!;
    if (player?.id != id) return null;
    player = player!.copyWith(pseudo: pseudo);
    return player;
  }
}

void main() {
  test('premier lancement crée le joueur par défaut', () async {
    final repository = FakePlayerRepository();
    final service = PlayerService(repository);

    final player = await service.getOrCreateLocalPlayer();

    expect(player.id, 1);
    expect(player.pseudo, 'Joueur 1');
    expect(player.createdAt, '2026-12-01');
    expect(repository.createCalls, 1);
  });

  test('joueur existant est récupéré sans création', () async {
    final existing = Player(id: 7, pseudo: 'Ngueha', createdAt: '2026-11-30');
    final repository = FakePlayerRepository(player: existing);
    final service = PlayerService(repository);

    final player = await service.getOrCreateLocalPlayer();

    expect(player, existing);
    expect(repository.createCalls, 0);
  });

  test('plusieurs appels sont idempotents', () async {
    final repository = FakePlayerRepository();
    final service = PlayerService(repository);

    await Future.wait(<Future<Player>>[
      service.getOrCreateLocalPlayer(),
      service.getOrCreateLocalPlayer(),
      service.getOrCreateLocalPlayer(),
    ]);

    expect(repository.findFirstCalls, 1);
    expect(repository.createCalls, 1);
  });

  test('le service conserve le joueur actif après recréation', () async {
    final repository = FakePlayerRepository();
    final firstService = PlayerService(repository);
    final first = await firstService.getOrCreateLocalPlayer();

    final secondService = PlayerService(repository);
    final second = await secondService.getOrCreateLocalPlayer();

    expect(second, first);
    expect(repository.createCalls, 1);
  });

  test('mise à jour du pseudo valide et persiste', () async {
    final repository = FakePlayerRepository();
    final service = PlayerService(repository);
    await service.getOrCreateLocalPlayer();

    final updated = await service.updatePseudo('  Samathan  ');

    expect(updated.pseudo, 'Samathan');
    expect(service.activePlayer?.pseudo, 'Samathan');
    expect(repository.updateCalls, 1);
  });

  test('pseudo vide est rejeté', () async {
    final repository = FakePlayerRepository();
    final service = PlayerService(repository);
    await service.getOrCreateLocalPlayer();

    await expectLater(service.updatePseudo('   '), throwsArgumentError);
    expect(repository.updateCalls, 0);
  });

  test('erreur de stockage est remontée', () async {
    final repository = FakePlayerRepository(
      error: Exception('SQLite indisponible'),
    );
    final service = PlayerService(repository);

    await expectLater(service.getOrCreateLocalPlayer(), throwsException);
    expect(service.status, PlayerServiceStatus.error);
  });

  test('récupération par identifiant existe ou retourne null', () async {
    final existing = Player(id: 7, pseudo: 'Ngueha', createdAt: '2026-12-01');
    final repository = FakePlayerRepository(player: existing);
    final service = PlayerService(repository);

    expect(await service.getPlayerById(7), existing);
    expect(await service.getPlayerById(8), isNull);
  });
}
