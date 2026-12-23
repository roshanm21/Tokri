import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class TinyPieChart extends StatelessWidget {
  const TinyPieChart({
    super.key,
    required this.values,
    this.size = 96,
  });

  final List<double> values;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final radius = (size / 2) - 4;
    return Semantics(
      label: 'Monthly spending, expected total, and savings breakdown',
      child: SizedBox(
        key: const Key('spent-month-pie'),
        width: size,
        height: size,
        child: CustomPaint(
          painter: _TinyPiePainter(
            values: values,
            radius: radius,
            colors: const [
                Color.fromARGB(255, 91, 181, 255),   // Total spent
                Color.fromARGB(255, 125, 255, 130),  // Saved money
                Color.fromARGB(255, 25, 152, 0),
            ],
            emptyColor: colorScheme.outlineVariant,
          ),
        ),
      ),
    );
  }
}

class _TinyPiePainter extends CustomPainter {
  const _TinyPiePainter({
    required this.values,
    required this.radius,
    required this.colors,
    required this.emptyColor,
  });

  final List<double> values;
  final double radius;
  final List<Color> colors;
  final Color emptyColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: radius,
    );
    final positiveValues =
        values.where((value) => value.isFinite && value > 0).toList();
    final total = positiveValues.fold<double>(0, (sum, value) => sum + value);
    if (total == 0) {
      canvas.drawCircle(
        rect.center,
        rect.width / 2,
        Paint()
          ..color = emptyColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
      return;
    }

    var startAngle = -math.pi / 2;
    for (var index = 0; index < positiveValues.length; index++) {
      final sweepAngle = positiveValues[index] / total * math.pi * 2;
      canvas.drawArc(
        rect,
        startAngle,
        sweepAngle,
        true,
        Paint()..color = colors[index % colors.length],
      );
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(_TinyPiePainter oldDelegate) {
    return !listEquals(oldDelegate.values, values) ||
        oldDelegate.radius != radius ||
        !listEquals(oldDelegate.colors, colors) ||
        oldDelegate.emptyColor != emptyColor;
  }
}