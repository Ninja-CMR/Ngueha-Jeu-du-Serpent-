import 'package:flutter_test/flutter_test.dart';
import 'package:ngeha/snake_management/growth/snake_growth_controller.dart';

void main() {
  test('croissance différée conserve la demande', () {
    final growth = SnakeGrowthController(
      initialLength: 3,
      minLength: 2,
      maxLength: 8,
    );
    growth.reset();

    growth.requestGrowth(2);

    expect(growth.pendingGrowth, 2);
    expect(growth.consumePendingGrowth(), 2);
    expect(growth.pendingGrowth, 0);
    expect(growth.currentLength, 5);
  });

  test('la croissance multiple respecte la longueur maximale', () {
    final growth = SnakeGrowthController(
      initialLength: 3,
      minLength: 2,
      maxLength: 5,
    );
    growth.reset();

    growth.requestGrowth(10);

    expect(growth.pendingGrowth, 2);
    expect(growth.consumePendingGrowth(), 2);
    expect(growth.currentLength, 5);
  });

  test('une demande négative ou nulle ne change rien', () {
    final growth = SnakeGrowthController(
      initialLength: 3,
      minLength: 2,
      maxLength: 8,
    );
    growth.reset();

    growth.requestGrowth(0);

    expect(growth.pendingGrowth, 0);
    expect(growth.currentLength, 3);
  });
}
