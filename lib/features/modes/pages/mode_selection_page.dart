import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

class ModeSelectionPage extends StatelessWidget {
  const ModeSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF173323),
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/fonts/fondBackground.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF102719).withValues(alpha: 0.12),
                    const Color(0xFF102719).withValues(alpha: 0.05),
                    const Color(0xFF102719).withValues(alpha: 0.72),
                  ],
                ),
              ),
            ),
            Column(
              children: [
                const _ModeSelectionHeader(),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final spacing = constraints.maxHeight < 650 ? 10.0 : 16.0;
                      return SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(18, 14, 18, 20 + spacing),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight - 34,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _ModeSelectionCard(
                                title: 'MODE CLASSIQUE',
                                subtitle: "Entre deux plats d’okok",
                                assetPath: 'assets/images/classique.png',
                                accent: const Color(0xFFDDAF42),
                                onTap: () => context.go('/classic'),
                              ),
                              SizedBox(height: spacing),
                              _ModeSelectionCard(
                                title: 'MODE HISTOIRE',
                                subtitle: 'Tout pour mon gars biologique',
                                assetPath: 'assets/images/histoire.png',
                                accent: const Color(0xFFE47778),
                                onTap: () => context.go('/story'),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeSelectionHeader extends StatelessWidget {
  const _ModeSelectionHeader();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 92,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: Container(
              margin: const EdgeInsets.only(top: 22),
              constraints: const BoxConstraints(maxWidth: 430),
              height: 58,
              decoration: BoxDecoration(
                color: const Color(0xFF5B351F),
                border: Border.all(color: const Color(0xFFE2B85D), width: 3),
                borderRadius: BorderRadius.circular(8),
                boxShadow: const [
                  BoxShadow(color: Colors.black54, blurRadius: 8, offset: Offset(0, 5)),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: _WoodPatternPainter()),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 52),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'CHOISIR UN MODE',
                        maxLines: 1,
                        style: TextStyle(
                          color: Color(0xFFFFD477),
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                          shadows: [Shadow(color: Colors.black87, blurRadius: 3, offset: Offset(2, 3))],
                        ),
                      ),
                    ),
                  ),
                  const Positioned(top: -13, child: _BannerCrown()),
                ],
              ),
            ),
          ),
          Positioned(
            left: 14,
            top: 22,
            child: _BackButton(onTap: () => context.pop()),
          ),
        ],
      ),
    );
  }
}

class _BackButton extends StatefulWidget {
  const _BackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_BackButton> createState() => _BackButtonState();
}

class _BackButtonState extends State<_BackButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) {
        setState(() => _pressed = false);
        HapticFeedback.selectionClick();
        widget.onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        width: 58,
        height: 58,
        transform: Matrix4.translationValues(0, _pressed ? 3 : 0, 0),
        decoration: BoxDecoration(
          color: const Color(0xFF5B351F),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE2B85D), width: 3),
          boxShadow: [
            BoxShadow(
              color: Colors.black54,
              blurRadius: _pressed ? 3 : 8,
              offset: Offset(0, _pressed ? 2 : 5),
            ),
          ],
        ),
        child: const Icon(Icons.arrow_back_rounded, color: Color(0xFFFFD477), size: 34),
      ),
    );
  }
}

class _BannerCrown extends StatelessWidget {
  const _BannerCrown();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 30,
      decoration: const BoxDecoration(
        color: Color(0xFFE2B85D),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(6)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: const [
          Icon(Icons.park, color: Color(0xFF69452A), size: 18),
          Icon(Icons.park, color: Color(0xFF69452A), size: 24),
          Icon(Icons.park, color: Color(0xFF69452A), size: 18),
        ],
      ),
    );
  }
}

class _ModeSelectionCard extends StatefulWidget {
  const _ModeSelectionCard({
    required this.title,
    required this.subtitle,
    required this.assetPath,
    required this.accent,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String assetPath;
  final Color accent;
  final VoidCallback onTap;

  @override
  State<_ModeSelectionCard> createState() => _ModeSelectionCardState();
}

class _ModeSelectionCardState extends State<_ModeSelectionCard>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) {
        setState(() => _pressed = false);
        HapticFeedback.selectionClick();
        widget.onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: 520, minHeight: 225),
        transform: Matrix4.translationValues(0, _pressed ? 5 : 0, 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2B85D), width: 4),
          boxShadow: [
            BoxShadow(
              color: Colors.black54,
              blurRadius: _pressed ? 4 : 12,
              offset: Offset(0, _pressed ? 3 : 8),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: AspectRatio(
          aspectRatio: 1.85,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                widget.assetPath,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.none,
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Colors.black.withValues(alpha: 0.44),
                        Colors.transparent,
                        Colors.transparent,
                      ],
                      stops: const [0, 0.48, 1],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                top: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4A2818).withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: widget.accent, width: 2),
                      ),
                      child: Text(
                        widget.title,
                        style: const TextStyle(
                          color: Color(0xFFFFD477),
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE8B9).withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        widget.subtitle,
                        style: const TextStyle(
                          color: Color(0xFF4A2918),
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WoodPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF8A5935).withValues(alpha: 0.65)
      ..strokeWidth = 1.5;

    for (double y = 10; y < size.height; y += 12) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y + 2), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
