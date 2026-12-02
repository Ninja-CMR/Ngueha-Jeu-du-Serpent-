import 'package:sqflite/sqflite.dart';

import '../../models/story_mission.dart';

class MissionRepository {
  MissionRepository(this._database);

  final Database _database;

  Future<List<StoryMissionProgress>> getCampaignProgress(int playerId) =>
      _database.transaction((transaction) async {
        await _ensureProgressRows(transaction, playerId);
        final rows = await transaction.rawQuery(
          '''
          SELECT m.id_mission, m.ordre_mission, pm.statut, pm.meilleur_score
          FROM missions AS m
          JOIN chapitres AS c ON c.id_chapitre = m.id_chapitre
          JOIN progressions_missions AS pm ON pm.id_mission = m.id_mission
          WHERE c.ordre_chapitre = 1 AND m.ordre_mission BETWEEN 1 AND 6
            AND pm.id_user = ?
          ORDER BY m.ordre_mission
          ''',
          <Object?>[playerId],
        );
        if (rows.length != StoryMissionDefinition.campaign.length) {
          throw StateError('La campagne NGEHA doit contenir six niveaux.');
        }
        return rows.map(StoryMissionProgress.fromMap).toList(growable: false);
      });

  Future<int> startMission({
    required int playerId,
    required int level,
  }) => _database.transaction((transaction) async {
    final mission = await _missionRow(transaction, level);
    await _ensureProgressRows(transaction, playerId);
    final progression = await transaction.query(
      'progressions_missions',
      columns: <String>['statut'],
      where: 'id_user = ? AND id_mission = ?',
      whereArgs: <Object?>[playerId, mission['id_mission']],
      limit: 1,
    );
    if (progression.isEmpty ||
        progression.single['statut'] == 'VERROUILLEE') {
      throw StateError('Terminez le niveau précédent pour continuer.');
    }

    return transaction.insert('parties', <String, Object?>{
      'id_user': playerId,
      'id_mode': await _storyModeId(transaction),
      'id_mission': mission['id_mission'],
      'statut': 'EN_COURS',
    });
  });

