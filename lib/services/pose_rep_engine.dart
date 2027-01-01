import 'dart:math' as math;
import '../data/stride_config.dart';

/// Platform-agnostic 2D/3D pose landmark used by the pure Dart kinematic engine.
class PosePoint {
  const PosePoint({
    required this.x,
    required this.y,
    this.z = 0.0,
    this.likelihood = 1.0,
  });

  final double x;
  final double y;
  final double z;
  final double likelihood;

  PosePoint lerp(PosePoint other, double t) => PosePoint(
        x: x + (other.x - x) * t,
        y: y + (other.y - y) * t,
        z: z + (other.z - z) * t,
        likelihood: likelihood + (other.likelihood - likelihood) * t,
      );

  double distanceTo(PosePoint other) {
    final dx = x - other.x;
    final dy = y - other.y;
    return math.sqrt(dx * dx + dy * dy);
  }
}

enum LandmarkId {
  nose,
  leftShoulder,
  rightShoulder,
  leftElbow,
  rightElbow,
  leftWrist,
  rightWrist,
  leftHip,
  rightHip,
  leftKnee,
  rightKnee,
  leftAnkle,
  rightAnkle,
}

enum RepPhase { up, down }

class PoseRepUpdate {
  const PoseRepUpdate({
    required this.reps,
    required this.phase,
    required this.didCountRep,
    required this.angleDegrees,
    this.cue,
  });

  final int reps;
  final RepPhase phase;
  final bool didCountRep;
  final double angleDegrees;
  final String? cue;
}

/// Pure Dart kinematic pose rep counter:
/// - Normalizes coordinates relative to torso length (shoulder-to-hip) for distance robustness
/// - Applies EMA smoothing + velocity spike clamping
/// - Runs hysteresis UP -> DOWN -> UP state machines for squat, pushup, and reach
/// - Emits calm supportive rep-level cues with a 3,000 ms cooldown
class PoseRepEngine {
  PoseRepEngine({
    required this.mode,
    this.emaAlpha = 0.38,
    this.maxPointStepPerFrame = 0.65,
    this.cueCooldownMs = 3000,
  });

  PoseMode mode;
  final double emaAlpha;
  final double maxPointStepPerFrame;
  final int cueCooldownMs;

  final Map<LandmarkId, PosePoint> _smoothed = {};
  int _reps = 0;
  RepPhase _phase = RepPhase.up;
  int _lastCueTimestampMs = -100000;
  double _minCycleAngle = 180.0;
  double _maxCycleAngle = 0.0;
  bool _hasEnteredDown = false;

  int get reps => _reps;
  RepPhase get phase => _phase;

  void reset({PoseMode? nextMode}) {
    if (nextMode != null) mode = nextMode;
    _smoothed.clear();
    _reps = 0;
    _phase = RepPhase.up;
    _lastCueTimestampMs = -100000;
    _minCycleAngle = 180.0;
    _maxCycleAngle = 0.0;
    _hasEnteredDown = false;
  }

  /// Computes joint angle (in degrees) at vertex `b` formed by segments `a-b` and `c-b`.
  static double jointAngleDegrees(PosePoint a, PosePoint b, PosePoint c) {
    final bax = a.x - b.x;
    final bay = a.y - b.y;
    final bcx = c.x - b.x;
    final bcy = c.y - b.y;
    final magA = math.sqrt(bax * bax + bay * bay);
    final magC = math.sqrt(bcx * bcx + bcy * bcy);
    if (magA < 1e-5 || magC < 1e-5) return 180.0;
    final cosAngle = ((bax * bcx + bay * bcy) / (magA * magC)).clamp(-1.0, 1.0);
    return math.acos(cosAngle) * (180.0 / math.pi);
  }

  /// Feeds one raw frame of landmarks and returns the updated rep count & calm cue.
  PoseRepUpdate processFrame(
    Map<LandmarkId, PosePoint> raw, {
    required int timestampMs,
  }) {
    final normalized = _normalizeByTorso(raw);
    if (normalized.isEmpty) {
      return PoseRepUpdate(
        reps: _reps,
        phase: _phase,
        didCountRep: false,
        angleDegrees: 0,
      );
    }

    // Apply spike clamping + EMA smoothing
    for (final entry in normalized.entries) {
      final prev = _smoothed[entry.key];
      if (prev == null) {
        _smoothed[entry.key] = entry.value;
      } else {
        final clamped = _clampVelocity(prev, entry.value);
        _smoothed[entry.key] = prev.lerp(clamped, emaAlpha);
      }
    }

    final angle = _computePrimaryAngle();
    if (angle == null) {
      return PoseRepUpdate(
        reps: _reps,
        phase: _phase,
        didCountRep: false,
        angleDegrees: 0,
      );
    }

    bool counted = false;
    String? cue;

    switch (mode) {
      case PoseMode.squat:
        // Hip-knee-ankle angle: standing ~165-178°, bottom ~75-115°
        if (_phase == RepPhase.up) {
          _minCycleAngle = math.min(_minCycleAngle, angle);
          if (angle <= 116) {
            _phase = RepPhase.down;
            _hasEnteredDown = true;
            _minCycleAngle = angle;
          }
        } else {
          _minCycleAngle = math.min(_minCycleAngle, angle);
          if (angle >= 156 && _hasEnteredDown) {
            _phase = RepPhase.up;
            _hasEnteredDown = false;
            _reps += 1;
            counted = true;
            cue = _emitCue(
              timestampMs,
              _minCycleAngle > 102
                  ? 'Smooth rep! Try bending a touch deeper next rep.'
                  : 'Smooth control — +4 m forward!',
            );
            _minCycleAngle = 180.0;
          }
        }
      case PoseMode.pushup:
        // Shoulder-elbow-wrist angle: plank/wall start ~160-175°, bent ~70-108°
        if (_phase == RepPhase.up) {
          if (angle <= 112) {
            _phase = RepPhase.down;
            _hasEnteredDown = true;
            _minCycleAngle = angle;
          }
        } else {
          _minCycleAngle = math.min(_minCycleAngle, angle);
          if (angle >= 152 && _hasEnteredDown) {
            _phase = RepPhase.up;
            _hasEnteredDown = false;
            _reps += 1;
            counted = true;
            cue = _emitCue(
              timestampMs,
              _minCycleAngle > 98
                  ? 'Nice rhythm — bend elbows a hair more when comfy.'
                  : 'Steady press — +4 m forward!',
            );
            _minCycleAngle = 180.0;
          }
        }
      case PoseMode.reach:
        // Wrist-shoulder-hip elevation angle: arms down ~20-45°, overhead ~135-175°
        if (_phase == RepPhase.up) {
          if (angle >= 130) {
            _phase = RepPhase.down; // Peak overhead hold
            _hasEnteredDown = true;
            _maxCycleAngle = angle;
          }
        } else {
          _maxCycleAngle = math.max(_maxCycleAngle, angle);
          if (angle <= 58 && _hasEnteredDown) {
            _phase = RepPhase.up;
            _hasEnteredDown = false;
            _reps += 1;
            counted = true;
            cue = _emitCue(
              timestampMs,
              _maxCycleAngle < 145
                  ? 'Gentle flow — reach a touch taller next rep!'
                  : 'Full reach — +4 m forward!',
            );
            _maxCycleAngle = 0.0;
          }
        }
    }

    return PoseRepUpdate(
      reps: _reps,
      phase: _phase,
      didCountRep: counted,
      angleDegrees: angle,
      cue: cue,
    );
  }

