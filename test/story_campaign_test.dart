import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ngeha/data/database/app_database.dart';
import 'package:ngeha/data/repositories/mission_repository.dart';
import 'package:ngeha/models/story_mission.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late Directory tempDirectory;
  late AppDatabase appDatabase;
  late Database database;
  late MissionRepository repository;
  late int playerId;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'ngeha_story_test_',
    );
    appDatabase = AppDatabase(
      databaseFactory: databaseFactoryFfi,
      databaseName: 'ngeha.db',
      databasePathOverride: path.join(tempDirectory.path, 'ngeha.db'),
    );
    database = await appDatabase.database;
    playerId = await database.insert('users', <String, Object?>{
      'pseudo': 'Test',
    });
    repository = MissionRepository(database);
  });

  tearDown(() async {
    await appDatabase.close();
    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  test('initialise les six niveaux et déverrouille seulement le premier', () async {
    final progress = await repository.getCampaignProgress(playerId);

    expect(
      progress.map((mission) => mission.definition.foodTarget),
      <int>[15, 38, 16, 20, 25, 20],
    );
    expect(progress.map((mission) => mission.isUnlocked), <bool>[
      true,
      false,
      false,
      false,
      false,
      false,
    ]);

    final rows = await database.query('missions', orderBy: 'ordre_mission');
    expect(rows, hasLength(6));
    expect(
      rows.map((row) => row['temps_reference_secondes']),
      everyElement(480),
    );
  });

  test('un niveau échoué reste rejouable et ne débloque pas la suite', () async {
    final partyId = await repository.startMission(
      playerId: playerId,
      level: 1,
    );
    await repository.finishMission(
      partyId: partyId,
      score: 500,
      foodCollected: 5,
      durationSeconds: 80,
      completed: false,
    );

    final progress = await repository.getCampaignProgress(playerId);
    expect(progress[0].status, 'DEBLOQUEE');
    expect(progress[0].bestScore, 500);
    expect(progress[1].status, 'VERROUILLEE');
    await expectLater(
      repository.startMission(playerId: playerId, level: 2),
      throwsA(isA<StateError>()),
    );
  });

  test('refuse de débloquer la suite avant l’objectif de pommes', () async {
    final partyId = await repository.startMission(
      playerId: playerId,
      level: 1,
    );

    await expectLater(
      repository.finishMission(
        partyId: partyId,
        score: 400,
        foodCollected: 4,
        durationSeconds: 30,
        completed: true,
      ),
      throwsA(isA<StateError>()),
    );

    final progress = await repository.getCampaignProgress(playerId);
    expect(progress[0].status, 'DEBLOQUEE');
    expect(progress[1].status, 'VERROUILLEE');
  });

  test('la victoire débloque le niveau suivant et garde le record par mission', () async {
    final firstAttempt = await repository.startMission(
      playerId: playerId,
      level: 1,
    );
    await repository.finishMission(
      partyId: firstAttempt,
      score: 1500,
      foodCollected: 15,
      durationSeconds: 100,
      completed: true,
    );

    final nextAttempt = await repository.startMission(
      playerId: playerId,
      level: 2,
    );
    await repository.finishMission(
      partyId: nextAttempt,
      score: 400,
      foodCollected: 4,
      durationSeconds: 90,
      completed: false,
    );

    final retry = await repository.startMission(playerId: playerId, level: 1);
    await repository.finishMission(
      partyId: retry,
      score: 800,
      foodCollected: 15,
      durationSeconds: 220,
      completed: true,
    );

    final progress = await repository.getCampaignProgress(playerId);
    expect(progress[0].status, 'TERMINEE');
    expect(progress[0].bestScore, 1500);
    expect(progress[1].status, 'DEBLOQUEE');
    expect(progress[1].bestScore, 400);
    expect(progress[2].status, 'VERROUILLEE');

    final parties = await database.query(
      'parties',
      orderBy: 'id_partie',
    );
    expect(parties, hasLength(3));
    expect(parties.first['id_mission'], isNotNull);
  });

  test('accorde cinq pommes uniquement avant deux minutes', () {
    final mission = StoryMissionDefinition.forLevel(6);

    expect(mission.bonusForElapsedSeconds(119), 5);
    expect(mission.bonusForElapsedSeconds(120), 0);
    expect(mission.isBoss, isTrue);
  });
}
