import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:ngeha/game/game_engine.dart';
import 'package:ngeha/game/game_level_layout.dart';

class FirstCellRandom implements Random {
  @override
  bool nextBool() => false;

  @override
  double nextDouble() => 0;

  @override
  int nextInt(int max) => 0;
}

void main() {
  test('un serpent grandit et gagne des points en mangeant', () {
    final engine = GameEngine(columns: 5, rows: 5, random: FirstCellRandom());
    engine.start();

    engine.changeDirection(Direction.up);
    engine.advance();
    engine.changeDirection(Direction.left);
    engine.advance();
    engine.advance();
    engine.changeDirection(Direction.up);
    engine.advance();

    expect(engine.foodCollected, 1);
    expect(engine.score, 10);
    expect(engine.snake, hasLength(4));
  });

  test('refuse le demi-tour et termine la partie contre un mur', () {
    final engine = GameEngine(columns: 5, rows: 5, random: FirstCellRandom());
    engine.start();

    expect(engine.changeDirection(Direction.left), isFalse);
    engine.changeDirection(Direction.up);
    engine.advance();
    engine.advance();
    engine.advance();

    expect(engine.status, GameStatus.gameOver);
  });

  test('pause et reprise suspendent le déplacement', () {
    final engine = GameEngine(columns: 5, rows: 5, random: FirstCellRandom());
    engine.start();
    final originalHead = engine.snake.first;

    engine.pause();
    engine.advance();
    expect(engine.snake.first, originalHead);

    engine.resume();
    engine.advance();
    expect(engine.snake.first, const GridPoint(3, 2));
  });

  test('une petite grille ne place pas le serpent hors limites', () {
    final engine = GameEngine(columns: 3, rows: 3, random: FirstCellRandom());

    expect(engine.snake.every((part) => part.x >= 0), isTrue);
    expect(engine.snake, hasLength(3));
  });

  test('un obstacle provoque une collision', () {
    final engine = GameEngine(
      columns: 5,
      rows: 5,
      random: FirstCellRandom(),
      blockedCells: const <GridPoint>[GridPoint(3, 2)],
    );
    engine.start();

    engine.advance();

    expect(engine.status, GameStatus.gameOver);
  });

  test('un obstacle mobile provoque une collision avec le serpent', () {
    final engine = GameEngine(columns: 5, rows: 5, random: FirstCellRandom());
    engine.start();

    engine.setDynamicBlockedCells(const <GridPoint>[GridPoint(3, 2)]);
    engine.advance();

    expect(engine.status, GameStatus.gameOver);
  });

  test('les obstacles du décor NGEHA bloquent aussi le mode classique', () {
    final engine = GameEngine(
      random: FirstCellRandom(),
      blockedCells: ngehaBoardObstacles,
    );
    engine.start();

    engine.advance();
    engine.changeDirection(Direction.up);
    engine.advance();
    engine.changeDirection(Direction.right);
    engine.advance();
    engine.changeDirection(Direction.up);
    engine.advance();
    engine.advance();
    engine.advance();
    engine.changeDirection(Direction.right);
    engine.advance();
    engine.changeDirection(Direction.up);
    engine.advance();
    engine.changeDirection(Direction.right);
    engine.advance();

    expect(engine.status, GameStatus.gameOver);
  });

  test('un objectif de fruits atteint termine le niveau en victoire', () {
    final engine = GameEngine(
      columns: 5,
      rows: 5,
      random: FirstCellRandom(),
      targetFoodCount: 1,
    );
    engine.start();

    engine.changeDirection(Direction.up);
    engine.advance();
    engine.changeDirection(Direction.left);
    engine.advance();
    engine.advance();
    engine.changeDirection(Direction.up);
    engine.advance();

    expect(engine.foodCollected, 1);
    expect(engine.status, GameStatus.won);
  });
}
