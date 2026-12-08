import 'dart:math' as math;

class ClassicPoint {
  const ClassicPoint(this.x, this.y);

  final int x;
  final int y;

  @override
  bool operator ==(Object other) =>
      other is ClassicPoint && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);
}

enum ClassicDirection { up, down, left, right }

class ClassicGameController {
  ClassicGameController({
    this.columns = 16,
    this.rows = 26,
    math.Random? random,
  }) : _random = random ?? math.Random();

  final int columns;
  final int rows;
  final math.Random _random;

  List<ClassicPoint> snake = const <ClassicPoint>[];
  ClassicPoint food = const ClassicPoint(10, 12);
  ClassicDirection direction = ClassicDirection.right;
  int score = 0;
  bool gameOver = false;

  void reset() {
    final head = ClassicPoint(columns ~/ 2, rows ~/ 2);
    snake = <ClassicPoint>[
      head,
      ClassicPoint(head.x - 1, head.y),
      ClassicPoint(head.x - 2, head.y),
      ClassicPoint(head.x - 3, head.y),
    ];
    direction = ClassicDirection.right;
    score = 0;
    gameOver = false;
    spawnFood();
  }

  bool changeDirection(ClassicDirection next) {
    if (gameOver) return false;
    if ((direction == ClassicDirection.up && next == ClassicDirection.down) ||
        (direction == ClassicDirection.down && next == ClassicDirection.up) ||
        (direction == ClassicDirection.left && next == ClassicDirection.right) ||
        (direction == ClassicDirection.right && next == ClassicDirection.left)) {
      return false;
    }
    direction = next;
    return true;
  }

  bool step() {
    if (gameOver || snake.isEmpty) return false;

    final head = snake.first;
    final next = switch (direction) {
      ClassicDirection.up => ClassicPoint(head.x, head.y - 1),
      ClassicDirection.down => ClassicPoint(head.x, head.y + 1),
      ClassicDirection.left => ClassicPoint(head.x - 1, head.y),
      ClassicDirection.right => ClassicPoint(head.x + 1, head.y),
    };

    if (next.x < 0 || next.x >= columns || next.y < 0 || next.y >= rows) {
      gameOver = true;
      return false;
    }

    final eating = next == food;
    final occupied = eating ? snake : snake.take(snake.length - 1);
    if (occupied.contains(next)) {
      gameOver = true;
      return false;
    }

    snake = <ClassicPoint>[next, ...snake];
    if (eating) {
      score++;
      spawnFood();
    } else {
      snake = snake.take(snake.length - 1).toList(growable: false);
    }
    return true;
  }

  void spawnFood() {
    if (snake.isEmpty) {
      food = ClassicPoint(columns ~/ 2, rows ~/ 2);
      return;
    }

    final free = <ClassicPoint>[];
    for (var y = 1; y < rows - 1; y++) {
      for (var x = 1; x < columns - 1; x++) {
        final point = ClassicPoint(x, y);
        if (!snake.contains(point)) free.add(point);
      }
    }

    if (free.isEmpty) {
      gameOver = true;
      return;
    }
    food = free[_random.nextInt(free.length)];
  }
}