  String? _emitCue(int timestampMs, String text) {
    if (timestampMs - _lastCueTimestampMs < cueCooldownMs) return null;
    _lastCueTimestampMs = timestampMs;
    return text;
  }

  PosePoint _clampVelocity(PosePoint prev, PosePoint next) {
    final dist = prev.distanceTo(next);
    if (dist <= maxPointStepPerFrame || dist < 1e-5) return next;
    final ratio = maxPointStepPerFrame / dist;
    return PosePoint(
      x: prev.x + (next.x - prev.x) * ratio,
      y: prev.y + (next.y - prev.y) * ratio,
      z: prev.z + (next.z - prev.z) * ratio,
      likelihood: next.likelihood,
    );
  }

  Map<LandmarkId, PosePoint> _normalizeByTorso(Map<LandmarkId, PosePoint> raw) {
    final lShoulder = raw[LandmarkId.leftShoulder];
    final rShoulder = raw[LandmarkId.rightShoulder];
    final lHip = raw[LandmarkId.leftHip];
    final rHip = raw[LandmarkId.rightHip];

    final shoulderCenter = _midpoint(lShoulder, rShoulder);
    final hipCenter = _midpoint(lHip, rHip);
    if (shoulderCenter == null || hipCenter == null) {
      return raw;
    }

    final torso = shoulderCenter.distanceTo(hipCenter);
    if (torso < 1e-4) return raw;

    return raw.map((key, pt) => MapEntry(
          key,
          PosePoint(
            x: (pt.x - hipCenter.x) / torso,
            y: (pt.y - hipCenter.y) / torso,
            z: (pt.z - hipCenter.z) / torso,
            likelihood: pt.likelihood,
          ),
        ));
  }

  PosePoint? _midpoint(PosePoint? a, PosePoint? b) {
    if (a != null && b != null) {
      return PosePoint(
        x: (a.x + b.x) * 0.5,
        y: (a.y + b.y) * 0.5,
        z: (a.z + b.z) * 0.5,
        likelihood: math.min(a.likelihood, b.likelihood),
      );
    }
    return a ?? b;
  }

  double? _computePrimaryAngle() {
    switch (mode) {
      case PoseMode.squat:
        return _bestAverageAngle(
          (LandmarkId.leftHip, LandmarkId.leftKnee, LandmarkId.leftAnkle),
          (LandmarkId.rightHip, LandmarkId.rightKnee, LandmarkId.rightAnkle),
        );
      case PoseMode.pushup:
        return _bestAverageAngle(
          (LandmarkId.leftShoulder, LandmarkId.leftElbow, LandmarkId.leftWrist),
          (LandmarkId.rightShoulder, LandmarkId.rightElbow, LandmarkId.rightWrist),
        );
      case PoseMode.reach:
        return _bestAverageAngle(
          (LandmarkId.leftWrist, LandmarkId.leftShoulder, LandmarkId.leftHip),
          (LandmarkId.rightWrist, LandmarkId.rightShoulder, LandmarkId.rightHip),
        );
    }
  }

  double? _bestAverageAngle(
    (LandmarkId, LandmarkId, LandmarkId) left,
    (LandmarkId, LandmarkId, LandmarkId) right,
  ) {
    final l = _tripletAngle(left);
    final r = _tripletAngle(right);
    if (l != null && r != null) return (l + r) * 0.5;
    return l ?? r;
  }

  double? _tripletAngle((LandmarkId, LandmarkId, LandmarkId) ids) {
    final a = _smoothed[ids.$1];
    final b = _smoothed[ids.$2];
    final c = _smoothed[ids.$3];
    if (a == null || b == null || c == null) return null;
    if (a.likelihood < 0.25 || b.likelihood < 0.25 || c.likelihood < 0.25) {
      return null;
    }
    return jointAngleDegrees(a, b, c);
  }
}
