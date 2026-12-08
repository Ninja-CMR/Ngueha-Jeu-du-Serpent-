import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../game/classic_game.dart';

class ClassicGamePage extends StatefulWidget {
  const ClassicGamePage({super.key});

  @override
  State<ClassicGamePage> createState() => _ClassicGamePageState();
}

class _ClassicGamePageState extends State<ClassicGamePage>
    with SingleTickerProviderStateMixin {
  final ClassicGameController _game = ClassicGameController();
  Timer? _countdownTimer;
  Timer? _gameTimer;
  int _countdown = 3;
  bool _started = false;
  Offset? _dragStart;

  @override
  void initState() {
    super.initState();
    _game.reset();
    _startCountdown();
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    setState(() => _countdown = 3);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_countdown > 1) {
        setState(() => _countdown--);
      } else {
        timer.cancel();
        setState(() {
          _countdown = 0;
          _started = true;
        });
        _startGameLoop();
      }
    });
  }

  void _startGameLoop() {
    _gameTimer?.cancel();
    _gameTimer = Timer.periodic(const Duration(milliseconds: 150), (_) {
      if (!mounted || _game.gameOver) return;
      setState(() => _game.step());
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _gameTimer?.cancel();
    super.dispose();
  }

  void _changeDirection(ClassicDirection direction) {
    if (_started) {
      setState(() => _game.changeDirection(direction));
      HapticFeedback.selectionClick();
    }
  }

  void _handleDrag(Offset delta) {
    if (delta.distance < 18) return;
    if (delta.dx.abs() > delta.dy.abs()) {
      _changeDirection(delta.dx > 0
          ? ClassicDirection.right
          : ClassicDirection.left);
    } else {
      _changeDirection(delta.dy > 0
          ? ClassicDirection.down
          : ClassicDirection.up);
    }
  }

  void _restart() {
    _gameTimer?.cancel();
    setState(() {
      _game.reset();
      _started = false;
      _countdown = 3;
    });
    _startCountdown();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onPanStart: (details) => _dragStart = details.localPosition,
        onPanUpdate: (details) {
          final start = _dragStart;
          if (start == null) return;
          _handleDrag(details.localPosition - start);
          _dragStart = details.localPosition;
        },
        child: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/fonts/fondBackground.png'),
              fit: BoxFit.cover,
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final boardWidth = math.min(constraints.maxWidth * 0.86, 720.0);
                final boardHeight = math.min(
                  constraints.maxHeight - 118,
                  boardWidth * 1.52,
                );

                return Column(
                  children: <Widget>[
                    _ClassicHud(score: _game.score, onBack: () => Navigator.of(context).pop()),
                    Expanded(
                      child: Center(
                        child: Container(
                          width: boardWidth,
                          height: boardHeight,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF5B351F),
                            border: Border.all(color: const Color(0xFFE2B85D), width: 3),
                            boxShadow: const <BoxShadow>[
                              BoxShadow(color: Colors.black45, blurRadius: 14, offset: Offset(0, 8)),
                            ],
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: <Widget>[
                              CustomPaint(
                                painter: _ClassicGameplayPainter(
                                  columns: _game.columns,
                                  rows: _game.rows,
                                  snake: _game.snake,
                                  food: _game.food,
                                  direction: _game.direction,
                                ),
                              ),
                              if (!_started && _countdown > 0)
                                Container(
                                  color: Colors.black.withValues(alpha: 0.22),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '$_countdown',
                                    style: const TextStyle(
                                      color: Color(0xFFFFD477),
                                      fontSize: 86,
                                      height: 1,
                                      fontWeight: FontWeight.w900,
                                      shadows: <Shadow>[Shadow(color: Colors.black87, blurRadius: 8, offset: Offset(3, 5))],
                                    ),
                                  ),
                                ),
                              if (_game.gameOver)
                                Container(
                                  color: Colors.black.withValues(alpha: 0.58),
                                  alignment: Alignment.center,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      const Text(
                                        'PARTIE TERMINÉE',
                                        style: TextStyle(color: Color(0xFFFFD477), fontSize: 24, fontWeight: FontWeight.w900),
                                      ),
                                      const SizedBox(height: 8),
                                      Text('${_game.score} okok', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 18),
                                      FilledButton(
                                        onPressed: _restart,
                                        style: FilledButton.styleFrom(backgroundColor: const Color(0xFFD99A36)),
                                        child: const Text('RECOMMENCER'),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _DirectionPad(onDirection: _changeDirection),
                    const SizedBox(height: 8),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ClassicHud extends StatelessWidget {
  const _ClassicHud({required this.score, required this.onBack});

  final int score;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 104,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: <Widget>[
            IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFFFFD477), size: 30),
              style: IconButton.styleFrom(backgroundColor: const Color(0xFF5B351F), side: const BorderSide(color: Color(0xFFE2B85D), width: 2)),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.30), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFE2B85D))),
              child: Row(children: <Widget>[const Text('OKOK', style: TextStyle(color: Color(0xFFFFD477), fontWeight: FontWeight.w900)), const SizedBox(width: 8), Text('$score', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900))]),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClassicGameplayPainter extends CustomPainter {
  const _ClassicGameplayPainter({required this.columns, required this.rows, required this.snake, required this.food, required this.direction});

  final int columns;
  final int rows;
  final List<ClassicPoint> snake;
  final ClassicPoint food;
  final ClassicDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF73A54A));
    final cw = size.width / columns;
    final ch = size.height / rows;

    final grid = Paint()..color = const Color(0xFF91BC62).withValues(alpha: 0.45)..strokeWidth = 1;
    for (var c = 0; c <= columns; c++) {
      final x = c * cw;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var r = 0; r <= rows; r++) {
      final y = r * ch;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final foodCenter = Offset((food.x + 0.5) * cw, (food.y + 0.5) * ch);
    _drawOkok(canvas, foodCenter, math.min(cw, ch) * 0.58);

    final points = snake.map((p) => Offset((p.x + 0.5) * cw, (p.y + 0.5) * ch)).toList(growable: false);
    if (points.isEmpty) return;

    final width = math.min(cw, ch) * 0.74;
    if (points.length > 1) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (var i = 1; i < points.length; i++) {
        final from = points[i - 1];
        final to = points[i];
        final middle = Offset((from.dx + to.dx) / 2, (from.dy + to.dy) / 2);
        path.quadraticBezierTo(from.dx, from.dy, middle.dx, middle.dy);
      }
      canvas.drawPath(path, Paint()..color = const Color(0xFF0A4949)..style = PaintingStyle.stroke..strokeWidth = width * 1.12..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round);
      canvas.drawPath(path, Paint()..color = const Color(0xFF126D68)..style = PaintingStyle.stroke..strokeWidth = width..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round);
      for (var i = 1; i < points.length - 1; i++) {
        canvas.drawCircle(points[i], width * 0.18, Paint()..color = const Color(0xFFE0B84B).withValues(alpha: 0.72));
      }
    }

    final head = points.first;
    final angle = switch (direction) {
      ClassicDirection.up => -math.pi / 2,
      ClassicDirection.down => math.pi / 2,
      ClassicDirection.left => math.pi,
      ClassicDirection.right => 0.0,
    };
    canvas.save();
    canvas.translate(head.dx, head.dy);
    canvas.rotate(angle);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: width * 1.75, height: width * 1.28), Paint()..color = const Color(0xFF126D68));
    canvas.drawOval(Rect.fromCenter(center: const Offset(-2, -4), width: width * 1.55, height: width * 0.52), Paint()..color = const Color(0xFF55C5A0).withValues(alpha: 0.70));
    for (final eyeY in <double>[-width * 0.30, width * 0.30]) {
      canvas.drawCircle(Offset(width * 0.48, eyeY), width * 0.16, Paint()..color = Colors.white);
      canvas.drawCircle(Offset(width * 0.54, eyeY), width * 0.08, Paint()..color = const Color(0xFF163F55));
    }
    canvas.restore();
  }

  void _drawOkok(Canvas canvas, Offset center, double size) {
    canvas.drawOval(Rect.fromCenter(center: center + Offset(0, size * 0.42), width: size * 1.55, height: size * 0.48), Paint()..color = const Color(0xFF5B351F));
    canvas.drawOval(Rect.fromCenter(center: center, width: size * 1.35, height: size * 1.05), Paint()..color = const Color(0xFFB56A35));
    canvas.drawOval(Rect.fromCenter(center: center, width: size * 1.05, height: size * 0.78), Paint()..color = const Color(0xFF7F9A33));
    for (var i = 0; i < 7; i++) {
      final angle = i * math.pi * 2 / 7;
      canvas.drawCircle(center + Offset(math.cos(angle) * size * 0.34, math.sin(angle) * size * 0.27), size * 0.09, Paint()..color = const Color(0xFFD5A15A));
    }
  }

  @override
  bool shouldRepaint(covariant _ClassicGameplayPainter oldDelegate) => true;
}

