import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/stride_config.dart';
import '../state/crew_notifier.dart';
import '../theme/inchby_theme.dart';
import '../utils/baton_codec.dart';
import '../utils/share_helper.dart';
import '../widgets/inchby_components.dart';
import '../widgets/inchby_logo.dart';

/// Screen 2: Today (Home) — Faithfully honors the calm dark-lime layout reference.
/// Strictly ONE solid lime primary button (`Start`) + translucent `Not today` sheet.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(crewProvider);
    final notifier = ref.read(crewProvider.notifier);
    final textTheme = Theme.of(context).textTheme;
    final plan = state.currentPlan;
    final projected = state.projectedTodayMeters;
    final trailMeters = state.totalTrailMeters;
    final trailProgress = (trailMeters / kWeeklyTrailGoal).clamp(0.0, 1.0);
    final isSpark = state.comebackSparkActive;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        InchbyDimens.screenHorizontalPadding,
        12,
        InchbyDimens.screenHorizontalPadding,
        106,
      ),
      children: [
        // Top header bar: Wordmark + Forever Ledger pill + lime Invite pill
        Row(
          children: [
            const Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: InchbyWordmark(fontSize: 21),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: InchbyColors.cardBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.all_inclusive_rounded, size: 12, color: InchbyColors.accent),
                  const SizedBox(width: 4),
                  Text(
                    '${state.user.foreverLedger} m',
                    style: textTheme.labelMedium?.copyWith(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: InchbyColors.textPrimary,
                      fontFeatures: InchbyTypography.tabular,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            InchbySmallPill(
              label: 'Invite',
              onTap: () {
                final payload = notifier.buildCurrentBatonPayload();
                ShareHelper.shareText(
                  BatonCodec.buildWhatsAppMessage(payload),
                  subject: 'Carry the baton on inchby.',
                );
              },
            ),
          ],
        ),

        // Baton Received Banner (triggered via ?baton= or Paste Baton Link)
        if (state.receivedBaton != null) ...[
          const SizedBox(height: 16),
          InchbyCard(
            accentHighlight: true,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('⚡', style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Baton Received from ${state.receivedBaton!.sender}!',
                        style: textTheme.titleSmall?.copyWith(
                          color: InchbyColors.accent,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: notifier.clearBatonBanner,
                      child: const Icon(Icons.close_rounded,
                          size: 18, color: InchbyColors.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'They pushed ${state.receivedBaton!.crewName} +${state.receivedBaton!.sessionMeters} m forward. '
                  'Carry the Baton for 5 easy minutes to keep the ridge glowing.',
                  style: textTheme.bodySmall?.copyWith(
                    color: InchbyColors.textPrimary.withValues(alpha: 0.9),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 10),
                InchbySmallPill(
                  label: 'Carry the Baton (5 min)',
                  onTap: () {
                    notifier.setSelectedMinutes(5);
                    notifier.clearBatonBanner();
                    notifier.setTab(1);
                  },
                ),
              ],
            ),
          ),
        ],

        // Campfire Shield confirmation banner with Comeback Spark preview toggle
        if (state.shieldLitToday && !isSpark) ...[
          const SizedBox(height: 16),
          InchbyCard(
            borderColor: InchbyColors.warmthAmber.withValues(alpha: 0.45),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('⛺', style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 8),
                    Text(
                      'Campfire Shield Lit • +$kCampfireShieldWarmth m warmth',
                      style: textTheme.labelLarge?.copyWith(
                        color: InchbyColors.warmthAmber,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  'Your Forever Ledger stayed intact. Rest is part of moving forward.',
                  style: textTheme.bodySmall?.copyWith(
                    color: InchbyColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    notifier.previewComebackSpark();
                  },
                  child: Text(
                    'Preview tomorrow\'s Comeback Spark →',
                    style: textTheme.labelMedium?.copyWith(
                      color: InchbyColors.accent,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: InchbyDimens.sectionGap),

        // Hero Commitment Card
        InchbyCard(
          accentHighlight: isSpark,
          borderColor: isSpark
              ? InchbyColors.accent.withValues(alpha: 0.52)
              : InchbyColors.cardBorder,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isSpark ? 'Comeback Spark • 3 min' : 'One small step today',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: InchbyTypography.eyebrow(
                        textTheme,
                        color: isSpark ? InchbyColors.accent : InchbyColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: InchbyColors.accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      isSpark ? '+$kComebackSparkBonus m team bonus' : '+$projected m',
                      style: textTheme.labelSmall?.copyWith(
                        color: InchbyColors.accent,
                        fontWeight: FontWeight.w800,
                        fontFeatures: InchbyTypography.tabular,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    isSpark ? '$kComebackSparkMinutes' : '${state.selectedMinutes}',
                    style: InchbyTypography.heroNumber(textTheme, size: 68),
                  ),
                  const SizedBox(width: 10),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      isSpark ? 'min spark\nis enough' : 'minutes\nis enough',
                      style: textTheme.titleMedium?.copyWith(
                        color: InchbyColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        height: 1.15,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (isSpark)
                Text(
                  'Missing a day never erases your habit. Three minutes gets you moving again — and lights +$kComebackSparkBonus m bonus warmth for the crew.',
                  style: textTheme.bodySmall?.copyWith(
                    color: InchbyColors.textPrimary.withValues(alpha: 0.88),
                    height: 1.4,
                  ),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [5, 10, 15].map((mins) {
                    final active = state.selectedMinutes == mins;
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        notifier.setSelectedMinutes(mins);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: active
                              ? InchbyColors.accent
                              : Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: active
                                ? InchbyColors.accent
                                : InchbyColors.cardBorder,
                          ),
                        ),
                        child: Text(
                          '$mins min',
                          style: textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: active
                                ? InchbyColors.accentInk
                                : InchbyColors.textSecondary,
                            fontFeatures: InchbyTypography.tabular,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              const SizedBox(height: 18),
              Divider(color: Colors.white.withValues(alpha: 0.08), height: 1),
              const SizedBox(height: 14),
              // Compact 3-move preview
              ...plan.map(
                (move) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: InchbyColors.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          move.displayName(quietMode: state.quietMode),
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: InchbyColors.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        '${(move.defaultReps * (isSpark ? 0.5 : (state.selectedMinutes <= 5 ? 0.65 : (state.selectedMinutes >= 15 ? 1.35 : 1.0)))).round()} reps',
                        style: textTheme.labelSmall?.copyWith(
                          color: InchbyColors.textSecondary,
                          fontFeatures: InchbyTypography.tabular,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: InchbyDimens.sectionGap),

        // Friends Pulse Card
        InchbyCard(
          onTap: () => notifier.setTab(2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Friends',
                    style: InchbyTypography.heading(textTheme, size: 18),
                  ),
                  const Spacer(),
                  Text(
                    '$trailMeters / $kWeeklyTrailGoal m',
                    style: textTheme.labelMedium?.copyWith(
                      color: InchbyColors.accent,
                      fontWeight: FontWeight.w800,
                      fontFeatures: InchbyTypography.tabular,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '$kWeeklyTrailName • ${trailMeters >= kWeeklyTrailGoal ? "Summit reached!" : "${kWeeklyTrailGoal - trailMeters} m to Summit"}',
                style: textTheme.bodySmall?.copyWith(
                  color: InchbyColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              InchbyProgressBar(progress: trailProgress),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: state.crew.map((member) {
                  return _FriendAvatarBadge(member: member);
                }).toList(),
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        // Strictly ONE primary lime CTA
        InchbyPrimaryButton(
          label: isSpark ? 'Start Comeback Spark' : 'Start',
          icon: Icons.play_arrow_rounded,
          onPressed: () => notifier.setTab(1),
        ),
        const SizedBox(height: 10),
        InchbySecondaryButton(
          label: 'Not today',
          onPressed: () => _showCampfireShieldSheet(context, ref),
        ),
      ],
    );
  }

  void _showCampfireShieldSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: InchbyColors.cardStart,
      builder: (sheetContext) {
        final textTheme = Theme.of(sheetContext).textTheme;
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Center(child: Text('⛺', style: TextStyle(fontSize: 38))),
              const SizedBox(height: 10),
              Text(
                'Light a Campfire Shield?',
                textAlign: TextAlign.center,
                style: InchbyTypography.heading(textTheme, size: 22),
              ),
              const SizedBox(height: 8),
              Text(
                'Rest days keep the crew warm. Tapping below adds +$kCampfireShieldWarmth m Squad Warmth, protects your Forever Ledger, and shows zero streak-break guilt.',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: InchbyColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 22),
              InchbyPrimaryButton(
                label: 'Light Shield (+$kCampfireShieldWarmth m)',
                onPressed: () {
                  ref.read(crewProvider.notifier).lightCampfireShield();
                  Navigator.of(sheetContext).pop();
                },
              ),
              const SizedBox(height: 10),
              InchbySecondaryButton(
                label: 'Preview Comeback Spark →',
                onPressed: () {
                  ref.read(crewProvider.notifier).previewComebackSpark();
                  Navigator.of(sheetContext).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FriendAvatarBadge extends StatelessWidget {
  const _FriendAvatarBadge({required this.member});

  final CrewMember member;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final statusEmoji = member.status.emoji;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: member.isUser
                    ? InchbyColors.accent.withValues(alpha: 0.16)
                    : InchbyColors.surfaceElevated,
                border: Border.all(
                  color: member.todaySquadMeters > 0 || member.isUser
                      ? InchbyColors.accent.withValues(alpha: 0.55)
                      : Colors.white.withValues(alpha: 0.14),
                  width: 1.4,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                member.avatarInitial,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: member.isUser
                      ? InchbyColors.accent
                      : InchbyColors.textPrimary,
                ),
              ),
            ),
            if (statusEmoji.isNotEmpty)
              Positioned(
                right: -3,
                bottom: -2,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: InchbyColors.background,
                    shape: BoxShape.circle,
                    border: Border.all(color: InchbyColors.cardBorder),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    statusEmoji,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: member.status == CrewStatusKind.completed
                          ? InchbyColors.accent
                          : InchbyColors.textPrimary,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          member.isUser ? 'You' : member.name,
          style: textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: InchbyColors.textPrimary,
          ),
        ),
        Text(
          '${member.todaySquadMeters} m',
          style: textTheme.labelSmall?.copyWith(
            fontSize: 10,
            color: InchbyColors.textSecondary,
            fontFeatures: InchbyTypography.tabular,
          ),
        ),
      ],
    );
  }
}
