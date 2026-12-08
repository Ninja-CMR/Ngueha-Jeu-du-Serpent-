import 'package:flutter_test/flutter_test.dart';
import 'package:ngeha/snake_management/models/snake_model.dart';
import 'package:ngeha/snake_management/models/snake_segment.dart';
import 'package:ngeha/snake_management/models/snake_types.dart';

void main() {
  test('création du serpent avec tête, corps et queue', () {
    final snake = SnakeModel.create(
      id: 'ngeha-snake',
      headPosition: const SnakePosition(100, 100),
      direction: SnakeDirection.right,
      initialLength: 5,
      segmentSpacing: 32,
    );

    expect(snake.length, 5);
    expect(snake.head.type, SnakeSegmentType.head);
    expect(snake.tail.type, SnakeSegmentType.tail);
    expect(snake.segments.map((segment) => segment.order), <int>[
      0,
      1,
      2,
      3,
      4,
    ]);
  });

  test('le premier lancement impose une longueur minimale', () {
    expect(
      () => SnakeModel.create(
        id: 'snake',
        headPosition: const SnakePosition(0, 0),
        direction: SnakeDirection.right,
        initialLength: 1,
        segmentSpacing: 32,
      ),
      throwsArgumentError,
    );
  });

  test('copyWith conserve l’identifiant et met à jour l’état', () {
    final snake = SnakeModel.create(
      id: 'snake',
      headPosition: const SnakePosition(100, 100),
      direction: SnakeDirection.right,
      initialLength: 3,
      segmentSpacing: 32,
    );

    final moving = snake.copyWith(status: SnakeStatus.moving);

    expect(moving.id, 'snake');
    expect(moving.status, SnakeStatus.moving);
  });

  test('un segment peut être remplacé sans perdre son identifiant', () {
    const segment = SnakeSegment(
      id: 'segment-1',
      position: SnakePosition(10, 20),
      order: 1,
      type: SnakeSegmentType.body,
    );

    final moved = segment.copyWith(position: const SnakePosition(20, 20));

    expect(moved.id, 'segment-1');
    expect(moved.position, const SnakePosition(20, 20));
  });

  test('la croissance du serpent est continue', () {
    final snake = SnakeModel.create(
      id: 'ngeha-snake',
      headPosition: const SnakePosition(100, 100),
      direction: SnakeDirection.right,
      initialLength: 5,
      segmentSpacing: 32,
    );

    final grownSnake = snake.grow(1, 32);

    expect(grownSnake.length, 6);
    expect(grownSnake.segments.last.order, 5);
  });
}