class _DirectionPad extends StatelessWidget {
  const _DirectionPad({required this.onDirection});

  final ValueChanged<ClassicDirection> onDirection;

  Widget _button({required IconData icon, required ClassicDirection direction, required Alignment alignment}) {
    return Align(
      alignment: alignment,
      child: SizedBox(
        width: 56,
        height: 56,
        child: Material(
          color: const Color(0xFF5B351F),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: Color(0xFFE2B85D), width: 2),
          ),
          child: InkWell(
            customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            onTap: () => onDirection(direction),
            child: Icon(icon, color: const Color(0xFFFFD477), size: 34),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 176,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          _button(icon: Icons.keyboard_arrow_up_rounded, direction: ClassicDirection.up, alignment: Alignment.topCenter),
          _button(icon: Icons.keyboard_arrow_down_rounded, direction: ClassicDirection.down, alignment: Alignment.bottomCenter),
          _button(icon: Icons.keyboard_arrow_left_rounded, direction: ClassicDirection.left, alignment: Alignment.centerLeft),
          _button(icon: Icons.keyboard_arrow_right_rounded, direction: ClassicDirection.right, alignment: Alignment.centerRight),
          Container(width: 52, height: 52, decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF243F20).withValues(alpha: 0.95), border: Border.all(color: const Color(0xFFD6C58B), width: 2))),
        ],
      ),
    );
  }
}
