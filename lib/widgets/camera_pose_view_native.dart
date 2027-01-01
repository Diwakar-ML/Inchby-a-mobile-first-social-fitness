import 'dart:io';
import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import '../data/stride_config.dart';
import '../services/pose_rep_engine.dart';
import '../theme/inchby_theme.dart';
import 'pose_overlay_painter.dart';

/// Native Android & iOS on-device camera preview with ML Kit Pose Detection
/// and glowing #B7FF00 skeletal wireframe overlay.
class CameraPoseView extends StatefulWidget {
  const CameraPoseView({
    super.key,
    required this.poseMode,
    required this.onRepCounted,
    required this.onCue,
    required this.onRequestFallback,
  });

  final PoseMode poseMode;
  final ValueChanged<int> onRepCounted;
  final ValueChanged<String> onCue;
  final VoidCallback onRequestFallback;

  @override
  State<CameraPoseView> createState() => _CameraPoseViewState();
}

class _CameraPoseViewState extends State<CameraPoseView> {
  CameraController? _cameraController;
  PoseDetector? _poseDetector;
  late PoseRepEngine _engine;

  bool _initializing = true;
  bool _processingFrame = false;
  String? _errorMessage;
  Map<LandmarkId, PosePoint> _landmarks = const {};
  Size _imageSize = const Size(480, 640);

  @override
  void initState() {
    super.initState();
    _engine = PoseRepEngine(mode: widget.poseMode);
    _initCameraAndMlKit();
  }

  @override
  void didUpdateWidget(covariant CameraPoseView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.poseMode != widget.poseMode) {
      _engine.reset(nextMode: widget.poseMode);
    }
  }

  Future<void> _initCameraAndMlKit() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) {
          setState(() {
            _initializing = false;
            _errorMessage = 'No camera detected on this device.';
          });
        }
        return;
      }

      final front = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        front,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup:
            Platform.isAndroid ? ImageFormatGroup.nv21 : ImageFormatGroup.bgra8888,
      );

      await controller.initialize();
      final detector = PoseDetector(
        options: PoseDetectorOptions(
          mode: PoseDetectionMode.stream,
          model: PoseDetectionModel.base,
        ),
      );

      await controller.startImageStream(_onCameraFrame);

      if (!mounted) {
        await controller.dispose();
        await detector.close();
        return;
      }

      setState(() {
        _cameraController = controller;
        _poseDetector = detector;
        _initializing = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _initializing = false;
          _errorMessage =
              'Camera permission needed for on-device pose counting. Use Tap & Timer anytime.';
        });
      }
    }
  }

  Future<void> _onCameraFrame(CameraImage image) async {
    final detector = _poseDetector;
    final controller = _cameraController;
    if (detector == null || controller == null || _processingFrame) return;

    _processingFrame = true;
    try {
      final inputImage = _toInputImage(image, controller.description);
      if (inputImage == null) return;

      final poses = await detector.processImage(inputImage);
      if (!mounted || poses.isEmpty) return;

      final mapped = _mapLandmarks(poses.first);
      final update = _engine.processFrame(
        mapped,
        timestampMs: DateTime.now().millisecondsSinceEpoch,
      );

      setState(() {
        _landmarks = mapped;
        _imageSize = Size(image.height.toDouble(), image.width.toDouble());
      });

      if (update.didCountRep) {
        HapticFeedback.lightImpact();
        widget.onRepCounted(update.reps);
      }
      if (update.cue != null) {
        widget.onCue(update.cue!);
      }
    } catch (_) {
      // Gracefully drop malformed frames without crashing the session.
    } finally {
      _processingFrame = false;
    }
  }

  InputImage? _toInputImage(CameraImage image, CameraDescription camera) {
    final rotation = InputImageRotationValue.fromRawValue(camera.sensorOrientation);
    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (rotation == null || format == null || image.planes.isEmpty) return null;

    final allBytes = WriteBuffer();
    for (final plane in image.planes) {
      allBytes.putUint8List(plane.bytes);
    }

    return InputImage.fromBytes(
      bytes: allBytes.done().buffer.asUint8List(),
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );
  }

  Map<LandmarkId, PosePoint> _mapLandmarks(Pose pose) {
    PosePoint? pt(PoseLandmarkType type) {
      final l = pose.landmarks[type];
      if (l == null) return null;
      return PosePoint(x: l.x, y: l.y, z: l.z, likelihood: l.likelihood);
    }

    final result = <LandmarkId, PosePoint>{};
    final mapping = <LandmarkId, PoseLandmarkType>{
      LandmarkId.nose: PoseLandmarkType.nose,
      LandmarkId.leftShoulder: PoseLandmarkType.leftShoulder,
      LandmarkId.rightShoulder: PoseLandmarkType.rightShoulder,
      LandmarkId.leftElbow: PoseLandmarkType.leftElbow,
      LandmarkId.rightElbow: PoseLandmarkType.rightElbow,
      LandmarkId.leftWrist: PoseLandmarkType.leftWrist,
      LandmarkId.rightWrist: PoseLandmarkType.rightWrist,
      LandmarkId.leftHip: PoseLandmarkType.leftHip,
      LandmarkId.rightHip: PoseLandmarkType.rightHip,
      LandmarkId.leftKnee: PoseLandmarkType.leftKnee,
      LandmarkId.rightKnee: PoseLandmarkType.rightKnee,
      LandmarkId.leftAnkle: PoseLandmarkType.leftAnkle,
      LandmarkId.rightAnkle: PoseLandmarkType.rightAnkle,
    };

    for (final entry in mapping.entries) {
      final point = pt(entry.value);
      if (point != null) result[entry.key] = point;
    }
    return result;
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _poseDetector?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_initializing) {
      return const Center(
        child: CircularProgressIndicator(color: InchbyColors.accent),
      );
    }

    final controller = _cameraController;
    if (_errorMessage != null || controller == null || !controller.value.isInitialized) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: InchbyColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: InchbyColors.cardBorder),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.videocam_off_outlined, color: InchbyColors.textSecondary, size: 32),
            const SizedBox(height: 10),
            Text(
              _errorMessage ?? 'Camera unavailable.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: InchbyColors.textSecondary,
                  ),
            ),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: widget.onRequestFallback,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: InchbyColors.accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: InchbyColors.accent.withValues(alpha: 0.4)),
                ),
                child: Text(
                  'Use Tap & Timer',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: InchbyColors.accent,
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CameraPreview(controller),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.25),
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.45),
                ],
              ),
            ),
          ),
          CustomPaint(
            painter: PoseOverlayPainter(
              landmarks: _landmarks,
              imageSize: _imageSize,
            ),
          ),
        ],
      ),
    );
  }
}
