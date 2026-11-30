import 'dart:async';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import 'database_schema.dart';

class AppDatabase {
  AppDatabase({
    DatabaseFactory? databaseFactory,
    String databaseName = 'ngeha.db',
    String? databasePathOverride,
  }) : _databaseFactory = databaseFactory,
       _databaseName = databaseName,
       _databasePathOverride = databasePathOverride;

  final DatabaseFactory? _databaseFactory;
  final String _databaseName;
  final String? _databasePathOverride;
  Database? _database;
  Future<Database>? _openingDatabase;

  Future<Database> get database => _openingDatabase ??= _openDatabase();

  Future<Database> _openDatabase() async {
    try {
      final factory = _databaseFactory ?? databaseFactory;
      String databasePath;

      if (_databasePathOverride != null) {
        databasePath = _databasePathOverride;
      } else if (_databaseFactory == null) {
        final documents = await getApplicationDocumentsDirectory();
        databasePath = path.join(documents.path, _databaseName);
      } else {
        databasePath = _databaseName;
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
          onOpen: (db) async {
            await _initializeReferenceData(db);
          },
          onUpgrade: (db, oldVersion, newVersion) async {
            await DatabaseSchema.runMigrations(db, oldVersion, newVersion);
          },
        ),
      );

      return _database!;
    } catch (_) {
      _openingDatabase = null;
      rethrow;
    }
  }

  Future<void> close() async {
    final database = _database;
    _database = null;
    _openingDatabase = null;
    await database?.close();
  }

  Future<void> _createSchema(Database db) async {
    for (final statement in DatabaseSchema.statements) {
      await db.execute(statement);
    }
    for (final statement in DatabaseSchema.indexStatements) {
      await db.execute(statement);
    }
    await db.execute(DatabaseSchema.partyModeUpdateTrigger);
    await _initializeReferenceData(db);
  }

  Future<void> _initializeReferenceData(Database db) async {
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
