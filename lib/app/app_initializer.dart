import 'package:sqflite/sqflite.dart';

import '../data/repositories/player_repository.dart';
import '../models/player.dart';
import '../services/player_service.dart';
import '../services/storage_service.dart';

class AppInitializer {
  AppInitializer({StorageService? storageService})
    : _storageService = storageService ?? StorageService();

  final StorageService _storageService;

  Future<AppStartupData> initialize() async {
    final Database database = await _storageService.openDatabase();
    final playerService = PlayerService(PlayerRepository(database));
    final Player player = await playerService.getOrCreateLocalPlayer();

    return AppStartupData(player: player, storageService: _storageService);
  }
}

class AppStartupData {
  const AppStartupData({required this.player, required this.storageService});

  final Player player;
  final StorageService storageService;
}
