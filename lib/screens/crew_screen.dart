import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/stride_config.dart';
import '../state/crew_notifier.dart';
import '../theme/inchby_theme.dart';
import '../utils/baton_codec.dart';
import '../utils/share_helper.dart';
import '../widgets/inchby_components.dart';
import '../widgets/trail_map_painter.dart';

/// Screen 4: Crew Expedition Trail — custom topographic Sunrise Ridge map,
/// anti-carrying 160 m/day roster, 1-tap haptic reactions, rotating challenge,
/// and Baton Handoff codec (share, copy, and paste-to-test).
class CrewScreen extends ConsumerWidget {
  const CrewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(crewProvider);
    final notifier = ref.read(crewProvider.notifier);
    final textTheme = Theme.of(context).textTheme;
    final total = state.totalTrailMeters;
    final challenge = state.activeChallenge;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        InchbyDimens.screenHorizontalPadding,
        12,
        InchbyDimens.screenHorizontalPadding,
        106,
      ),
      children: [
        // Header row
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    kWeeklyTrailName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: InchbyTypography.heading(textTheme, size: 22),
                  ),
                  Text(
                    'Week 1 Co-op Trail • $total / $kWeeklyTrailGoal m',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: InchbyColors.textSecondary,
                      fontFeatures: InchbyTypography.tabular,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            InchbySmallPill(
              label: 'Test Baton',
              outlined: true,
              onTap: () => _showPasteBatonSheet(context, ref),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // Custom Topographic Trail Canvas card
        InchbyCard(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
          child: Column(
            children: [
              TrailMapCanvas(
                totalMeters: total,
                gates: state.gates,
                crew: state.crew,
                height: 215,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: state.gates.map((gate) {
                  final unlocked = gate.isUnlocked(total);
                  final reached = gate.isReached(total);
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: unlocked
                          ? InchbyColors.accent.withValues(alpha: 0.14)
                          : Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: unlocked
                            ? InchbyColors.accent.withValues(alpha: 0.45)
                            : InchbyColors.cardBorder,
                      ),
                    ),
                    child: Text(
                      unlocked
                          ? '✓ ${gate.name}'
                          : (reached
                              ? '${gate.name} • Needs 2 friends'
                              : '${gate.name} • ${gate.meters} m'),
                      style: textTheme.labelSmall?.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: unlocked
                            ? InchbyColors.accent
                            : (reached
                                ? InchbyColors.warmthAmber
                                : InchbyColors.textSecondary),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),

        const SizedBox(height: InchbyDimens.sectionGap),

        // Crew Roster section header
        Row(
          children: [
            Expanded(
              child: Text(
                'Crew Roster',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: InchbyTypography.heading(textTheme, size: 17),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Cap: $kDailySquadCap m/day',
              style: textTheme.labelSmall?.copyWith(
                color: InchbyColors.textSecondary,
                fontFeatures: InchbyTypography.tabular,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        ...state.crew.map(
          (member) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InchbyCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: member.isUser
                              ? InchbyColors.accent.withValues(alpha: 0.16)
                              : InchbyColors.surfaceElevated,
                          border: Border.all(
                            color: member.isCapped || member.isUser
                                ? InchbyColors.accent.withValues(alpha: 0.55)
                                : InchbyColors.cardBorder,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          member.avatarInitial,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: member.isUser
                                ? InchbyColors.accent
                                : InchbyColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    member.isUser ? '${member.name} (You)' : member.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                if (member.status.emoji.isNotEmpty) ...[
                                  const SizedBox(width: 5),
                                  Text(member.status.emoji,
                                      style: const TextStyle(fontSize: 12)),
                                ],
                                if (member.isCapped) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: InchbyColors.accent.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    child: Text(
                                      'CAP',
                                      style: textTheme.labelSmall?.copyWith(
                                        color: InchbyColors.accent,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 9.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            Text(
                              member.subtitle,
                              style: textTheme.labelSmall?.copyWith(
                                color: InchbyColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${member.todaySquadMeters}/$kDailySquadCap m',
                            style: textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: member.isCapped
                                  ? InchbyColors.accent
                                  : InchbyColors.textPrimary,
                              fontFeatures: InchbyTypography.tabular,
                            ),
                          ),
                          Text(
                            'Ledger ${member.foreverLedger} m',
                            style: textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              color: InchbyColors.textMuted,
                              fontFeatures: InchbyTypography.tabular,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  InchbyProgressBar(
                    progress: member.todaySquadMeters / kDailySquadCap,
                    height: 5,
                  ),
                  const SizedBox(height: 8),
                  if (member.todayOverflowMeters > 0) ...[
                    Text(
                      '+${member.todayOverflowMeters} m banked to Forever Ledger',
                      style: textTheme.labelSmall?.copyWith(
                        fontSize: 10,
                        color: InchbyColors.accent.withValues(alpha: 0.85),
                      ),
                    ),
                    const SizedBox(height: 6),
                  ],
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: ReactionType.values.map((r) {
                      final count = member.reactions[r.name] ?? 0;
                      return GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          notifier.addReaction(member.id, r);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.04),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: InchbyColors.cardBorder),
                          ),
                          child: Text(
                            count > 0 ? '${r.emoji} $count' : r.emoji,
                            style: const TextStyle(
                              fontSize: 11,
                              fontFeatures: InchbyTypography.tabular,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 6),

        // Rotating Weekly Micro-Challenge card
        InchbyCard(
          onTap: () {
            HapticFeedback.selectionClick();
            notifier.cycleWeeklyChallenge();
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Weekly Micro-Challenge',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: InchbyTypography.eyebrow(textTheme,
                          color: InchbyColors.accent),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Tap to cycle →',
                    style: textTheme.labelSmall?.copyWith(
                      color: InchbyColors.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                challenge.title,
                style: InchbyTypography.heading(textTheme, size: 17),
              ),
              const SizedBox(height: 4),
              Text(
                challenge.subtitle,
                style: textTheme.bodySmall?.copyWith(
                  color: InchbyColors.textSecondary,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 10),
              InchbyProgressBar(progress: challenge.progress, height: 6),
              const SizedBox(height: 5),
              Text(
                challenge.progressLabel,
                style: textTheme.labelSmall?.copyWith(
                  color: InchbyColors.textSecondary,
                  fontFeatures: InchbyTypography.tabular,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        // Strictly ONE primary lime CTA
        InchbyPrimaryButton(
          label: 'Pass Baton',
          icon: Icons.send_rounded,
          onPressed: () {
            final payload = notifier.buildCurrentBatonPayload();
            ShareHelper.shareText(
              BatonCodec.buildWhatsAppMessage(payload),
              subject: 'Carry the baton on inchby.',
            );
          },
        ),
        const SizedBox(height: 10),
        InchbySecondaryButton(
          label: 'Copy Baton Link',
          icon: Icons.link_rounded,
          onPressed: () async {
            final payload = notifier.buildCurrentBatonPayload();
            final url = BatonCodec.buildWebUrl(payload);
            await Clipboard.setData(ClipboardData(text: url));
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Baton link copied! Ready to paste into WhatsApp.'),
                  backgroundColor: InchbyColors.surfaceElevated,
                ),
              );
            }
          },
        ),
      ],
    );
  }

  void _showPasteBatonSheet(BuildContext context, WidgetRef ref) {
    final sample = BatonCodec.buildWebUrl(
      const BatonPayload(
        crewName: kWeeklyTrailName,
        sender: 'Meera',
        sessionMeters: 90,
        trailMeters: 1990,
      ),
    );
    final controller = TextEditingController(text: sample);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: InchbyColors.cardStart,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            18,
            24,
            MediaQuery.of(sheetContext).viewInsets.bottom + 26,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Paste Baton Link',
                style: InchbyTypography.heading(Theme.of(sheetContext).textTheme),
              ),
              const SizedBox(height: 6),
              Text(
                'Test receiving a friend\'s ?baton= URL or inchby://baton deep link.',
                style: Theme.of(sheetContext).textTheme.bodySmall?.copyWith(
                      color: InchbyColors.textSecondary,
                    ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: controller,
                maxLines: 2,
                style: const TextStyle(fontSize: 12.5),
                decoration: const InputDecoration(hintText: 'https://inchby.app/?baton=...'),
              ),
              const SizedBox(height: 16),
              InchbyPrimaryButton(
                label: 'Load Received Baton',
                onPressed: () {
                  final decoded = BatonCodec.decode(controller.text);
                  if (decoded != null) {
                    ref.read(crewProvider.notifier).receiveBaton(decoded);
                    ref.read(crewProvider.notifier).setTab(0);
                    Navigator.of(sheetContext).pop();
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
