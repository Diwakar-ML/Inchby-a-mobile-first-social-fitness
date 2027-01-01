import 'package:material_ui/material_ui.dart';
import '../services/pose_rep_engine.dart';
import '../theme/inchby_theme.dart';

/// Glowing #B7FF00 skeletal wireframe & joint dots overlaid on the live CameraPreview.
class PoseOverlayPainter extends CustomPainter {
  const PoseOverlayPainter({
    required this.landmarks,
    required this.imageSize,
    this.mirrorHorizontal = true,
  });

  final Map<LandmarkId, PosePoint> landmarks;
  final Size imageSize;
  final bool mirrorHorizontal;

  static const List<(LandmarkId, LandmarkId)> _bones = [
    (LandmarkId.leftShoulder, LandmarkId.rightShoulder),
    (LandmarkId.leftShoulder, LandmarkId.leftElbow),
    (LandmarkId.leftElbow, LandmarkId.leftWrist),
    (LandmarkId.rightShoulder, LandmarkId.rightElbow),
    (LandmarkId.rightElbow, LandmarkId.rightWrist),
    (LandmarkId.leftShoulder, LandmarkId.leftHip),
    (LandmarkId.rightShoulder, LandmarkId.rightHip),
    (LandmarkId.leftHip, LandmarkId.rightHip),
    (LandmarkId.leftHip, LandmarkId.leftKnee),
    (LandmarkId.leftKnee, LandmarkId.leftAnkle),
    (LandmarkId.rightHip, LandmarkId.rightKnee),
    (LandmarkId.rightKnee, LandmarkId.rightAnkle),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (landmarks.isEmpty || imageSize.width <= 0 || imageSize.height <= 0) {
      return;
    }

    Offset mapPoint(PosePoint p) {
      final nx = mirrorHorizontal ? 1.0 - (p.x / imageSize.width) : (p.x / imageSize.width);
      final ny = p.y / imageSize.height;
      return Offset(nx * size.width, ny * size.height);
    }

    final glowPaint = Paint()
      ..color = InchbyColors.accent.withValues(alpha: 0.28)
      ..strokeWidth = 7.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final bonePaint = Paint()
      ..color = InchbyColors.accent.withValues(alpha: 0.92)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (final (aId, bId) in _bones) {
      final a = landmarks[aId];
      final b = landmarks[bId];
      if (a == null || b == null || a.likelihood < 0.3 || b.likelihood < 0.3) {
        continue;
      }
      final p1 = mapPoint(a);
      final p2 = mapPoint(b);
      canvas.drawLine(p1, p2, glowPaint);
      canvas.drawLine(p1, p2, bonePaint);
    }

    final dotFill = Paint()..color = InchbyColors.accent;
    final dotCore = Paint()..color = InchbyColors.textPrimary;

    for (final pt in landmarks.values) {
      if (pt.likelihood < 0.3) continue;
      final offset = mapPoint(pt);
      canvas.drawCircle(offset, 5.5, dotFill);
      canvas.drawCircle(offset, 2.3, dotCore);
    }
  }

  @override
  bool shouldRepaint(covariant PoseOverlayPainter oldDelegate) =>
      oldDelegate.landmarks != landmarks || oldDelegate.imageSize != imageSize;
}
