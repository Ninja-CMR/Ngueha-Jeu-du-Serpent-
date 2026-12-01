import 'package:sqflite/sqflite.dart';

import '../../models/player.dart';

abstract interface class PlayerRepositoryInterface {
  Future<Player?> findFirstPlayer();
  Future<Player?> findPlayerById(int id);
  Future<Player> createLocalPlayer({String pseudo = 'Joueur 1'});
  Future<Player?> updatePlayerPseudo(int id, String pseudo);
}

class PlayerRepository implements PlayerRepositoryInterface {
  PlayerRepository(this._database);

  final Database _database;

  @override
  Future<Player?> findFirstPlayer() async {
    final rows = await _database.query(
      'users',
      orderBy: 'id_user ASC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Player.fromMap(rows.first);
  }

  @override
  Future<Player?> findPlayerById(int id) async {
    final rows = await _database.query(
      'users',
      where: 'id_user = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Player.fromMap(rows.first);
  }

  @override
  Future<Player> createLocalPlayer({String pseudo = 'Joueur 1'}) async {
    final id = await _database.insert('users', <String, Object?>{
      'pseudo': pseudo,
    });
    final rows = await _database.query(
      'users',
      where: 'id_user = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    if (rows.isEmpty) {
      throw StateError('Le joueur créé n’a pas pu être relu dans SQLite.');
    }
    return Player.fromMap(rows.first);
  }

  @override
  Future<Player?> updatePlayerPseudo(int id, String pseudo) async {
    final updated = await _database.update(
      'users',
      <String, Object?>{'pseudo': pseudo},
      where: 'id_user = ?',
      whereArgs: <Object?>[id],
    );
    if (updated == 0) return null;
    return findPlayerById(id);
  }
}
