import 'dart:async';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import 'database_schema.dart';

class AppDatabase {
  AppDatabase({DatabaseFactory? databaseFactory})
    : _databaseFactory = databaseFactory;

  final DatabaseFactory? _databaseFactory;
  Database? _database;

  Future<Database> get database async {
    final current = _database;
    if (current != null) return current;

    final factory = _databaseFactory ?? databaseFactory;
    String databasePath;

    if (_databaseFactory == null) {
      final documents = await getApplicationDocumentsDirectory();
      databasePath = path.join(documents.path, 'ngeha.db');
    } else {
      databasePath = 'ngeha.db';
    }

    _database = await factory.openDatabase(
      databasePath,
      options: OpenDatabaseOptions(
        version: DatabaseSchema.currentVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, version) async {
          await _createSchema(db);
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          // Les migrations futures seront placées dans migrations/.
        },
      ),
    );

    return _database!;
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }

  Future<void> _createSchema(Database db) async {
    for (final statement in DatabaseSchema.statements) {
      await db.execute(statement);
    }
    for (final statement in DatabaseSchema.indexStatements) {
      await db.execute(statement);
    }
    await db.execute(DatabaseSchema.partyModeTrigger);

    await db.rawInsert(
      "INSERT OR IGNORE INTO modes_jeu(code_mode, nom_mode, description) "
      "VALUES (?, ?, ?)",
      <Object?>['CLASSIC', 'Mode classique', 'Mode de jeu Snake classique.'],
    );
    await db.rawInsert(
      "INSERT OR IGNORE INTO modes_jeu(code_mode, nom_mode, description) "
      "VALUES (?, ?, ?)",
      <Object?>[
        'STORY',
        'Mode histoire',
        'Mode narratif composé de chapitres et missions.',
      ],
    );
  }
}
