import '../models/snake_model.dart';
import '../models/snake_types.dart';

abstract interface class SnakeMovementSystem {
  SnakePosition get headPosition;
  SnakeDirection get direction;
  bool changeDirection(SnakeDirection direction);
  SnakeModel updatePositions(SnakeModel snake);
}