  Future<void> finishMission({
    required int partyId,
    required int score,
    required int foodCollected,
    required int durationSeconds,
    required bool completed,
    bool abandoned = false,
  }) async {
    if (score < 0 || foodCollected < 0 || durationSeconds < 0) {
      throw ArgumentError('Les statistiques d’une mission ne peuvent pas être négatives.');
    }

    await _database.transaction((transaction) async {
      final parties = await transaction.query(
        'parties',
        columns: <String>['id_user', 'id_mode', 'id_mission', 'statut'],
        where: 'id_partie = ?',
        whereArgs: <Object?>[partyId],
        limit: 1,
      );
      if (parties.isEmpty || parties.single['statut'] != 'EN_COURS') {
        throw StateError('Cette mission est introuvable ou déjà terminée.');
      }

      final party = parties.single;
      final storyModeId = await _storyModeId(transaction);
      if (party['id_mode'] != storyModeId || party['id_mission'] == null) {
        throw StateError('Cette partie n’est pas une mission du mode histoire.');
      }
      final missionRows = await transaction.query(
        'missions',
        columns: <String>[
          'id_chapitre',
          'ordre_mission',
          'objectif_nourriture',
        ],
        where: 'id_mission = ?',
        whereArgs: <Object?>[party['id_mission']],
        limit: 1,
      );
      if (missionRows.isEmpty) {
        throw StateError('La mission associée à cette partie n’existe plus.');
      }
      final mission = missionRows.single;
      if (completed &&
          (foodCollected < (mission['objectif_nourriture']! as int) ||
              durationSeconds > StoryMissionDefinition.timeLimitSeconds)) {
        throw StateError('Les conditions de réussite de la mission ne sont pas remplies.');
      }

      final finishedAt = DateTime.now().toIso8601String();
      await transaction.update(
        'parties',
        <String, Object?>{
          'score': score,
          'nourriture_collectee': foodCollected,
          'duree_secondes': durationSeconds,
          'statut': abandoned ? 'ABANDONNEE' : 'TERMINEE',
          'date_fin': finishedAt,
        },
        where: 'id_partie = ?',
        whereArgs: <Object?>[partyId],
      );
      if (abandoned) return;

      final progressionRows = await transaction.query(
        'progressions_missions',
        columns: <String>['statut', 'meilleur_score'],
        where: 'id_user = ? AND id_mission = ?',
        whereArgs: <Object?>[party['id_user'], party['id_mission']],
        limit: 1,
      );
      if (progressionRows.isEmpty) {
        throw StateError('La progression de cette mission n’existe pas.');
      }

      final progression = progressionRows.single;
      final bestScore = (progression['meilleur_score']! as int) > score
          ? progression['meilleur_score']! as int
          : score;
      await transaction.update(
        'progressions_missions',
        <String, Object?>{
          'meilleur_score': bestScore,
          if (completed) 'statut': 'TERMINEE',
          if (completed) 'date_validation': finishedAt,
        },
        where: 'id_user = ? AND id_mission = ?',
        whereArgs: <Object?>[party['id_user'], party['id_mission']],
      );
      if (!completed) return;

      final nextMissions = (mission['ordre_mission']! as int) < 6
          ? await transaction.query(
              'missions',
              columns: <String>['id_mission'],
              where: 'id_chapitre = ? AND ordre_mission = ?',
              whereArgs: <Object?>[
                mission['id_chapitre'],
                (mission['ordre_mission']! as int) + 1,
              ],
              limit: 1,
            )
          : <Map<String, Object?>>[];
      if (nextMissions.isNotEmpty) {
        await transaction.update(
          'progressions_missions',
          <String, Object?>{'statut': 'DEBLOQUEE'},
          where: 'id_user = ? AND id_mission = ? AND statut = ?',
          whereArgs: <Object?>[
            party['id_user'],
            nextMissions.single['id_mission'],
            'VERROUILLEE',
          ],
        );
      }
    });
  }

  Future<void> _ensureProgressRows(
    Transaction transaction,
    int playerId,
  ) async {
    final missions = await transaction.rawQuery(
      '''
      SELECT m.id_mission, m.ordre_mission
      FROM missions AS m
      JOIN chapitres AS c ON c.id_chapitre = m.id_chapitre
      WHERE c.ordre_chapitre = 1 AND m.ordre_mission BETWEEN 1 AND 6
      ORDER BY m.ordre_mission
      ''',
    );
    if (missions.length != StoryMissionDefinition.campaign.length) {
      throw StateError('La campagne NGEHA n’est pas initialisée.');
    }
    for (final mission in missions) {
      await transaction.insert(
        'progressions_missions',
        <String, Object?>{
          'id_user': playerId,
          'id_mission': mission['id_mission'],
          'statut': mission['ordre_mission'] == 1
              ? 'DEBLOQUEE'
              : 'VERROUILLEE',
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  Future<Map<String, Object?>> _missionRow(
    Transaction transaction,
    int level,
  ) async {
    StoryMissionDefinition.forLevel(level);
    final rows = await transaction.rawQuery(
      '''
      SELECT m.id_mission
      FROM missions AS m
      JOIN chapitres AS c ON c.id_chapitre = m.id_chapitre
      WHERE c.ordre_chapitre = 1 AND m.ordre_mission = ?
      LIMIT 1
      ''',
      <Object?>[level],
    );
    if (rows.isEmpty) {
      throw StateError('Le niveau $level n’existe pas dans la campagne.');
    }
    return rows.single;
  }

  Future<int> _storyModeId(Transaction transaction) async {
    final rows = await transaction.query(
      'modes_jeu',
      columns: <String>['id_mode'],
      where: 'code_mode = ?',
      whereArgs: const <Object?>['STORY'],
      limit: 1,
    );
    if (rows.isEmpty) {
      throw StateError('Le mode histoire est absent de la base de données.');
    }
    return rows.single['id_mode']! as int;
  }
}
