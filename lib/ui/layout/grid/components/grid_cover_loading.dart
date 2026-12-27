import 'package:flutter/material.dart';

/// The same 20 dp wave dots as LoadingWidget, painted without rebuilding
/// three animated widget trees for every cover on every scroll frame.
class GridCoverLoading extends StatefulWidget {
  const GridCoverLoading({
    super.key,
    required this.width,
    required this.height,
  });

  final double width;
  final double height;

  @override
  State<GridCoverLoading> createState() => _GridCoverLoadingState();
}

class _GridCoverLoadingState extends State<GridCoverLoading>
    with SingleTickerProviderStateMixin {
  late final _phase = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _phase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: widget.width,
    height: widget.height,
    child: Center(
      child: RepaintBoundary(
        child: CustomPaint(
          size: const Size.square(20),
          painter: _WaveDotsPainter(_phase, Directionality.of(context)),
        ),
      ),
    ),
  );
}

class _WaveDotsPainter extends CustomPainter {
  _WaveDotsPainter(this.phase, this.direction) : super(repaint: phase);

  final Animation<double> phase;
  final TextDirection direction;
  final _paint = Paint()..color = Colors.grey;

  @override
  void paint(Canvas canvas, Size size) {
    // Each dot rises for 38% of the cycle and falls half a cycle later.
    for (var i = 0; i < 3; i++) {
      final t = phase.value - (2 - i) * 0.06;
      final lift = (t <= 0.38 ? t / 0.38 : (0.88 - t) / 0.38).clamp(0.0, 1.0);
      final column = direction == TextDirection.ltr ? i : 2 - i;
      canvas.drawCircle(Offset(2.0 + column * 8, 10 - 2.5 * lift), 2, _paint);
    }
  }

  @override
  bool shouldRepaint(_WaveDotsPainter old) =>
      phase != old.phase || direction != old.direction;
}
