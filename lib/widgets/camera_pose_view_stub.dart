import 'package:material_ui/material_ui.dart';
import '../data/stride_config.dart';
import '../theme/inchby_theme.dart';

/// Web / desktop / unsupported-camera graceful fallback for Camera AI mode.
class CameraPoseView extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: InchbyColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: InchbyColors.cardBorder),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: InchbyColors.accent.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(color: InchbyColors.accent.withValues(alpha: 0.35)),
            ),
            child: const Icon(
              Icons.videocam_outlined,
              color: InchbyColors.accent,
              size: 26,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'On-device ML Kit Pose runs on Android & iOS',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: InchbyColors.textPrimary,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Zero cloud video upload. Switch to Tap & Timer right here for full rep counting, timer, and Ghost Pacer.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: InchbyColors.textSecondary,
                  height: 1.4,
                ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: onRequestFallback,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: InchbyColors.accent.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: InchbyColors.accent.withValues(alpha: 0.45)),
              ),
              child: Text(
                'Switch to Tap & Timer',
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
}
