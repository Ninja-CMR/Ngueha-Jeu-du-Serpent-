import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:ngeha/data/database/app_database.dart';
import 'package:ngeha/data/repositories/player_repository.dart';
import 'package:ngeha/services/player_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  test('creates one local player and retrieves it later', () async {
    final database = AppDatabase(databaseFactory: databaseFactoryFfi);
    final db = await database.database;

    final service = PlayerService(PlayerRepository(db));
    final first = await service.getOrCreateLocalPlayer();
    final second = await service.getOrCreateLocalPlayer();

    expect(first.id, second.id);
    expect(second.pseudo, 'Joueur 1');

    final modes = await db.query('modes_jeu', orderBy: 'id_mode ASC');
    expect(modes.map((row) => row['code_mode']), <Object?>['CLASSIC', 'STORY']);

    await database.close();
  });
}
