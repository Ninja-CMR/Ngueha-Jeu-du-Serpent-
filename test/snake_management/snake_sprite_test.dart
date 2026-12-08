import 'package:flutter_test/flutter_test.dart';
import 'package:ngeha/snake_management/animation/snake_shape_resolver.dart';
import 'package:ngeha/snake_management/animation/snake_sprite_catalog.dart';
import 'package:ngeha/snake_management/models/snake_model.dart';
import 'package:ngeha/snake_management/models/snake_types.dart';

void main() {
  test('les types utilisent les quatre illustrations réelles', () {
    const catalog = SnakeSpriteCatalog();
    final snake = SnakeModel.create(
      id: 'snake',
      headPosition: const SnakePosition(100, 100),
      direction: SnakeDirection.right,
      initialLength: 3,
      segmentSpacing: 32,
    );

    expect(catalog.resolve(snake.head), 'assets/design/snake_head.png');
    expect(
      catalog.resolve(snake.segments[1]),
      'assets/design/snake_body_straight.png',
    );
    expect(catalog.resolve(snake.tail), 'assets/design/snake_tail.png');
  });

  test('la résolution distingue la tête, le corps et la queue', () {
    const resolver = SnakeShapeResolver();
    final snake = SnakeModel.create(
      id: 'snake',
      headPosition: const SnakePosition(100, 100),
      direction: SnakeDirection.right,
      initialLength: 4,
      segmentSpacing: 32,
    );

    final resolved = resolver.resolve(snake.segments);

    expect(resolved.first.shape, SnakeSegmentShape.head);
    expect(resolved.last.shape, SnakeSegmentShape.tail);
  });
}
