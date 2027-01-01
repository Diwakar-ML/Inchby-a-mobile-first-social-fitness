import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../data/indian_foods.dart';
import '../theme/inchby_theme.dart';

/// Animated 4-quadrant Plate Balance Ring inspired by ICMR-NIN 2024 food groups.
class PlateBalanceRing extends StatelessWidget {
  const PlateBalanceRing({
    super.key,
    required this.coveredPillars,
    this.size = 186,
  });

  final Set<PlatePillar> coveredPillars;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: 1),
            duration: const Duration(milliseconds: 350),
            builder: (context, _, _) => CustomPaint(
              size: Size.square(size),
              painter: _PlateRingPainter(coveredPillars: coveredPillars),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${coveredPillars.length}/4',
                style: InchbyTypography.metric(
                  Theme.of(context).textTheme,
                  size: 38,
                  color: coveredPillars.isNotEmpty
                      ? InchbyColors.accent
                      : InchbyColors.textPrimary,
                ),
              ),
              Text(
                'pillars lit',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: InchbyColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PlateRingPainter extends CustomPainter {
  const _PlateRingPainter({required this.coveredPillars});

  final Set<PlatePillar> coveredPillars;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide / 2) - 14;
    final rect = Rect.fromCircle(center: center, radius: radius);

    const gapRad = 0.16;
    const sweepRad = (math.pi * 2 / 4) - gapRad;
    final ordered = PlatePillar.values;

    for (var i = 0; i < ordered.length; i++) {
      final start = -math.pi / 2 + (i * math.pi / 2) + (gapRad / 2);
      final lit = coveredPillars.contains(ordered[i]);

      if (lit) {
        canvas.drawArc(
          rect,
          start,
          sweepRad,
          false,
          Paint()
            ..color = InchbyColors.accent.withValues(alpha: 0.24)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 24
            ..strokeCap = StrokeCap.round,
        );
      }

      canvas.drawArc(
        rect,
        start,
        sweepRad,
        false,
        Paint()
          ..color = lit
              ? InchbyColors.accent
              : Colors.white.withValues(alpha: 0.10)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 14
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PlateRingPainter oldDelegate) =>
      oldDelegate.coveredPillars.length != coveredPillars.length ||
      !oldDelegate.coveredPillars.containsAll(coveredPillars);
}
