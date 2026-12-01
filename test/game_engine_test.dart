import 'package:flutter_test/flutter_test.dart';
import 'package:ngeha/game/game_engine.dart';

void main() {
  group('SnakeGameEngine', () {
    test('starts with a snake, ready status and food', () {
      final engine = SnakeGameEngine(
        width: 10,
        height: 10,
        randomSeed: 1,
      );

      final state = engine.snapshot;

      expect(state.status, GameStatus.ready);
      expect(state.snake.length, 3);
      expect(state.food, isNotNull);
      expect(state.snake, isNot(contains(state.food)));
    });

    test('moves one position to the right', () {
      final engine = SnakeGameEngine(
        width: 10,
        height: 10,
        randomSeed: 1,
      );
      engine.start();
      final previousHead = engine.snapshot.snake.first;

      final state = engine.tick();

      expect(state.snake.first, GridPosition(previousHead.x + 1, previousHead.y));
      expect(state.snake.length, 3);
    });

    test('refuses a direct reverse direction', () {
      final engine = SnakeGameEngine(
        width: 10,
        height: 10,
        randomSeed: 1,
      );

      expect(engine.changeDirection(Direction.left), isFalse);
      expect(engine.snapshot.direction, Direction.right);
    });

    test('grows and increases score after eating food', () {
      final engine = SnakeGameEngine(
        width: 10,
        height: 10,
        initialFood: const GridPosition(6, 5),
        randomSeed: 1,
      );
      engine.start();
      final initialLength = engine.snapshot.snake.length;

      final state = engine.tick();

      expect(state.snake.length, initialLength + 1);
      expect(state.score, 1);
    });

    test('finishes when hitting a wall', () {
      final engine = SnakeGameEngine(
        width: 4,
        height: 4,
        initialLength: 2,
        randomSeed: 1,
      );
      engine.start();

      engine.tick();
      engine.tick();

      expect(engine.snapshot.status, GameStatus.finished);
    });

    test('pauses and resumes movement', () {
      final engine = SnakeGameEngine(
        width: 10,
        height: 10,
        randomSeed: 1,
      );
      engine.start();
      engine.pause();
      final pausedHead = engine.snapshot.snake.first;

      expect(engine.tick().snake.first, pausedHead);

      engine.resume();
      expect(engine.snapshot.status, GameStatus.running);
      expect(engine.tick().snake.first, isNot(pausedHead));
    });
  });
}
