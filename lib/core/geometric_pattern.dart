import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// A faint lattice of eight-pointed stars drawn behind [child].
class GeometricPattern extends StatelessWidget {
  const GeometricPattern({super.key, this.child, this.opacity = 0.18});

  final Widget? child;
  final double opacity;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: CustomPaint(
      painter: _StarPainter(AppColors.gold.withValues(alpha: opacity)),
      child: child,
    ),
  );
}

class _StarPainter extends CustomPainter {
  const _StarPainter(this.color);

  static const _cell = 48.0;

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    // Neighbouring stars touch at their points.
    const outer = _cell / 2;
    final inner = outer * math.cos(math.pi / 4) / math.cos(math.pi / 8);
    final path = Path();
    for (var y = 0.0; y < size.height + outer; y += _cell) {
      for (var x = 0.0; x < size.width + outer; x += _cell) {
        for (var i = 0; i < 16; i++) {
          final radius = i.isEven ? outer : inner;
          final angle = i * math.pi / 8;
          final dx = x + radius * math.cos(angle);
          final dy = y + radius * math.sin(angle);
          i == 0 ? path.moveTo(dx, dy) : path.lineTo(dx, dy);
        }
        path.close();
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_StarPainter old) => old.color != color;
}

/// A small eight-pointed star, marking a heading.
class StarMark extends StatelessWidget {
  const StarMark({super.key, this.size = 14});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: const DecoratedBox(
      decoration: ShapeDecoration(
        color: AppColors.gold,
        shape: StarBorder(points: 8, innerRadiusRatio: 0.76),
      ),
    ),
  );
}
