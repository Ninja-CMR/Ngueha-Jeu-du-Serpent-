import 'dart:math';

enum Direction { up, down, left, right }

enum GameStatus { ready, running, paused, finished }

class GridPosition {
  const GridPosition(this.x, this.y);

  final int x;
  final int y;

  GridPosition operator +(GridPosition other) {
    return GridPosition(x + other.x, y + other.y);
  }

  @override
  bool operator ==(Object other) {
    return other is GridPosition && x == other.x && y == other.y;
  }

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'GridPosition($x, $y)';
}

class GameEngineSnapshot {
  const GameEngineSnapshot({
    required this.width,
    required this.height,
    required this.snake,
    required this.food,
    required this.direction,
    required this.status,
    required this.score,
  });

  final int width;
  final int height;
  final List<GridPosition> snake;
  final GridPosition? food;
  final Direction direction;
  final GameStatus status;
  final int score;
}

abstract interface class GameEngine {
  GameEngineSnapshot get snapshot;

  void start();
  void pause();
  void resume();
  void reset();
  bool changeDirection(Direction newDirection);
  GameEngineSnapshot tick();
}

class SnakeGameEngine implements GameEngine {
  SnakeGameEngine({
    required this.width,
    required this.height,
    this.initialLength = 3,
    this.initialFood,
    int? randomSeed,
  })  : _random = Random(randomSeed) {
    if (width < 4 || height < 4) {
      throw ArgumentError('The game grid must be at least 4 by 4');
    }
    if (initialLength < 1 || initialLength >= width) {
      throw ArgumentError('initialLength must be positive and fit inside width');
    }
    reset();
  }

  final int width;
  final int height;
  final int initialLength;
  final GridPosition? initialFood;
  final Random _random;

  late List<GridPosition> _snake;
  GridPosition? _food;
  Direction _direction = Direction.right;
  GameStatus _status = GameStatus.ready;
  int _score = 0;

  @override
  GameEngineSnapshot get snapshot {
    return GameEngineSnapshot(
      width: width,
      height: height,
      snake: List<GridPosition>.unmodifiable(_snake),
      food: _food,
      direction: _direction,
      status: _status,
      score: _score,
    );
  }

  @override
  void start() {
    if (_status == GameStatus.finished) {
      reset();
    }
    _status = GameStatus.running;
  }

  @override
  void pause() {
    if (_status == GameStatus.running) {
      _status = GameStatus.paused;
    }
  }

  @override
  void resume() {
    if (_status == GameStatus.paused) {
      _status = GameStatus.running;
    }
  }

  @override
  void reset() {
    final head = GridPosition(width ~/ 2, height ~/ 2);
    _snake = List<GridPosition>.generate(
      initialLength,
      (index) => GridPosition(head.x - index, head.y),
    );
    _direction = Direction.right;
    _status = GameStatus.ready;
    _score = 0;
    if (initialFood != null &&
        _isInside(initialFood!) &&
        !_snake.contains(initialFood)) {
      _food = initialFood;
    } else {
      _spawnFood();
    }
  }

  @override
  bool changeDirection(Direction newDirection) {
    if (_status == GameStatus.finished) {
      return false;
    }
    if (_areOpposite(_direction, newDirection)) {
      return false;
    }
    _direction = newDirection;
    return true;
  }

  @override
  GameEngineSnapshot tick() {
    if (_status != GameStatus.running) {
      return snapshot;
    }

    final movement = switch (_direction) {
      Direction.up => const GridPosition(0, -1),
      Direction.down => const GridPosition(0, 1),
      Direction.left => const GridPosition(-1, 0),
      Direction.right => const GridPosition(1, 0),
    };
    final nextHead = _snake.first + movement;

    if (!_isInside(nextHead) ||
        _wouldHitSnake(nextHead, growing: nextHead == _food)) {
      _status = GameStatus.finished;
      return snapshot;
    }

    _snake.insert(0, nextHead);

    if (nextHead == _food) {
      _score += 1;
      if (_snake.length == width * height) {
        _status = GameStatus.finished;
        _food = null;
      } else {
        _spawnFood();
      }
    } else {
      _snake.removeLast();
    }

    return snapshot;
  }

  bool _wouldHitSnake(GridPosition nextHead, {required bool growing}) {
    final bodyToCheck =
        growing ? _snake : _snake.take(_snake.length - 1);
    return bodyToCheck.contains(nextHead);
  }

  bool _isInside(GridPosition position) {
    return position.x >= 0 &&
        position.x < width &&
        position.y >= 0 &&
        position.y < height;
  }

  bool _areOpposite(Direction current, Direction next) {
    return (current == Direction.up && next == Direction.down) ||
        (current == Direction.down && next == Direction.up) ||
        (current == Direction.left && next == Direction.right) ||
        (current == Direction.right && next == Direction.left);
  }

  void _spawnFood() {
    final freePositions = <GridPosition>[];
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final position = GridPosition(x, y);
        if (!_snake.contains(position)) {
          freePositions.add(position);
        }
      }
    }

    if (freePositions.isEmpty) {
      _food = null;
      return;
    }
    _food = freePositions[_random.nextInt(freePositions.length)];
  }
}
