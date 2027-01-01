import 'dart:math' as math;
import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import '../data/stride_config.dart';
import '../theme/inchby_theme.dart';

/// Illustrated topographic contour canvas & sinuous Sunrise Ridge expedition path.
class TrailMapCanvas extends StatelessWidget {
  const TrailMapCanvas({
    super.key,
    required this.totalMeters,
    required this.gates,
    required this.crew,
    this.height = 250,
  });

  final int totalMeters;
  final List<CoopGate> gates;
  final List<CrewMember> crew;
  final double height;

  @override
  Widget build(BuildContext context) {
    final targetProgress = (totalMeters / kWeeklyTrailGoal).clamp(0.0, 1.0);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: targetProgress),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, animatedProgress, _) {
        return SizedBox(
          width: double.infinity,
          height: height,
          child: CustomPaint(
            painter: _TrailMapPainter(
              progress: animatedProgress,
              totalMeters: totalMeters,
              gates: gates,
              crew: crew,
            ),
          ),
        );
      },
    );
  }
}

class _TrailMapPainter extends CustomPainter {
  const _TrailMapPainter({
    required this.progress,
    required this.totalMeters,
    required this.gates,
    required this.crew,
  });

  final double progress;
  final int totalMeters;
  final List<CoopGate> gates;
  final List<CrewMember> crew;

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Subtle dark topographic contour lines
    final contourPaint = Paint()
      ..color = InchbyColors.accent.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (var i = 0; i < 6; i++) {
      final path = Path();
      final baseY = size.height * (0.14 + i * 0.145);
      path.moveTo(-10, baseY);
      for (double x = 0; x <= size.width + 20; x += 18) {
        final wave = math.sin((x / size.width) * math.pi * 2.2 + i * 0.9) * (9 + i * 1.5);
        path.lineTo(x, baseY + wave);
      }
      canvas.drawPath(path, contourPaint);
    }

    // 2. Sinuous ridge trail from bottom-left (0 m) to top-right (2,400 m Summit)
    final path = Path()
      ..moveTo(size.width * 0.10, size.height * 0.80)
      ..cubicTo(
        size.width * 0.24,
        size.height * 0.78,
        size.width * 0.24,
        size.height * 0.56,
        size.width * 0.42,
        size.height * 0.56,
      )
      ..cubicTo(
        size.width * 0.60,
        size.height * 0.56,
        size.width * 0.56,
        size.height * 0.30,
        size.width * 0.76,
        size.height * 0.30,
      )
      ..cubicTo(
        size.width * 0.84,
        size.height * 0.30,
        size.width * 0.86,
        size.height * 0.20,
        size.width * 0.90,
        size.height * 0.18,
      );

    final metric = path.computeMetrics().first;
    final totalLen = metric.length;

    // Inactive dashed ridge track
    _drawDashedPath(
      canvas,
      metric,
      totalLen,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.16)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round,
    );

    // Active glowing #B7FF00 trail progress stroke
    final activeLen = totalLen * progress.clamp(0.0, 1.0);
    if (activeLen > 2) {
      final activePath = metric.extractPath(0, activeLen);
      canvas.drawPath(
        activePath,
        Paint()
          ..color = InchbyColors.accent.withValues(alpha: 0.25)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10.0
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawPath(
        activePath,
        Paint()
          ..color = InchbyColors.accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round,
      );
    }

    // 3. Draw Co-op Gate nodes & labels
    for (var i = 0; i < gates.length; i++) {
      final gate = gates[i];
      final t = (gate.meters / kWeeklyTrailGoal).clamp(0.0, 1.0);
      final tangent = metric.getTangentForOffset(totalLen * t);
      if (tangent == null) continue;
      final pt = tangent.position;
      final unlocked = gate.isUnlocked(totalMeters);
      final reached = gate.isReached(totalMeters);

      canvas.drawCircle(
        pt,
        reached ? 9 : 7,
        Paint()
          ..color = unlocked
              ? InchbyColors.accent
              : (reached ? InchbyColors.warmthAmber : InchbyColors.cardEnd),
      );
      canvas.drawCircle(
        pt,
        reached ? 9 : 7,
        Paint()
          ..color = unlocked
              ? InchbyColors.accent.withValues(alpha: 0.35)
              : Colors.white.withValues(alpha: 0.24)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );

      // Gate text label positioned cleanly away from curve
      final labelAbove = i.isOdd || i == gates.length - 1;
      final dyOffset = labelAbove ? -34.0 : 14.0;
      final dxShift = i == gates.length - 1 ? -46.0 : (i == 0 ? -12.0 : -32.0);
      final labelPos = Offset(
        (pt.dx + dxShift).clamp(6.0, size.width - 96.0),
        (pt.dy + dyOffset).clamp(4.0, size.height - 32.0),
      );

      final tp = TextPainter(
        text: TextSpan(
          text: '${gate.name}\n${gate.meters} m',
          style: TextStyle(
            color: reached ? InchbyColors.textPrimary : InchbyColors.textSecondary,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            height: 1.15,
            fontFeatures: InchbyTypography.tabular,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 94);
      tp.paint(canvas, labelPos);
    }

    // 4. Current live crew head pin
    final headTangent = metric.getTangentForOffset(activeLen.clamp(0.0, totalLen));
    if (headTangent != null) {
      final hp = headTangent.position;
      canvas.drawCircle(
        hp,
        17,
        Paint()..color = InchbyColors.accent.withValues(alpha: 0.22),
      );
      canvas.drawCircle(
        hp,
        8,
        Paint()..color = InchbyColors.accent,
      );
      canvas.drawCircle(
        hp,
        3.2,
        Paint()..color = InchbyColors.accentInk,
      );
    }

    // 5. Compact clustered friend initial pins near the crew head
    final offsets = [
      const Offset(-28, -22),
      const Offset(18, -26),
      const Offset(-24, 18),
      const Offset(22, 16),
    ];
    if (headTangent != null) {
      final base = headTangent.position;
      for (var i = 0; i < crew.length && i < 4; i++) {
        final member = crew[i];
        final pos = Offset(
          (base.dx + offsets[i].dx).clamp(16.0, size.width - 16.0),
          (base.dy + offsets[i].dy).clamp(16.0, size.height - 16.0),
        );
        canvas.drawCircle(
          pos,
          9.5,
          Paint()..color = InchbyColors.background,
        );
        canvas.drawCircle(
          pos,
          8.5,
          Paint()
            ..color = member.isUser
                ? InchbyColors.accent
                : InchbyColors.surfaceElevated,
        );
        canvas.drawCircle(
          pos,
          8.5,
          Paint()
            ..color = member.isUser
                ? InchbyColors.accent
                : Colors.white.withValues(alpha: 0.28)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.1,
        );
        final tp = TextPainter(
          text: TextSpan(
            text: member.avatarInitial,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              color: member.isUser
                  ? InchbyColors.accentInk
                  : InchbyColors.textPrimary,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(pos.dx - tp.width / 2, pos.dy - tp.height / 2));
      }
    }
  }

  void _drawDashedPath(
    Canvas canvas,
    PathMetric metric,
    double totalLen,
    Paint paint,
  ) {
    const dash = 7.0;
    const gap = 6.0;
    double d = 0.0;
    while (d < totalLen) {
      final end = (d + dash).clamp(0.0, totalLen);
      canvas.drawPath(metric.extractPath(d, end), paint);
      d += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _TrailMapPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.totalMeters != totalMeters ||
      oldDelegate.gates != gates;
}
