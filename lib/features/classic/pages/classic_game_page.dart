import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../data/repositories/game_repository.dart';
import '../../../game/game_engine.dart';
import '../../../game/game_level_layout.dart';
import '../../../services/storage_service.dart';
import '../../shared/widgets/snake_board_painter.dart';

class ClassicGamePage extends StatefulWidget {
  const ClassicGamePage({super.key, required this.playerId});

  final int playerId;

  @override
  State<ClassicGamePage> createState() => _ClassicGamePageState();
}

class _ClassicGamePageState extends State<ClassicGamePage> {
  final GameEngine _engine = GameEngine(blockedCells: ngehaBoardObstacles);
  final StorageService _storage = StorageService();
  GameRepository? _repository;
  Timer? _gameTimer;
  Timer? _clockTimer;
  Future<void>? _pendingSave;
  Future<void>? _pendingPreparation;
  int? _partyId;
  String? _error;
  String? _saveError;
  bool _isPreparing = true;
  bool _isLeaving = false;
  bool _allowPop = false;
  int _elapsedSeconds = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_beginPreparation());
  }

  Future<void> _beginPreparation() {
    final preparation = _prepareGame();
    _pendingPreparation = preparation;
    return preparation;
  }

  Future<void> _prepareGame() async {
    setState(() {
      _isPreparing = true;
      _error = null;
    });
    try {
      final database = await _storage.openDatabase();
      final repository = GameRepository(database);
      final partyId = await repository.startClassicGame(widget.playerId);
      if (!mounted) return;
      _repository = repository;
      _partyId = partyId;
      _elapsedSeconds = 0;
      _saveError = null;
      _engine.reset();
      _engine.start();
      _gameTimer?.cancel();
      _clockTimer?.cancel();
      _startGameTimer();
      _clockTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted ||
            _engine.status == GameStatus.gameOver ||
            _engine.status == GameStatus.won) {
          timer.cancel();
          return;
        }
        if (_engine.status == GameStatus.running) {
          _elapsedSeconds++;
          setState(() {});
        }
      });
      setState(() => _isPreparing = false);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isPreparing = false;
        _error = 'La partie n’a pas pu être enregistrée : $error';
      });
    }
  }

  Future<void> _saveFinishedGame({bool abandoned = false}) {
    final pendingSave = _pendingSave;
    if (pendingSave != null) return pendingSave;
    if (_partyId == null || _repository == null) return Future<void>.value();

    final operation = _persistFinishedGame(abandoned: abandoned);
    _pendingSave = operation;
    return operation.whenComplete(() => _pendingSave = null);
  }

  Future<void> _persistFinishedGame({required bool abandoned}) async {
    try {
      await _repository!.finishClassicGame(
        partyId: _partyId!,
        score: _engine.score,
        foodCollected: _engine.foodCollected,
        durationSeconds: _elapsedSeconds,
        abandoned: abandoned,
      );
      if (mounted) setState(() => _saveError = null);
    } catch (error) {
      if (mounted) setState(() => _saveError = 'Sauvegarde impossible : $error');
    }
  }

  Future<void> _leaveGame() async {
    if (_isLeaving) return;
    _isLeaving = true;
    _gameTimer?.cancel();
    _clockTimer?.cancel();
    await _pendingPreparation;
    if (!mounted) return;
    _gameTimer?.cancel();
    _clockTimer?.cancel();
    if (_engine.status == GameStatus.running ||
        _engine.status == GameStatus.paused) {
      await _saveFinishedGame(abandoned: true);
    } else {
      await _pendingSave;
    }
    if (!mounted) return;
    setState(() => _allowPop = true);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    context.pop();
  }

  Future<void> _restartGame() async {
    if (_engine.status == GameStatus.running ||
        _engine.status == GameStatus.paused) {
      await _saveFinishedGame(abandoned: true);
    } else {
      await _pendingSave;
    }
    if (!mounted) return;
    await _beginPreparation();
  }

  void _togglePause() {
    if (_engine.status == GameStatus.running) {
      _engine.pause();
      _gameTimer?.cancel();
    } else if (_engine.status == GameStatus.paused) {
      _engine.resume();
      _startGameTimer();
    }
    setState(() {});
  }

  void _startGameTimer() {
    _gameTimer?.cancel();
    _gameTimer = Timer.periodic(const Duration(milliseconds: 175), (_) {
      if (!mounted || _engine.status != GameStatus.running) return;
      _engine.advance();
      if (_engine.status != GameStatus.running) {
        _gameTimer?.cancel();
        _clockTimer?.cancel();
        _saveFinishedGame();
      }
      setState(() {});
    });
  }

  void _changeDirection(Direction direction) {
    if (_engine.changeDirection(direction)) setState(() {});
  }

  void _onSwipe(DragEndDetails details) {
    final velocity = details.velocity.pixelsPerSecond;
    if (velocity.distance < 80) return;
    if (velocity.dx.abs() > velocity.dy.abs()) {
      _changeDirection(velocity.dx > 0 ? Direction.right : Direction.left);
    } else {
      _changeDirection(velocity.dy > 0 ? Direction.down : Direction.up);
    }
  }

  Widget _hotspot(Size size, Rect bounds, String label, VoidCallback onTap) {
    return Positioned(
      left: bounds.left * size.width,
      top: bounds.top * size.height,
      width: bounds.width * size.width,
      height: bounds.height * size.height,
      child: Semantics(
        label: label,
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: const SizedBox.expand(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    _clockTimer?.cancel();
    unawaited(_storage.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: _allowPop,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _leaveGame();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF2E7E35),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final size = Size(constraints.maxWidth, constraints.maxHeight);
            return Stack(
              fit: StackFit.expand,
              children: <Widget>[
                Image.asset(
                  'assets/images/maquettes/page-06.png',
                  fit: BoxFit.fill,
                ),
                if (!_isPreparing && _error == null) ...<Widget>[
                  Positioned(
                    left: size.width * 0.083,
                    top: size.height * 0.294,
                    width: size.width * 0.834,
                    height: size.height * 0.47,
                    child: GestureDetector(
                      onPanEnd: _onSwipe,
                      child: CustomPaint(
                        painter: SnakeBoardPainter(
                          columns: _engine.columns,
                          rows: _engine.rows,
                          snake: _engine.snake,
                          food: _engine.food,
                          direction: _engine.direction,
                          obstacles: _engine.blockedCells,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: size.width * 0.025,
                    top: size.height * 0.02,
                    width: size.width * 0.55,
                    height: size.height * 0.087,
                    child: _HudCard(
                      icon: Icons.bolt_rounded,
                      title: 'Ngeha',
                      detail: 'CLASSIQUE  •  ${_engine.foodCollected} FRUITS',
                    ),
                  ),
                  Positioned(
                    left: size.width * 0.604,
                    top: size.height * 0.022,
                    width: size.width * 0.26,
                    height: size.height * 0.047,
                    child: _HudCard(
                      icon: Icons.star_rounded,
                      title: _engine.score.toString(),
                      compact: true,
                    ),
                  ),
                  Positioned(
                    left: size.width * 0.604,
                    top: size.height * 0.069,
                    width: size.width * 0.26,
                    height: size.height * 0.047,
                    child: _HudCard(
                      icon: Icons.timer_rounded,
                      title: _formatDuration(_elapsedSeconds),
                      compact: true,
                    ),
                  ),
                  _hotspot(
                    size,
                    const Rect.fromLTRB(0.86, 0.02, 0.98, 0.08),
                    'Mettre en pause',
                    _togglePause,
                  ),
                  _hotspot(
                    size,
                    const Rect.fromLTRB(0.43, 0.79, 0.57, 0.86),
                    'Aller vers le haut',
                    () => _changeDirection(Direction.up),
                  ),
                  _hotspot(
                    size,
                    const Rect.fromLTRB(0.32, 0.86, 0.44, 0.93),
                    'Aller vers la gauche',
                    () => _changeDirection(Direction.left),
                  ),
                  _hotspot(
                    size,
                    const Rect.fromLTRB(0.56, 0.86, 0.68, 0.93),
                    'Aller vers la droite',
                    () => _changeDirection(Direction.right),
                  ),
                  _hotspot(
                    size,
                    const Rect.fromLTRB(0.43, 0.93, 0.57, 1),
                    'Aller vers le bas',
                    () => _changeDirection(Direction.down),
                  ),
                ],
                if (_engine.status == GameStatus.paused)
                  _PauseOverlay(
                    size: size,
                    onResume: _togglePause,
                    onRestart: _restartGame,
                    onReturn: _leaveGame,
                  ),
                if (_engine.status == GameStatus.gameOver ||
                    _engine.status == GameStatus.won)
                  _GameOverlay(
                    status: _engine.status,
                    score: _engine.score,
                    saveError: _saveError,
                    onResume: _togglePause,
                    onRestart: _restartGame,
                    onRetrySave: _saveFinishedGame,
                  ),
                if (_isPreparing)
                  const ColoredBox(
                    color: Color(0x992E7E35),
                    child: Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  ),
                if (_error != null)
                  ColoredBox(
                    color: const Color(0xCC10241B),
                    child: _ErrorPanel(
                      message: _error!,
                      onRetry: _beginPreparation,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _formatDuration(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remainder = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$remainder';
  }
}

class _HudCard extends StatelessWidget {
  const _HudCard({
    required this.icon,
    required this.title,
    this.detail,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String? detail;
  final bool compact;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 10, vertical: 5),
    decoration: BoxDecoration(
      color: const Color(0xFF75451F),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFFFC744), width: 2),
      boxShadow: const <BoxShadow>[
        BoxShadow(color: Color(0xFF3B2517), offset: Offset(0, 3)),
      ],
    ),
    child: Row(
      children: <Widget>[
        Icon(icon, color: const Color(0xFFFFD04D), size: compact ? 19 : 27),
        SizedBox(width: compact ? 4 : 9),
        Expanded(
          child: compact
              ? FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if (detail != null)
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          detail!,
                          style: const TextStyle(
                            color: Color(0xFFFFE6A7),
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    ),
  );
}

class _PauseOverlay extends StatelessWidget {
  const _PauseOverlay({
    required this.size,
    required this.onResume,
    required this.onRestart,
    required this.onReturn,
  });

  final Size size;
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onReturn;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: <Widget>[
      Positioned.fill(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {},
          child: Image.asset(
            'assets/images/maquettes/page-07.png',
            fit: BoxFit.fill,
          ),
        ),
      ),
      _pauseButton(
        const Rect.fromLTRB(0.18, 0.42, 0.82, 0.50),
        'Continuer',
        onResume,
      ),
      _pauseButton(
        const Rect.fromLTRB(0.18, 0.515, 0.82, 0.585),
        'Recommencer',
        onRestart,
      ),
      _pauseButton(
        const Rect.fromLTRB(0.18, 0.60, 0.82, 0.67),
        'Retour au menu',
        onReturn,
      ),
    ],
  );

  Widget _pauseButton(Rect bounds, String label, VoidCallback onTap) =>
      Positioned(
        left: bounds.left * size.width,
        top: bounds.top * size.height,
        width: bounds.width * size.width,
        height: bounds.height * size.height,
        child: Semantics(
          label: label,
          button: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: const SizedBox.expand(),
          ),
        ),
      );
}

class _GameOverlay extends StatelessWidget {
  const _GameOverlay({
    required this.status,
    required this.score,
    required this.saveError,
    required this.onResume,
    required this.onRestart,
    required this.onRetrySave,
  });

  final GameStatus status;
  final int score;
  final String? saveError;
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onRetrySave;

  @override
  Widget build(BuildContext context) {
    final paused = status == GameStatus.paused;
    final won = status == GameStatus.won;
    return ColoredBox(
      color: const Color(0xCC2B1C12),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                paused
                    ? Icons.pause_circle_filled_rounded
                    : won
                    ? Icons.emoji_events_rounded
                    : Icons.sports_score_rounded,
                color: const Color(0xFFFFD66B),
                size: 54,
              ),
              const SizedBox(height: 8),
              Text(
                paused
                    ? 'PARTIE EN PAUSE'
                    : won
                    ? 'BRAVO !'
                    : 'PARTIE TERMINÉE',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFFFFE7A8),
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
              if (!paused) ...<Widget>[
                const SizedBox(height: 5),
                Text(
                  'Score : $score',
                  style: const TextStyle(color: Colors.white, fontSize: 17),
                ),
              ],
              if (saveError != null) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  saveError!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFFFFB8A7)),
                ),
                TextButton(
                  onPressed: onRetrySave,
                  child: const Text('Réessayer la sauvegarde'),
                ),
              ],
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: paused ? onResume : onRestart,
                icon: Icon(
                  paused
                      ? Icons.play_arrow_rounded
                      : Icons.replay_rounded,
                ),
                label: Text(paused ? 'Reprendre' : 'Rejouer'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFD39233),
                  foregroundColor: const Color(0xFF321F13),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(Icons.cloud_off_rounded, size: 54, color: Colors.brown),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton(onPressed: onRetry, child: const Text('Réessayer')),
        ],
      ),
    ),
  );
}

