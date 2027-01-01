import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/stride_config.dart';
import '../state/crew_notifier.dart';
import '../theme/inchby_theme.dart';
import '../utils/baton_codec.dart';
import '../utils/share_helper.dart';
import '../widgets/inchby_components.dart';
import '../widgets/inchby_logo.dart';

/// Post-Workout Celebration & 9:16 Editorial Story Card Export wrapped in RepaintBoundary.
class TrailCardModal extends ConsumerStatefulWidget {
  const TrailCardModal({super.key, required this.summary});

  final SessionSummary summary;

  @override
  ConsumerState<TrailCardModal> createState() => _TrailCardModalState();
}

class _TrailCardModalState extends ConsumerState<TrailCardModal> {
  final GlobalKey _storyKey = GlobalKey();
  bool _exporting = false;

  Future<void> _exportStoryCard() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      final boundary =
          _storyKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final bytes = byteData.buffer.asUint8List();

      await ShareHelper.sharePngBytes(
        bytes: bytes,
        filename: 'inchby-trail-card.png',
        caption:
            'Showed up anyway on inchby. +${widget.summary.breakdown.rawMeters} m forward on $kWeeklyTrailName!',
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Trail card ready! Sharing is unavailable in this environment.'),
            backgroundColor: InchbyColors.surfaceElevated,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(crewProvider);
    final notifier = ref.read(crewProvider.notifier);
    final textTheme = Theme.of(context).textTheme;
    final s = widget.summary;
    final crewHandles = state.crew.map((m) => m.name).join(' • ');

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.92,
      ),
      decoration: const BoxDecoration(
        color: InchbyColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),

            Text(
              s.milestoneCleared != null
                  ? '${s.milestoneCleared} Reached!'
                  : 'Every rep moved the pin forward',
              textAlign: TextAlign.center,
              style: InchbyTypography.heading(textTheme, size: 22),
            ),
            const SizedBox(height: 6),
            Text(
              '+${s.breakdown.addedToSquad} m to $kWeeklyTrailName'
              '${s.breakdown.overflowToLedger > 0 ? " • +${s.breakdown.overflowToLedger} m banked to Forever Ledger" : ""}',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                color: InchbyColors.accent,
                fontWeight: FontWeight.w700,
                fontFeatures: InchbyTypography.tabular,
              ),
            ),

            const SizedBox(height: 14),

            // Animated pin advance progress bar
            TweenAnimationBuilder<double>(
              tween: Tween<double>(
                begin: (s.previousTrailMeters / kWeeklyTrailGoal).clamp(0.0, 1.0),
                end: (s.newTrailMeters / kWeeklyTrailGoal).clamp(0.0, 1.0),
              ),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (context, progress, _) {
                return Column(
                  children: [
                    InchbyProgressBar(progress: progress, height: 8),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${s.previousTrailMeters} m',
                          style: textTheme.labelSmall?.copyWith(
                            color: InchbyColors.textSecondary,
                            fontFeatures: InchbyTypography.tabular,
                          ),
                        ),
                        Text(
                          '${s.newTrailMeters} / $kWeeklyTrailGoal m',
                          style: textTheme.labelSmall?.copyWith(
                            color: InchbyColors.accent,
                            fontWeight: FontWeight.w800,
                            fontFeatures: InchbyTypography.tabular,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 18),

            // Sleek 9:16 Editorial Story Card preview wrapped in RepaintBoundary
            Center(
              child: SizedBox(
                width: 244,
                child: RepaintBoundary(
                  key: _storyKey,
                  child: AspectRatio(
                    aspectRatio: 9 / 16,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const RadialGradient(
                        center: Alignment(0, -0.85),
                        radius: 1.15,
                        colors: [Color(0xFF152414), InchbyColors.background],
                      ),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: InchbyColors.accent.withValues(alpha: 0.42),
                        width: 1.2,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const InchbyWordmark(fontSize: 17),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: InchbyColors.accent.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                s.wasComebackSpark ? 'SPARK ⚡' : 'SHOWED UP',
                                style: const TextStyle(
                                  color: InchbyColors.accent,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          'Showed Up Anyway',
                          style: textTheme.labelMedium?.copyWith(
                            color: InchbyColors.accent,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '+${s.breakdown.rawMeters}m',
                          style: InchbyTypography.heroNumber(textTheme, size: 52),
                        ),
                        Text(
                          'moved forward on $kWeeklyTrailName',
                          style: textTheme.bodySmall?.copyWith(
                            color: InchbyColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.04),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: InchbyColors.cardBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.milestoneCleared != null
                                    ? 'MILESTONE • ${s.milestoneCleared!.toUpperCase()}'
                                    : '${s.newTrailMeters} / $kWeeklyTrailGoal M TRAIL',
                                style: const TextStyle(
                                  color: InchbyColors.accent,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${s.repsCompleted} reps • ${s.activeMinutes} min • Zero weights exposed',
                                style: textTheme.labelSmall?.copyWith(
                                  color: InchbyColors.textPrimary,
                                  fontSize: 10.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Text(
                          crewHandles,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            color: InchbyColors.textSecondary,
                            fontSize: 10,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Every rep moves you forward.',
                          style: textTheme.labelSmall?.copyWith(
                            color: InchbyColors.textMuted,
                            fontSize: 9.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              ),
            ),

            const SizedBox(height: 18),

            InchbyPrimaryButton(
              label: _exporting ? 'Exporting 3x Card…' : 'Share Trail Card',
              icon: Icons.ios_share_rounded,
              onPressed: _exportStoryCard,
            ),
            const SizedBox(height: 10),
            InchbySecondaryButton(
              label: 'Pass Baton to Crew',
              icon: Icons.send_rounded,
              onPressed: () {
                final payload = notifier.buildCurrentBatonPayload();
                ShareHelper.shareText(
                  BatonCodec.buildWhatsAppMessage(payload),
                  subject: 'Carry the baton on inchby.',
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
