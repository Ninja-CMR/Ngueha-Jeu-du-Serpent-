import 'package:sqflite/sqflite.dart';

import '../data/database/app_database.dart';

class StorageService {
  StorageService([AppDatabase? appDatabase])
    : appDatabase = appDatabase ?? AppDatabase();

  final AppDatabase appDatabase;

  Future<Database> openDatabase() => appDatabase.database;

  Future<void> close() => appDatabase.close();
}
