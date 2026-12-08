import 'package:flutter_test/flutter_test.dart';
import 'package:ngeha/snake_management/animation/snake_interpolator.dart';
import 'package:ngeha/snake_management/models/snake_model.dart';
import 'package:ngeha/snake_management/models/snake_types.dart';
import 'package:ngeha/snake_management/movement/snake_movement_controller.dart';

void main() {
  test('la tête avance et chaque segment suit son prédécesseur', () {
    final snake = SnakeModel.create(
      id: 'snake',
      headPosition: const SnakePosition(100, 100),
      direction: SnakeDirection.right,
      initialLength: 4,
      segmentSpacing: 32,
    );
    final movement = SnakeMovementController(snake: snake, segmentSpacing: 32);

    final moved = movement.updatePositions(snake);

    expect(moved.head.position, const SnakePosition(132, 100));
    expect(moved.segments[1].position, const SnakePosition(100, 100));
    expect(moved.segments[2].position, const SnakePosition(68, 100));
  });

  test('une direction opposée est refusée', () {
    final snake = SnakeModel.create(
      id: 'snake',
      headPosition: const SnakePosition(100, 100),
      direction: SnakeDirection.right,
      initialLength: 3,
      segmentSpacing: 32,
    );
    final movement = SnakeMovementController(snake: snake, segmentSpacing: 32);

    expect(movement.changeDirection(SnakeDirection.left), isFalse);
    expect(movement.direction, SnakeDirection.right);
  });

  test('l’interpolation conserve les positions intermédiaires', () {
    final snake = SnakeModel.create(
      id: 'snake',
      headPosition: const SnakePosition(100, 100),
      direction: SnakeDirection.right,
      initialLength: 3,
      segmentSpacing: 32,
    );
    final movement = SnakeMovementController(snake: snake, segmentSpacing: 32);
    final moved = movement.updatePositions(snake);

    final interpolated = const SnakeInterpolator().interpolate(
      snake.segments,
      moved.segments,
      0.5,
    );

    expect(interpolated.first.position, const SnakePosition(116, 100));
  });
}
