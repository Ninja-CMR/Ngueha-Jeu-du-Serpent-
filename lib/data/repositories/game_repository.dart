import 'package:sqflite/sqflite.dart';

import '../../models/game_progress.dart';

class GameRepository {
  GameRepository(this._database);

  final Database _database;

  Future<int> startClassicGame(int playerId) async {
    final modeId = await _classicModeId();
    return _database.insert('parties', <String, Object?>{
      'id_user': playerId,
      'id_mode': modeId,
      'statut': 'EN_COURS',
    });
  }

  Future<GameProgress?> getClassicProgress(int playerId) async {
    final modeId = await _classicModeId();
    final rows = await _database.query(
      'progressions',
      where: 'id_user = ? AND id_mode = ?',
      whereArgs: <Object?>[playerId, modeId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return GameProgress.fromMap(rows.single);
  }

  Future<int> _classicModeId() async {
    final modes = await _database.query(
      'modes_jeu',
      columns: <String>['id_mode'],
      where: 'code_mode = ?',
      whereArgs: <Object?>['CLASSIC'],
      limit: 1,
    );
    if (modes.isEmpty) {
      throw StateError('Le mode classique est absent de la base de données.');
    }
    return modes.single['id_mode']! as int;
  }

  Future<void> finishClassicGame({
    required int partyId,
    required int score,
    required int foodCollected,
    required int durationSeconds,
    bool abandoned = false,
  }) async {
    if (score < 0 || foodCollected < 0 || durationSeconds < 0) {
      throw ArgumentError('Les statistiques d’une partie ne peuvent pas être négatives.');
    }

    await _database.transaction((transaction) async {
      final parties = await transaction.query(
        'parties',
        columns: <String>['id_user', 'id_mode', 'statut'],
        where: 'id_partie = ?',
        whereArgs: <Object?>[partyId],
        limit: 1,
      );
      if (parties.isEmpty || parties.single['statut'] != 'EN_COURS') {
        throw StateError('Cette partie est introuvable ou déjà terminée.');
      }

      final party = parties.single;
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

      if (!abandoned) {
        final progressions = await transaction.query(
          'progressions',
          columns: <String>['id_progression', 'meilleur_score', 'nombre_parties', 'total_score'],
          where: 'id_user = ? AND id_mode = ?',
          whereArgs: <Object?>[party['id_user'], party['id_mode']],
          limit: 1,
        );
        if (progressions.isEmpty) {
          await transaction.insert('progressions', <String, Object?>{
            'id_user': party['id_user'],
            'id_mode': party['id_mode'],
            'meilleur_score': score,
            'nombre_parties': 1,
            'total_score': score,
            'date_derniere_partie': finishedAt,
          });
        } else {
          final progression = progressions.single;
          await transaction.update(
            'progressions',
            <String, Object?>{
              'meilleur_score': (progression['meilleur_score']! as int) > score
                  ? progression['meilleur_score']
                  : score,
              'nombre_parties': (progression['nombre_parties']! as int) + 1,
              'total_score': (progression['total_score']! as int) + score,
              'date_derniere_partie': finishedAt,
            },
            where: 'id_progression = ?',
            whereArgs: <Object?>[progression['id_progression']],
          );
        }
      }
    });
  }
}
