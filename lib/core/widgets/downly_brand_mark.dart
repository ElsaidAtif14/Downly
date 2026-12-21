import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Stitch Downly mark: a downward transfer arrow above a storage bar.
class DownlyBrandMark extends StatelessWidget {
  const DownlyBrandMark({super.key, this.size = 24, this.color = Colors.white});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _DownlyBrandMarkPainter(color)),
    );
  }
}

class DownlyBrandBadge extends StatelessWidget {
  const DownlyBrandBadge({
    super.key,
    required this.size,
    required this.radius,
    this.markSize,
    this.border,
    this.shadow,
  });

  final double size;
  final double radius;
  final double? markSize;
  final BoxBorder? border;
  final List<BoxShadow>? shadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.coralRed,
        borderRadius: BorderRadius.circular(radius),
        border: border,
        boxShadow: shadow,
      ),
      child: DownlyBrandMark(size: markSize ?? size * .55),
    );
  }
}

class _DownlyBrandMarkPainter extends CustomPainter {
  const _DownlyBrandMarkPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / 24;
    canvas.save();
    canvas.scale(scale);

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawLine(const Offset(12, 4.5), const Offset(12, 13.75), stroke);
    final arrow = Path()
      ..moveTo(8, 10.25)
      ..lineTo(12, 14.25)
      ..lineTo(16, 10.25);
    canvas.drawPath(arrow, stroke);

    final bar = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(5, 16.75, 14, 2.5),
        const Radius.circular(1.25),
      ),
      bar,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DownlyBrandMarkPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
