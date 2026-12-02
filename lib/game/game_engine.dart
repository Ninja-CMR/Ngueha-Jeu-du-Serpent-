import 'dart:math';

enum Direction {
  up,
  right,
  down,
  left;

  Direction get opposite => Direction.values[(index + 2) % 4];
}

enum GameStatus { ready, running, paused, gameOver, won }

class GridPoint {
  const GridPoint(this.x, this.y);

  final int x;
  final int y;

  GridPoint move(Direction direction) {
    switch (direction) {
      case Direction.up:
        return GridPoint(x, y - 1);
      case Direction.right:
        return GridPoint(x + 1, y);
      case Direction.down:
        return GridPoint(x, y + 1);
      case Direction.left:
        return GridPoint(x - 1, y);
    }
  }

  @override
  bool operator ==(Object other) =>
      other is GridPoint && x == other.x && y == other.y;

  @override
  int get hashCode => Object.hash(x, y);
}

class GameEngine {
  GameEngine({
    this.columns = 20,
    this.rows = 20,
    Random? random,
    List<GridPoint> blockedCells = const <GridPoint>[],
    this.targetFoodCount,
    this.pointsPerFood = 10,
  }) : _random = random ?? Random() {
    if (columns < 3 || rows < 3) {
      throw ArgumentError('La grille doit mesurer au moins 3 cases de côté.');
    }
    if (targetFoodCount != null && targetFoodCount! < 1) {
      throw ArgumentError.value(targetFoodCount, 'targetFoodCount');
    }
    if (pointsPerFood < 0) {
      throw ArgumentError.value(pointsPerFood, 'pointsPerFood');
    }
    _blockedCells = blockedCells.toSet();
    if (_blockedCells.any(
      (point) =>
          point.x < 0 ||
          point.x >= columns ||
          point.y < 0 ||
          point.y >= rows,
    )) {
      throw ArgumentError('Un obstacle se trouve hors de la grille.');
    }
    _dynamicBlockedCells = <GridPoint>{};
    reset();
  }

  final int columns;
  final int rows;
  final int? targetFoodCount;
  final int pointsPerFood;
  final Random _random;
  late final Set<GridPoint> _blockedCells;
  late final Set<GridPoint> _dynamicBlockedCells;

  List<GridPoint> _snake = <GridPoint>[];
  GridPoint? _food;
  Direction _direction = Direction.right;
  GameStatus _status = GameStatus.ready;
  int _score = 0;
  int _foodCollected = 0;

  List<GridPoint> get snake => List<GridPoint>.unmodifiable(_snake);
  GridPoint? get food => _food;
  Direction get direction => _direction;
  GameStatus get status => _status;
  int get score => _score;
  int get foodCollected => _foodCollected;
  Set<GridPoint> get blockedCells =>
      Set<GridPoint>.unmodifiable(<GridPoint>{..._blockedCells, ..._dynamicBlockedCells});

  void setDynamicBlockedCells(Iterable<GridPoint> cells) {
    final nextCells = cells.toSet();
    if (nextCells.any(
      (point) =>
          point.x < 0 ||
          point.x >= columns ||
          point.y < 0 ||
          point.y >= rows ||
          _blockedCells.contains(point),
    )) {
      throw ArgumentError('Un obstacle mobile se trouve hors de la grille ou chevauche un obstacle fixe.');
    }
    _dynamicBlockedCells
      ..clear()
      ..addAll(nextCells);
    if (_snake.any(nextCells.contains)) {
      _status = GameStatus.gameOver;
      return;
    }
    if (_food != null && nextCells.contains(_food)) _placeFood();
  }

  void start() {
    if (_status == GameStatus.ready) _status = GameStatus.running;
  }

  void pause() {
    if (_status == GameStatus.running) _status = GameStatus.paused;
  }

  void resume() {
    if (_status == GameStatus.paused) _status = GameStatus.running;
  }

  bool changeDirection(Direction direction) {
    if (_status != GameStatus.running ||
        direction == _direction.opposite ||
        direction == _direction) {
      return false;
    }
    _direction = direction;
    return true;
  }

  void advance() {
    if (_status != GameStatus.running) return;

    final nextHead = _snake.first.move(_direction);
    final eatsFood = nextHead == _food;
    final bodyToCheck = eatsFood ? _snake : _snake.take(_snake.length - 1);

    if (nextHead.x < 0 ||
        nextHead.x >= columns ||
        nextHead.y < 0 ||
        nextHead.y >= rows ||
        _blockedCells.contains(nextHead) ||
        _dynamicBlockedCells.contains(nextHead) ||
        bodyToCheck.contains(nextHead)) {
      _status = GameStatus.gameOver;
      return;
    }

    _snake.insert(0, nextHead);
    if (eatsFood) {
      _score += pointsPerFood;
      _foodCollected++;
      if (targetFoodCount != null && _foodCollected >= targetFoodCount!) {
        _food = null;
        _status = GameStatus.won;
      } else {
        _placeFood();
      }
    } else {
      _snake.removeLast();
    }
  }

  void reset() {
    _dynamicBlockedCells.clear();
    final centerX = max(2, columns ~/ 2).toInt();
    final centerY = rows ~/ 2;
    _snake = <GridPoint>[
      GridPoint(centerX, centerY),
      GridPoint(centerX - 1, centerY),
      GridPoint(centerX - 2, centerY),
    ];
    if (_snake.any(_blockedCells.contains)) {
      throw ArgumentError('Un obstacle recouvre le point de départ du serpent.');
    }
    _direction = Direction.right;
    _score = 0;
    _foodCollected = 0;
    _status = GameStatus.ready;
    _placeFood();
  }

  void _placeFood() {
    final available = <GridPoint>[
      for (var y = 0; y < rows; y++)
        for (var x = 0; x < columns; x++)
          if (!_snake.contains(GridPoint(x, y)) &&
              !_blockedCells.contains(GridPoint(x, y)) &&
              !_dynamicBlockedCells.contains(GridPoint(x, y)))
            GridPoint(x, y),
    ];
    if (available.isEmpty) {
      _food = null;
      _status = GameStatus.won;
      return;
    }
    _food = available[_random.nextInt(available.length)];
  }
}
