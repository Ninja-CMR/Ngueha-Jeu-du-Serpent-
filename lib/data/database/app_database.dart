import 'dart:async';
import 'dart:convert';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import 'database_schema.dart';
import '../../models/story_mission.dart';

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
    await db.insert(
      'chapitres',
      <String, Object?>{
        'titre': 'Le voyage de Ngeha',
        'description': 'Six niveaux pour retrouver son âme sœur.',
        'ordre_chapitre': 1,
        'seuil_puissance_boss': 20,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    final chapters = await db.query(
      'chapitres',
      columns: <String>['id_chapitre'],
      where: 'ordre_chapitre = ?',
      whereArgs: const <Object?>[1],
      limit: 1,
    );
    if (chapters.isEmpty) {
      throw StateError('Le chapitre de la campagne NGEHA n’a pas été créé.');
    }

    final chapterId = chapters.single['id_chapitre']! as int;
    await db.update(
      'chapitres',
      <String, Object?>{
        'titre': 'Le voyage de Ngeha',
        'description': 'Six niveaux pour retrouver son âme sœur.',
        'seuil_puissance_boss': 20,
      },
      where: 'id_chapitre = ?',
      whereArgs: <Object?>[chapterId],
    );
    for (final mission in StoryMissionDefinition.campaign) {
      final values = <String, Object?>{
        'id_chapitre': chapterId,
        'titre': mission.title,
        'description': mission.description,
        'ordre_mission': mission.level,
        'objectif_nourriture': mission.foodTarget,
        'temps_reference_secondes': StoryMissionDefinition.timeLimitSeconds,
        'configuration_json': jsonEncode(<String, Object?>{
          'bonusWindowSeconds': StoryMissionDefinition.bonusWindowSeconds,
          'bonusApples': StoryMissionDefinition.bonusApples,
          'boss': mission.isBoss,
        }),
      };
      final existing = await db.query(
        'missions',
        columns: <String>['id_mission'],
        where: 'id_chapitre = ? AND ordre_mission = ?',
        whereArgs: <Object?>[chapterId, mission.level],
        limit: 1,
      );
      if (existing.isEmpty) {
        await db.insert('missions', values);
      } else {
        await db.update(
          'missions',
          values,
          where: 'id_mission = ?',
          whereArgs: <Object?>[existing.single['id_mission']],
        );
      }
    }
  }
}
