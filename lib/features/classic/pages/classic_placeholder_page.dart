import 'package:flutter/material.dart';

import 'classic_game_page.dart';

class ClassicPlaceholderPage extends StatelessWidget {
  const ClassicPlaceholderPage({super.key, required this.playerId});

  final int playerId;

  @override
  Widget build(BuildContext context) => ClassicGamePage(playerId: playerId);
}
