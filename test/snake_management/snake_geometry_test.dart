import 'package:flutter_test/flutter_test.dart';
import 'package:ngeha/snake_management/models/snake_types.dart';
import 'package:ngeha/snake_management/rendering/snake_geometry.dart';

void main() {
  test('construit une forme continue pour une trajectoire droite', () {
    final geometry = const SnakeGeometry().build(const <SnakePosition>[
      SnakePosition(100, 100),
      SnakePosition(68, 100),
      SnakePosition(36, 100),
    ]);

    expect(geometry.centerline, isNotEmpty);
    expect(geometry.leftContour.length, geometry.centerline.length);
    expect(geometry.rightContour.length, geometry.centerline.length);
  });

  test('la largeur diminue progressivement vers la pointe', () {
    final geometry = const SnakeGeometry().build(const <SnakePosition>[
      SnakePosition(100, 100),
      SnakePosition(68, 100),
      SnakePosition(36, 100),
      SnakePosition(4, 100),
    ]);

    expect(
      geometry.centerline.first.width,
      greaterThan(geometry.centerline.last.width),
    );
  });

  test('une courbe serrée conserve des contours finis', () {
    final geometry = const SnakeGeometry().build(const <SnakePosition>[
      SnakePosition(100, 100),
      SnakePosition(100, 68),
      SnakePosition(68, 68),
      SnakePosition(68, 36),
    ]);

    expect(geometry.isEmpty, isFalse);
    expect(
      geometry.leftContour.every((point) => point.x.isFinite && point.y.isFinite),
      isTrue,
    );
  });

  test('une trajectoire vide ne produit aucune géométrie', () {
    final geometry = const SnakeGeometry().build(const <SnakePosition>[]);
    expect(geometry.isEmpty, isTrue);
  });
}
