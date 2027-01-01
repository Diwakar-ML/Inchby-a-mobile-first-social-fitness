import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/stride_config.dart';
import '../state/crew_notifier.dart';
import '../theme/inchby_theme.dart';
import '../widgets/inchby_components.dart';
import '../widgets/inchby_logo.dart';

/// Screen 1: 20-second zero-login first-visit overlay with 1-tap Skip to Demo.
class QuickStartOverlay extends ConsumerStatefulWidget {
  const QuickStartOverlay({super.key});

  @override
  ConsumerState<QuickStartOverlay> createState() => _QuickStartOverlayState();
}

class _QuickStartOverlayState extends ConsumerState<QuickStartOverlay> {
  late final TextEditingController _nameController;
  ComfortLevel _level = ComfortLevel.l1;
  WorkoutSetting _setting = WorkoutSetting.bedroom;
  bool _quietMode = true;

  @override
  void initState() {
    super.initState();
    final initialName = ref.read(crewProvider).userName;
    _nameController = TextEditingController(text: initialName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: const BoxDecoration(gradient: InchbyColors.topAmbientGradient),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            InchbyDimens.screenHorizontalPadding,
            12,
            InchbyDimens.screenHorizontalPadding,
            24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    ref.read(crewProvider.notifier).skipQuickStart();
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: InchbyColors.textSecondary,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  child: const Text(
                    'Skip to Demo',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                ),
              ),
              const Spacer(flex: 1),
              const Center(child: InchbyWordmark(fontSize: 32)),
              const SizedBox(height: 10),
              Text(
                'No pressure, just progress.',
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge?.copyWith(
                  color: InchbyColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 28),
              Flexible(
                flex: 12,
                child: SingleChildScrollView(
                  child: InchbyCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '1. Your short handle',
                          style: InchbyTypography.eyebrow(textTheme),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _nameController,
                          maxLength: 16,
                          style: textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: InchbyColors.textPrimary,
                          ),
                          decoration: const InputDecoration(
                            counterText: '',
                            hintText: 'Aarav',
                            prefixIcon: Icon(
                              Icons.person_outline_rounded,
                              color: InchbyColors.accent,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          '2. Comfort level',
                          style: InchbyTypography.eyebrow(textTheme),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: ComfortLevel.values.map((lvl) {
                            final active = _level == lvl;
                            return _ChoicePill(
                              label: lvl.label,
                              active: active,
                              onTap: () => setState(() => _level = lvl),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          '3. Where are you moving?',
                          style: InchbyTypography.eyebrow(textTheme),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: WorkoutSetting.values.map((s) {
                            final active = _setting == s;
                            return _ChoicePill(
                              label: s.label,
                              active: active,
                              onTap: () => setState(() => _setting = s),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.03),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: InchbyColors.cardBorder),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.volume_off_rounded,
                                size: 18,
                                color: InchbyColors.accent,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Quiet Room Mode',
                                      style: textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      'Swaps jumping & noisy moves automatically',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: InchbyColors.textSecondary,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Switch.adaptive(
                                value: _quietMode,
                                activeTrackColor: InchbyColors.accent,
                                activeThumbColor: InchbyColors.accentInk,
                                onChanged: (v) {
                                  HapticFeedback.selectionClick();
                                  setState(() => _quietMode = v);
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              InchbyPrimaryButton(
                label: 'Build My 10-Min Plan',
                onPressed: () {
                  ref.read(crewProvider.notifier).completeQuickStart(
                        handle: _nameController.text,
                        level: _level,
                        setting: _setting,
                        quietMode: _quietMode,
                      );
                },
              ),
              const SizedBox(height: 10),
              Text(
                'Zero login • 100% on-device • Synthetic demo crew',
                textAlign: TextAlign.center,
                style: textTheme.labelSmall?.copyWith(
                  color: InchbyColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChoicePill extends StatelessWidget {
  const _ChoicePill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        decoration: BoxDecoration(
          color: active
              ? InchbyColors.accent.withValues(alpha: 0.16)
              : Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: active
                ? InchbyColors.accent
                : InchbyColors.cardBorder,
            width: active ? 1.2 : 1.0,
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                color: active
                    ? InchbyColors.accent
                    : InchbyColors.textSecondary,
              ),
        ),
      ),
    );
  }
}
