import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/stride_config.dart';
import '../state/crew_notifier.dart';
import '../theme/inchby_theme.dart';
import '../widgets/camera_pose_view.dart';
import '../widgets/inchby_components.dart';
import '../widgets/rep_ring_painter.dart';
import 'trail_card_modal.dart';

/// Screen 3: Active Guided Workout Player supporting both on-device ML Kit Camera AI
/// and zero-crash Tap & Timer fallback with Ghost Pacer & floating `+4 m` micro-badges.
class MoveScreen extends ConsumerStatefulWidget {
  const MoveScreen({super.key});

  @override
  ConsumerState<MoveScreen> createState() => _MoveScreenState();
}

class _MoveScreenState extends ConsumerState<MoveScreen>
    with SingleTickerProviderStateMixin {
  int _exerciseIndex = 0;
  int _exerciseReps = 0;
  int _totalReps = 0;
  bool _cameraMode = false; // Default Tap & Timer for instant zero-permission interaction
  bool _timerRunning = false;
  int _elapsedSeconds = 0;
  Timer? _timer;
  String _latestCue = 'Move at your own calm pace — every rep counts +4 m.';
  final List<_FloatingBadge> _badges = [];
  int _badgeCounter = 0;
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _toggleTimer() {
    HapticFeedback.selectionClick();
    if (_timerRunning) {
      _timer?.cancel();
      setState(() => _timerRunning = false);
    } else {
      setState(() => _timerRunning = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() => _elapsedSeconds += 1);
      });
    }
  }

  void _addRep({int count = 1, String? cue}) {
    HapticFeedback.lightImpact();
    _pulseController.forward(from: 0);
    final id = ++_badgeCounter;
    setState(() {
      _exerciseReps += count;
      _totalReps += count;
      if (cue != null) _latestCue = cue;
      _badges.add(_FloatingBadge(id: id, label: '+${count * kMetersPerRep} m'));
    });
    Future.delayed(const Duration(milliseconds: 850), () {
      if (mounted) {
        setState(() => _badges.removeWhere((b) => b.id == id));
      }
    });
  }

  String _formatDuration(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _finishSession(List<ExerciseVariant> plan) {
    _timer?.cancel();
    final activeMinutes = _elapsedSeconds > 0
        ? (_elapsedSeconds / 60).ceil().clamp(1, 30)
        : (ref.read(crewProvider).comebackSparkActive ? kComebackSparkMinutes : 5);
    final effectiveReps = _totalReps > 0 ? _totalReps : 10;

    final summary = ref.read(crewProvider.notifier).finishWorkout(
          repsCompleted: effectiveReps,
          activeMinutes: activeMinutes,
          headlineMove: plan[_exerciseIndex % plan.length]
              .displayName(quietMode: ref.read(crewProvider).quietMode),
        );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TrailCardModal(summary: summary),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(crewProvider);
    final notifier = ref.read(crewProvider.notifier);
    final textTheme = Theme.of(context).textTheme;
    final plan = state.currentPlan;
    final move = plan[_exerciseIndex % plan.length];
    final moveName = move.displayName(quietMode: state.quietMode);
    final cues = move.displayCues(quietMode: state.quietMode);
    final targetReps = state.comebackSparkActive ? kComebackSparkReps : move.defaultReps;
    final progress = (_exerciseReps / targetReps).clamp(0.0, 1.0);
    final ghostProgress = ((_exerciseReps + 2) / targetReps).clamp(0.25, 1.0);
    final liveMeters = StrideMath.computeRawSessionMeters(
      repsCompleted: _totalReps,
      activeMinutes: (_elapsedSeconds / 60).floor(),
      comebackSpark: state.comebackSparkActive,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        InchbyDimens.screenHorizontalPadding,
        12,
        InchbyDimens.screenHorizontalPadding,
        104,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header: move name + level pill + Quiet Swap
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            moveName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: InchbyTypography.heading(textTheme, size: 19),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: InchbyColors.accent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            move.level.badge,
                            style: textTheme.labelSmall?.copyWith(
                              color: InchbyColors.accent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ghost: Meera (10 reps • 6:42 AM)',
                      style: textTheme.labelSmall?.copyWith(
                        color: InchbyColors.textSecondary,
                        fontFeatures: InchbyTypography.tabular,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InchbySmallPill(
                label: state.quietMode ? 'Quiet ✓' : 'Quiet Swap',
                outlined: !state.quietMode,
                onTap: notifier.toggleQuietMode,
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Segmented toggle: Camera AI | Tap & Timer
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: InchbyColors.cardBorder),
            ),
            child: Row(
              children: [
                _ModeSegment(
                  label: 'Camera AI',
                  icon: Icons.videocam_outlined,
                  active: _cameraMode,
                  onTap: () => setState(() => _cameraMode = true),
                ),
                _ModeSegment(
                  label: 'Tap & Timer',
                  icon: Icons.touch_app_outlined,
                  active: !_cameraMode,
                  onTap: () => setState(() => _cameraMode = false),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Center stage card
          Expanded(
            child: InchbyCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Top live telemetry strip
                  Row(
                    children: [
                      _MiniStat(label: 'Session', value: '+$liveMeters m'),
                      const Spacer(),
                      GestureDetector(
                        onTap: _toggleTimer,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: _timerRunning
                                ? InchbyColors.accent.withValues(alpha: 0.16)
                                : Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: _timerRunning
                                  ? InchbyColors.accent
                                  : InchbyColors.cardBorder,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _timerRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                size: 15,
                                color: _timerRunning
                                    ? InchbyColors.accent
                                    : InchbyColors.textPrimary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _formatDuration(_elapsedSeconds),
                                style: textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: _timerRunning
                                      ? InchbyColors.accent
                                      : InchbyColors.textPrimary,
                                  fontFeatures: InchbyTypography.tabular,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Stage body
                  Expanded(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (_cameraMode)
                          CameraPoseView(
                            poseMode: move.poseMode,
                            onRepCounted: (reps) => _addRep(count: 1),
                            onCue: (cue) => setState(() => _latestCue = cue),
                            onRequestFallback: () => setState(() => _cameraMode = false),
                          )
                        else
                          SingleChildScrollView(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                GestureDetector(
                                  onTap: () => _addRep(count: 1),
                                  child: AnimatedBuilder(
                                    animation: _pulseController,
                                    builder: (context, _) {
                                      final pulse = 1.0 - _pulseController.value;
                                      return SizedBox(
                                        width: 178,
                                        height: 178,
                                        child: CustomPaint(
                                          painter: RepRingPainter(
                                            progress: progress,
                                            ghostProgress: ghostProgress,
                                            pulseFactor: _pulseController.isAnimating
                                                ? pulse
                                                : 0.0,
                                          ),
                                          child: Center(
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  '$_exerciseReps',
                                                  style: InchbyTypography.heroNumber(
                                                    textTheme,
                                                    size: 54,
                                                  ),
                                                ),
                                                Text(
                                                  'of $targetReps reps',
                                                  style: textTheme.labelSmall?.copyWith(
                                                    color: InchbyColors.textSecondary,
                                                    fontFeatures: InchbyTypography.tabular,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  'TAP +1 REP',
                                                  style: textTheme.labelSmall?.copyWith(
                                                    color: InchbyColors.accent,
                                                    fontWeight: FontWeight.w800,
                                                    letterSpacing: 0.8,
                                                    fontSize: 10,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(height: 14),
                                // 3 crisp beginner form cues
                                ...cues.map(
                                  (cue) => Padding(
                                    padding: const EdgeInsets.only(bottom: 5),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Padding(
                                          padding: EdgeInsets.only(top: 5),
                                          child: Icon(
                                            Icons.circle,
                                            size: 5,
                                            color: InchbyColors.accent,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            cue,
                                            style: textTheme.bodySmall?.copyWith(
                                              color: InchbyColors.textSecondary,
                                              height: 1.3,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // Floating +4 m micro-badges
                        ..._badges.map(
                          (badge) => _AnimatedFloatBadge(
                            key: ValueKey(badge.id),
                            label: badge.label,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Rep-level calm cue chip + Next Exercise switch
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.04),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: InchbyColors.cardBorder),
                          ),
                          child: Text(
                            _latestCue,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelSmall?.copyWith(
                              color: InchbyColors.textPrimary.withValues(alpha: 0.88),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InchbySmallPill(
                        label: 'Next →',
                        outlined: true,
                        onTap: () {
                          setState(() {
                            _exerciseIndex = (_exerciseIndex + 1) % plan.length;
                            _exerciseReps = 0;
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Strictly ONE solid lime CTA
          InchbyPrimaryButton(
            label: 'Finish Session',
            icon: Icons.flag_rounded,
            onPressed: () => _finishSession(plan),
          ),
        ],
      ),
    );
  }
}

class _FloatingBadge {
  const _FloatingBadge({required this.id, required this.label});
  final int id;
  final String label;
}

class _AnimatedFloatBadge extends StatelessWidget {
  const _AnimatedFloatBadge({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 750),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) {
        return Transform.translate(
          offset: Offset(44, -20 - t * 62),
          child: Opacity(
            opacity: (1 - t).clamp(0.0, 1.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: InchbyColors.accent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                label,
                style: const TextStyle(
                  color: InchbyColors.accentInk,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ModeSegment extends StatelessWidget {
  const _ModeSegment({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? InchbyColors.surfaceElevated : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            border: active
                ? Border.all(color: InchbyColors.accent.withValues(alpha: 0.4))
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: active ? InchbyColors.accent : InchbyColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                      color: active ? InchbyColors.accent : InchbyColors.textSecondary,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label ',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: InchbyColors.textSecondary,
              ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: InchbyColors.accent,
                fontWeight: FontWeight.w800,
                fontFeatures: InchbyTypography.tabular,
              ),
        ),
      ],
    );
  }
}
