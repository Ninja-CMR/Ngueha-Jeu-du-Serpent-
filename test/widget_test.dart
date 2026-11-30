// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:ngeha/app/app.dart';

void main() {
  testWidgets('displays local player and main navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NgehaApp(playerId: 1, pseudo: 'Joueur 1'));

    expect(find.text('NGEHA'), findsOneWidget);
    expect(find.text('Bonjour, Joueur 1'), findsOneWidget);
    expect(find.text('Mode classique'), findsOneWidget);
    expect(find.text('Mode histoire'), findsOneWidget);

    await tester.tap(find.text('Mode classique'));
    await tester.pumpAndSettle();

    expect(find.text('Gameplay classique à développer'), findsOneWidget);
  });
}
