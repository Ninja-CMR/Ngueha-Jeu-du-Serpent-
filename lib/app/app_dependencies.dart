import '../data/repositories/player_repository.dart';
import '../models/player.dart';
import '../services/player_service.dart';
import '../services/storage_service.dart';

abstract interface class AppDependencies {
  Future<void> initializeDatabase();
  Future<Player> loadLocalPlayer();
  Future<void> close();
}

class ProductionAppDependencies implements AppDependencies {
  ProductionAppDependencies({StorageService? storageService})
    : _storageService = storageService ?? StorageService();

  final StorageService _storageService;

  @override
  Future<void> initializeDatabase() async {
    await _storageService.openDatabase();
  }

  @override
  Future<Player> loadLocalPlayer() async {
    final database = await _storageService.openDatabase();
    final service = PlayerService(PlayerRepository(database));
    return service.getOrCreateLocalPlayer();
  }

  @override
  Future<void> close() => _storageService.close();
}
