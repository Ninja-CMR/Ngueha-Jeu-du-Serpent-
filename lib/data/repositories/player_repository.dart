import 'package:sqflite/sqflite.dart';

import '../../models/player.dart';

class PlayerRepository {
  PlayerRepository(this._database);

  final Database _database;

  Future<Player?> findFirstPlayer() async {
    final rows = await _database.query(
      'users',
      orderBy: 'id_user ASC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Player.fromMap(rows.first);
  }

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
    return Player.fromMap(rows.first);
  }
}
