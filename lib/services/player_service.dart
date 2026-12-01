import '../data/repositories/player_repository.dart';
import '../models/player.dart';

enum PlayerServiceStatus {
  uninitialized,
  loading,
  loaded,
  creating,
  updating,
  error,
}

class PlayerService {
  PlayerService(this._repository);

  static const String defaultPseudo = 'Joueur 1';

  final PlayerRepositoryInterface _repository;
  Player? _activePlayer;
  PlayerServiceStatus _status = PlayerServiceStatus.uninitialized;
  Future<Player>? _gettingOrCreating;

  PlayerServiceStatus get status => _status;
  Player? get activePlayer => _activePlayer;

  Future<Player> getOrCreateLocalPlayer() {
    if (_gettingOrCreating != null) return _gettingOrCreating!;

    final operation = _getOrCreateLocalPlayer();
    _gettingOrCreating = operation;
    operation.then<void>(
      (_) {
        _gettingOrCreating = null;
      },
      onError: (Object error, StackTrace stackTrace) {
        _gettingOrCreating = null;
      },
    );
    return operation;
  }

  Future<Player> _getOrCreateLocalPlayer() async {
    _status = _activePlayer == null
        ? PlayerServiceStatus.loading
        : PlayerServiceStatus.loaded;

    try {
      final existing = _activePlayer ?? await _repository.findFirstPlayer();
      if (existing != null) {
        _activePlayer = existing;
        _status = PlayerServiceStatus.loaded;
        return existing;
      }

      _status = PlayerServiceStatus.creating;
      final created = await _repository.createLocalPlayer(
        pseudo: defaultPseudo,
      );
      _activePlayer = created;
      _status = PlayerServiceStatus.loaded;
      return created;
    } catch (_) {
      _status = PlayerServiceStatus.error;
      rethrow;
    }
  }

  Future<Player?> getCurrentPlayer() async {
    if (_activePlayer != null) return _activePlayer;
    final player = await _repository.findFirstPlayer();
    _activePlayer = player;
    _status = player == null
        ? PlayerServiceStatus.uninitialized
        : PlayerServiceStatus.loaded;
    return player;
  }

  Future<Player?> getPlayerById(int id) async {
    if (id <= 0) return null;
    return _repository.findPlayerById(id);
  }

  Future<Player> updatePseudo(String pseudo) async {
    final normalized = pseudo.trim();
    if (normalized.isEmpty) {
      throw ArgumentError.value(
        pseudo,
        'pseudo',
        'Le pseudo ne peut pas être vide.',
      );
    }

    final active = _activePlayer;
    if (active == null) {
      throw StateError(
        'Aucun joueur actif. Chargez le joueur avant sa modification.',
      );
    }

    _status = PlayerServiceStatus.updating;
    try {
      final updated = await _repository.updatePlayerPseudo(
        active.id,
        normalized,
      );
      if (updated == null) {
        throw StateError('Le joueur actif n’existe plus dans le stockage.');
      }
      _activePlayer = updated;
      _status = PlayerServiceStatus.loaded;
      return updated;
    } catch (_) {
      _status = PlayerServiceStatus.error;
      rethrow;
    }
  }
}
