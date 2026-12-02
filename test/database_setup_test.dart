import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ngeha/data/database/app_database.dart';
import 'package:ngeha/data/database/database_schema.dart';
import 'package:ngeha/data/repositories/game_repository.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late Directory tempDirectory;
  late AppDatabase appDatabase;
  late Database database;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'ngeha_database_test_',
    );
    appDatabase = AppDatabase(
      databaseFactory: databaseFactoryFfi,
      databaseName: 'ngeha.db',
      databasePathOverride: path.join(tempDirectory.path, 'ngeha.db'),
    );
    database = await appDatabase.database;
  });

  tearDown(() async {
    await appDatabase.close();
    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  test('ouvre une base temporaire', () {
    expect(database.isOpen, isTrue);
  });

  test('créée les sept tables validées', () async {
    final rows = await database.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
    );
    final tables = rows.map((row) => row['name'] as String).toSet();
    expect(
      tables,
      containsAll(<String>{
        'users',
        'modes_jeu',
        'parties',
        'progressions',
        'chapitres',
        'missions',
        'progressions_missions',
      }),
    );
  });

  test('conserve les clés, contraintes et index essentiels', () async {
    final partyColumns = await database.rawQuery('PRAGMA table_info(parties)');
    expect(
      partyColumns.any((row) => row['name'] == 'id_partie' && row['pk'] == 1),
      isTrue,
    );

    final partyForeignKeys = await database.rawQuery(
      'PRAGMA foreign_key_list(parties)',
    );
    expect(partyForeignKeys, hasLength(3));

    final missionForeignKeys = await database.rawQuery(
      'PRAGMA foreign_key_list(missions)',
    );
    expect(missionForeignKeys.single['table'], 'chapitres');

    final indexes = await database.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'index' AND name LIKE 'idx_%'",
    );
    expect(indexes.map((row) => row['name']), contains('idx_parties_user'));
  });

  test('active les clés étrangères', () async {
    final pragma = await database.rawQuery('PRAGMA foreign_keys');
    expect(pragma.single['foreign_keys'], 1);

    await expectLater(
      database.insert('parties', <String, Object?>{
        'id_user': 999999,
        'id_mode': 1,
        'score': 0,
      }),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('initialise Classic et Story sans doublons', () async {
    final modes = await database.query('modes_jeu', orderBy: 'id_mode ASC');
    expect(modes.map((row) => row['code_mode']).toList(), <Object?>[
      'CLASSIC',
      'STORY',
    ]);

    await appDatabase.close();
    appDatabase = AppDatabase(
      databaseFactory: databaseFactoryFfi,
      databaseName: 'ngeha.db',
      databasePathOverride: path.join(tempDirectory.path, 'ngeha.db'),
    );
    database = await appDatabase.database;

    expect(await database.query('modes_jeu'), hasLength(2));
    expect(await database.query('chapitres'), hasLength(1));
    expect(await database.query('missions'), hasLength(6));
  });

  test('définit la version initiale du schéma', () async {
    final pragma = await database.rawQuery('PRAGMA user_version');
    expect(pragma.single['user_version'], DatabaseSchema.currentVersion);
  });

  test('enregistre une partie terminée et actualise la progression classique', () async {
    final playerId = await database.insert('users', <String, Object?>{
      'pseudo': 'Test',
    });
    final repository = GameRepository(database);
    final partyId = await repository.startClassicGame(playerId);

    await repository.finishClassicGame(
      partyId: partyId,
      score: 40,
      foodCollected: 4,
      durationSeconds: 37,
    );

    final party = (await database.query(
      'parties',
      where: 'id_partie = ?',
      whereArgs: <Object?>[partyId],
    )).single;
    expect(party['statut'], 'TERMINEE');
    expect(party['score'], 40);
    expect(party['nourriture_collectee'], 4);

    final progression = (await database.query('progressions')).single;
    expect(progression['meilleur_score'], 40);
    expect(progression['nombre_parties'], 1);
    expect(progression['total_score'], 40);
    expect(await repository.getClassicProgress(playerId), isNotNull);
  });

  test('une partie abandonnée ne compte pas comme progression', () async {
    final playerId = await database.insert('users', <String, Object?>{
      'pseudo': 'Test',
    });
    final repository = GameRepository(database);
    final partyId = await repository.startClassicGame(playerId);

    await repository.finishClassicGame(
      partyId: partyId,
      score: 20,
      foodCollected: 2,
      durationSeconds: 15,
      abandoned: true,
    );

    final party = (await database.query(
      'parties',
      where: 'id_partie = ?',
      whereArgs: <Object?>[partyId],
    )).single;
    expect(party['statut'], 'ABANDONNEE');
    expect(await database.query('progressions'), isEmpty);
  });

  test('conserve le record et cumule les parties classiques', () async {
    final playerId = await database.insert('users', <String, Object?>{
      'pseudo': 'Test',
    });
    final repository = GameRepository(database);

    for (final score in <int>[50, 20]) {
      final partyId = await repository.startClassicGame(playerId);
      await repository.finishClassicGame(
        partyId: partyId,
        score: score,
        foodCollected: score ~/ 10,
        durationSeconds: 30,
      );
    }

    final progression = (await database.query('progressions')).single;
    expect(progression['meilleur_score'], 50);
    expect(progression['nombre_parties'], 2);
    expect(progression['total_score'], 70);
  });
}
