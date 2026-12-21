import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class TinyPieChart extends StatelessWidget {
  const TinyPieChart({
    super.key,
    required this.values,
  });

  final List<double> values;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Today spending breakdown',
      child: SizedBox(
        key: const Key('spent-today-pie'),
        width: 40,
        height: 40,
        child: CustomPaint(
          painter: _TinyPiePainter(
            values: values,
            colors: [
              colorScheme.primary,
              colorScheme.secondary,
              colorScheme.tertiary,
              colorScheme.error,
              colorScheme.primaryContainer,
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
    required this.colors,
    required this.emptyColor,
  });

  final List<double> values;
  final List<Color> colors;
  final Color emptyColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: 16,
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
          ..strokeWidth = 2,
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
        !listEquals(oldDelegate.colors, colors) ||
        oldDelegate.emptyColor != emptyColor;
  }
}
