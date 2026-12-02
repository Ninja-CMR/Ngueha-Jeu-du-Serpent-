import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../data/repositories/mission_repository.dart';
import '../../../game/game_engine.dart';
import '../../../game/game_level_layout.dart';
import '../../../models/story_mission.dart';
import '../../../services/storage_service.dart';
import '../../shared/widgets/snake_board_painter.dart';

class StoryMissionPage extends StatefulWidget {
  const StoryMissionPage({
    super.key,
    required this.playerId,
    required this.level,
  });

  final int playerId;
  final int level;

  @override
  State<StoryMissionPage> createState() => _StoryMissionPageState();
}

class _StoryMissionPageState extends State<StoryMissionPage> {
  late final StoryMissionDefinition _mission =
      StoryMissionDefinition.forLevel(widget.level);
  late final GameEngine _engine = GameEngine(
    blockedCells: ngehaBoardObstacles,
    targetFoodCount: _mission.foodTarget,
    pointsPerFood: 100,
  );
  final StorageService _storage = StorageService();
  MissionRepository? _repository;
  Timer? _movementTimer;
  Timer? _countdownTimer;
  Future<void>? _pendingPreparation;
  Future<void>? _pendingSave;
  int? _partyId;
  int _remainingSeconds = StoryMissionDefinition.timeLimitSeconds;
  int _elapsedSeconds = 0;
  GridPoint? _bossPosition;
  int _bossTargetIndex = 1;
  int _bossMoves = 0;
  bool _paused = false;
  bool _failed = false;
  bool _isPreparing = true;
  bool _isFinishing = false;
  bool _isFinished = false;
  bool _isLeaving = false;
  String? _error;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    _pendingPreparation = _prepareGame();
  }

  Future<void> _beginPreparation() {
    if (mounted) {
      setState(() {
        _isPreparing = true;
        _error = null;
        _saveError = null;
      });
    }
    final preparation = _prepareGame();
    _pendingPreparation = preparation;
    return preparation;
  }

  Future<void> _prepareGame() async {
    try {
      final database = await _storage.openDatabase();
      final repository = MissionRepository(database);
      final partyId = await repository.startMission(
        playerId: widget.playerId,
        level: _mission.level,
      );
      if (!mounted) return;

      _repository = repository;
      _partyId = partyId;
      _remainingSeconds = StoryMissionDefinition.timeLimitSeconds;
      _elapsedSeconds = 0;
      _bossPosition = _mission.isBoss ? ngehaBossPatrol.first : null;
      _bossTargetIndex = 1;
      _bossMoves = 0;
      _paused = false;
      _failed = false;
      _isFinishing = false;
      _isFinished = false;
      _saveError = null;
      _engine.reset();
      _updateBossPosition();
      _engine.start();
      _startTimers();
      setState(() => _isPreparing = false);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isPreparing = false;
        _error = 'Le niveau n’a pas pu être enregistré : $error';
      });
    }
  }

  void _startTimers() {
    _movementTimer?.cancel();
    _countdownTimer?.cancel();
    _movementTimer = Timer.periodic(const Duration(milliseconds: 180), (_) {
      if (!mounted || _paused || _failed || _isFinishing) return;
      _engine.advance();
      if (_engine.status == GameStatus.won) {
        _stopTimers();
        unawaited(_persistOutcome(completed: true));
        setState(() {});
        return;
      }
      if (_engine.status == GameStatus.gameOver) {
        _failMission();
        return;
      }
      if (_mission.isBoss && ++_bossMoves % 3 == 0) {
        _moveBoss();
        if (_engine.status == GameStatus.gameOver) {
          _failMission();
          return;
        }
      }
      setState(() {});
    });
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _paused || _failed || _isFinishing) return;
      if (_remainingSeconds <= 1) {
        _remainingSeconds = 0;
        _elapsedSeconds = StoryMissionDefinition.timeLimitSeconds;
        _failMission();
        return;
      }
      setState(() {
        _remainingSeconds--;
        _elapsedSeconds++;
      });
    });
  }

  void _updateBossPosition() {
    if (_mission.isBoss) {
      _engine.setDynamicBlockedCells(
        ngehaBossCellsAt(_bossPosition!),
      );
    } else {
      _engine.setDynamicBlockedCells(const <GridPoint>[]);
    }
  }

  void _moveBoss() {
    final current = _bossPosition!;
    final target = ngehaBossPatrol[_bossTargetIndex];
    final next = current.x != target.x
        ? GridPoint(
            current.x + (target.x > current.x ? 1 : -1),
            current.y,
          )
        : GridPoint(
            current.x,
            current.y + (target.y > current.y ? 1 : -1),
          );
    _bossPosition = next;
    if (next == target) {
      _bossTargetIndex = (_bossTargetIndex + 1) % ngehaBossPatrol.length;
    }
    _updateBossPosition();
  }

  void _failMission() {
    if (_failed || _isFinished) return;
    _stopTimers();
    setState(() => _failed = true);
    unawaited(_persistOutcome(completed: false));
  }

  Future<void> _persistOutcome({
    required bool completed,
    bool abandoned = false,
  }) {
    final pendingSave = _pendingSave;
    if (pendingSave != null) return pendingSave;
    if (_partyId == null || _repository == null || _isFinished) {
      return Future<void>.value();
    }

    final operation = _finishOutcome(
      completed: completed,
      abandoned: abandoned,
    );
    _pendingSave = operation;
    return operation.whenComplete(() => _pendingSave = null);
  }

  Future<void> _finishOutcome({
    required bool completed,
    required bool abandoned,
  }) async {
    _isFinishing = true;
    try {
      final bonusApples = completed
          ? _mission.bonusForElapsedSeconds(_elapsedSeconds)
          : 0;
      await _repository!.finishMission(
        partyId: _partyId!,
        score: _engine.score + bonusApples * _engine.pointsPerFood,
        foodCollected: _engine.foodCollected,
        durationSeconds: _elapsedSeconds,
        completed: completed,
        abandoned: abandoned,
      );
      _isFinished = true;
      _saveError = null;
      if (completed && mounted) {
        final score = _engine.score + bonusApples * _engine.pointsPerFood;
        context.go(
          '/story/complete/${_mission.level}'
          '?score=$score&foods=${_engine.foodCollected}&bonus=$bonusApples',
        );
      }
    } catch (error) {
      _saveError = 'Sauvegarde impossible : $error';
    } finally {
      _isFinishing = false;
      if (mounted) setState(() {});
    }
  }

  Future<void> _leaveGame() async {
    if (_isLeaving) return;
    _isLeaving = true;
    _stopTimers();
    await _pendingPreparation;
    await _pendingSave;
    if (!mounted) return;
    if (_partyId != null && !_isFinished) {
      await _persistOutcome(completed: false, abandoned: true);
    }
    if (!mounted) return;
    if (_saveError != null) {
      _isLeaving = false;
      setState(() {});
      return;
    }
    context.go('/story/map');
  }

  Future<void> _restartMission() async {
    _stopTimers();
    await _pendingSave;
    if (_partyId != null && !_isFinished) {
      await _persistOutcome(completed: false, abandoned: true);
    }
    if (!mounted || _saveError != null) return;
    await _beginPreparation();
  }

  void _pauseMission() {
    if (_paused || _failed || _isFinishing) return;
    _paused = true;
    _engine.pause();
    _stopTimers();
    setState(() {});
  }

  void _resumeMission() {
    if (!_paused || _isFinishing) return;
    _paused = false;
    _engine.resume();
    _startTimers();
    setState(() {});
  }

  void _stopTimers() {
    _movementTimer?.cancel();
    _countdownTimer?.cancel();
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

  Future<void> _closeAfterDisposal() async {
    try {
      final preparation = _pendingPreparation;
      if (preparation != null) await preparation;
      final pendingSave = _pendingSave;
      if (pendingSave != null) await pendingSave;
      if (_partyId != null && !_isFinished && _repository != null) {
        await _repository!.finishMission(
          partyId: _partyId!,
          score: _engine.score,
          foodCollected: _engine.foodCollected,
          durationSeconds: _elapsedSeconds,
          completed: false,
          abandoned: true,
        );
      }
    } catch (error, stackTrace) {
      debugPrint('Impossible d’enregistrer le niveau abandonné : $error');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      await _storage.close();
    }
  }

  @override
  void dispose() {
    _stopTimers();
    unawaited(_closeAfterDisposal());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: false,
    onPopInvokedWithResult: (didPop, result) {
      if (!didPop) unawaited(_leaveGame());
    },
    child: Scaffold(
      backgroundColor: const Color(0xFF2E7E35),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;
          final bossPosition = _bossPosition;
          return Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Image.asset(
                'assets/images/maquettes/page-06.png',
                fit: BoxFit.fill,
              ),
              if (!_isPreparing && _error == null) ...<Widget>[
                Positioned(
                  left: width * 0.083,
                  top: height * 0.294,
                  width: width * 0.834,
                  height: height * 0.47,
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
                        bossPosition: bossPosition,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: width * 0.235,
                  top: height * 0.069,
                  width: width * 0.30,
                  height: height * 0.026,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    color: const Color(0xFF70451F),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: (_engine.foodCollected /
                                      _mission.foodTarget)
                                  .clamp(0.0, 1.0),
                              minHeight: 8,
                              backgroundColor: const Color(0xFF34251A),
                              valueColor:
                                  const AlwaysStoppedAnimation<Color>(
                                    Color(0xFF73CD4C),
                                  ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${_engine.foodCollected}/${_mission.foodTarget}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: width * 0.604,
                  top: height * 0.021,
                  width: width * 0.26,
                  height: height * 0.047,
                  child: _MissionHudBadge(
                    icon: _mission.isBoss
                        ? Icons.crisis_alert_rounded
                        : Icons.star_rounded,
                    value: _mission.isBoss
                        ? 'BOSS ${_engine.foodCollected}/${_mission.foodTarget}'
                        : 'NIVEAU ${_mission.level}',
                  ),
                ),
                Positioned(
                  left: width * 0.604,
                  top: height * 0.069,
                  width: width * 0.26,
                  height: height * 0.047,
                  child: _MissionHudBadge(
                    icon: Icons.timer_rounded,
                    value: _formatTime(_remainingSeconds),
                  ),
                ),
                _hotspot(
                  width,
                  height,
                  const Rect.fromLTRB(0.86, 0.02, 0.98, 0.08),
                  'Mettre en pause',
                  _pauseMission,
                ),
                _hotspot(
                  width,
                  height,
                  const Rect.fromLTRB(0.43, 0.79, 0.57, 0.86),
                  'Aller vers le haut',
                  () => _changeDirection(Direction.up),
                ),
                _hotspot(
                  width,
                  height,
                  const Rect.fromLTRB(0.32, 0.86, 0.44, 0.93),
                  'Aller vers la gauche',
                  () => _changeDirection(Direction.left),
                ),
                _hotspot(
                  width,
                  height,
                  const Rect.fromLTRB(0.56, 0.86, 0.68, 0.93),
                  'Aller vers la droite',
                  () => _changeDirection(Direction.right),
                ),
                _hotspot(
                  width,
                  height,
                  const Rect.fromLTRB(0.43, 0.93, 0.57, 1),
                  'Aller vers le bas',
                  () => _changeDirection(Direction.down),
                ),
              ],
              if (_paused)
                _PauseOverlay(
                  width: width,
                  height: height,
                  saveError: _saveError,
                  isSaving: _isFinishing,
                  onResume: _resumeMission,
                  onRestart: _restartMission,
                  onReturn: _leaveGame,
                ),
              if (_failed)
                _FailureOverlay(
                  width: width,
                  collected: _engine.foodCollected,
                  target: _mission.foodTarget,
                  saveError: _saveError,
                  isSaving: _isFinishing,
                  onRetry: _restartMission,
                  onRetrySave: () =>
                      _persistOutcome(completed: false),
                  onReturn: _leaveGame,
                ),
              if (_engine.status == GameStatus.won)
                _SavingOverlay(
                  error: _saveError,
                  isSaving: _isFinishing,
                  onRetry: () => _persistOutcome(completed: true),
                  onReturn: _leaveGame,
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

  Widget _hotspot(
    double width,
    double height,
    Rect bounds,
    String label,
    VoidCallback onTap,
  ) => Positioned(
    left: bounds.left * width,
    top: bounds.top * height,
    width: bounds.width * width,
    height: bounds.height * height,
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

  String _formatTime(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remainder = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$remainder';
  }
}

class _MissionHudBadge extends StatelessWidget {
  const _MissionHudBadge({required this.icon, required this.value});

  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: const Color(0xFF75451F),
      borderRadius: BorderRadius.circular(9),
      border: Border.all(color: const Color(0xFFFFC744), width: 2),
    ),
    child: Row(
      children: <Widget>[
        Icon(icon, color: const Color(0xFFFFD04D), size: 18),
        const SizedBox(width: 4),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _PauseOverlay extends StatelessWidget {
  const _PauseOverlay({
    required this.width,
    required this.height,
    required this.saveError,
    required this.isSaving,
    required this.onResume,
    required this.onRestart,
    required this.onReturn,
  });

  final double width;
  final double height;
  final String? saveError;
  final bool isSaving;
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onReturn;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: <Widget>[
      Image.asset('assets/images/maquettes/page-07.png', fit: BoxFit.fill),
      Positioned(
        left: width * 0.18,
        top: height * 0.42,
        width: width * 0.64,
        height: height * 0.085,
        child: _OverlayButton(label: 'Continuer', onTap: onResume),
      ),
      Positioned(
        left: width * 0.18,
        top: height * 0.515,
        width: width * 0.64,
        height: height * 0.08,
        child: _OverlayButton(label: 'Recommencer', onTap: onRestart),
      ),
      Positioned(
        left: width * 0.18,
        top: height * 0.60,
        width: width * 0.64,
        height: height * 0.08,
        child: _OverlayButton(
          label: isSaving ? 'Sauvegarde…' : 'Retour aux niveaux',
          onTap: onReturn,
        ),
      ),
      if (saveError != null)
        Positioned(
          left: width * 0.12,
          top: height * 0.69,
          width: width * 0.76,
          height: height * 0.08,
          child: Text(
            saveError!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
    ],
  );
}

class _FailureOverlay extends StatelessWidget {
  const _FailureOverlay({
    required this.width,
    required this.collected,
    required this.target,
    required this.saveError,
    required this.isSaving,
    required this.onRetry,
    required this.onRetrySave,
    required this.onReturn,
  });

  final double width;
  final int collected;
  final int target;
  final String? saveError;
  final bool isSaving;
  final VoidCallback onRetry;
  final VoidCallback onRetrySave;
  final VoidCallback onReturn;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xCC10241B),
    child: Center(
      child: Container(
        width: width * 0.82,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF70451F),
          border: Border.all(color: const Color(0xFFFFD35E), width: 3),
          borderRadius: BorderRadius.circular(20),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Colors.black54,
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Text(
              'MISSION ÉCHOUÉE',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFFFFD35E),
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Pommes ramassées : $collected / $target',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (saveError != null) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                saveError!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFFFD9A2)),
              ),
              const SizedBox(height: 8),
              _OverlayButton(
                label: isSaving ? 'Sauvegarde…' : 'Réessayer la sauvegarde',
                onTap: onRetrySave,
              ),
            ],
            const SizedBox(height: 16),
            _OverlayButton(label: 'Réessayer le niveau', onTap: onRetry),
            const SizedBox(height: 8),
            _OverlayButton(label: 'Retour aux niveaux', onTap: onReturn),
          ],
        ),
      ),
    ),
  );
}

class _SavingOverlay extends StatelessWidget {
  const _SavingOverlay({
    required this.error,
    required this.isSaving,
    required this.onRetry,
    required this.onReturn,
  });

  final String? error;
  final bool isSaving;
  final VoidCallback onRetry;
  final VoidCallback onReturn;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xCC10241B),
    child: Center(
      child: Container(
        margin: const EdgeInsets.all(28),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF70451F),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFFFD35E), width: 3),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (error == null)
              const CircularProgressIndicator(color: Color(0xFFFFD35E))
            else ...<Widget>[
              const Text(
                'La victoire n’a pas pu être sauvegardée.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFFFD9A2)),
              ),
              const SizedBox(height: 12),
              _OverlayButton(
                label: isSaving ? 'Sauvegarde…' : 'Réessayer',
                onTap: onRetry,
              ),
              const SizedBox(height: 8),
              _OverlayButton(label: 'Retour aux niveaux', onTap: onReturn),
            ],
            if (error == null) ...<Widget>[
              const SizedBox(height: 14),
              const Text(
                'Enregistrement de votre victoire…',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white),
              ),
            ],
          ],
        ),
      ),
    ),
  );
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
          const Icon(Icons.error_outline, size: 54, color: Colors.white),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: onRetry, child: const Text('Réessayer')),
          TextButton(
            onPressed: () => context.go('/story/map'),
            child: const Text('Retour aux niveaux'),
          ),
        ],
      ),
    ),
  );
}

class _OverlayButton extends StatelessWidget {
  const _OverlayButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFFFFC744),
    borderRadius: BorderRadius.circular(11),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFF43240D), width: 2),
          borderRadius: BorderRadius.circular(11),
          boxShadow: const <BoxShadow>[
            BoxShadow(color: Color(0xFF44240E), offset: Offset(0, 3)),
          ],
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: Color(0xFF3B2517),
              fontSize: 17,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.6,
            ),
          ),
        ),
      ),
    ),
  );
}
