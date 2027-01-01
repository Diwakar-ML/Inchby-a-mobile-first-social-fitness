import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/inchby_theme.dart';

/// Animated #B7FF00 circular rep progress ring for Tap & Timer mode.
class RepRingPainter extends CustomPainter {
  const RepRingPainter({
    required this.progress,
    required this.ghostProgress,
    this.pulseFactor = 0.0,
  });

  final double progress;
  final double ghostProgress;
  final double pulseFactor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide / 2) - 14;
    final rect = Rect.fromCircle(center: center, radius: radius);
    const startAngle = -math.pi / 2;

    // Subtle track ring
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10,
    );

    // Ghost pacer outer whisper arc
    if (ghostProgress > 0) {
      final ghostRect = Rect.fromCircle(center: center, radius: radius + 9);
      canvas.drawArc(
        ghostRect,
        startAngle,
        math.pi * 2 * ghostProgress.clamp(0.0, 1.0),
        false,
        Paint()
          ..color = InchbyColors.textSecondary.withValues(alpha: 0.34)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round,
      );
    }

    // Active glow arc
    final sweep = math.pi * 2 * progress.clamp(0.0, 1.0);
    if (sweep > 0.01) {
      canvas.drawArc(
        rect,
        startAngle,
        sweep,
        false,
        Paint()
          ..color = InchbyColors.accent.withValues(alpha: 0.24 + pulseFactor * 0.22)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 18 + pulseFactor * 5
          ..strokeCap = StrokeCap.round,
      );

      canvas.drawArc(
        rect,
        startAngle,
        sweep,
        false,
        Paint()
          ..color = InchbyColors.accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10
          ..strokeCap = StrokeCap.round,
      );

      // Glowing tip dot
      final tipAngle = startAngle + sweep;
      final tip = Offset(
        center.dx + math.cos(tipAngle) * radius,
        center.dy + math.sin(tipAngle) * radius,
      );
      canvas.drawCircle(
        tip,
        6.5,
        Paint()..color = InchbyColors.textPrimary,
      );
      canvas.drawCircle(
        tip,
        3.5,
        Paint()..color = InchbyColors.accentInk,
      );
    }
  }

  @override
  bool shouldRepaint(covariant RepRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.ghostProgress != ghostProgress ||
      oldDelegate.pulseFactor != pulseFactor;
}
