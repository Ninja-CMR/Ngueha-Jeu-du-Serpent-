import '../data/repositories/player_repository.dart';
import '../models/player.dart';

class PlayerService {
  PlayerService(this._repository);

  final PlayerRepository _repository;

  Future<Player> getOrCreateLocalPlayer() async {
    final existingPlayer = await _repository.findFirstPlayer();
    if (existingPlayer != null) return existingPlayer;
    return _repository.createLocalPlayer();
  }
}
