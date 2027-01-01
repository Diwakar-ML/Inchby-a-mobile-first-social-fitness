import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../data/indian_foods.dart';
import '../data/stride_config.dart';
import '../services/plate_parser.dart';
import '../state/crew_notifier.dart';
import '../theme/inchby_theme.dart';
import '../widgets/inchby_components.dart';
import '../widgets/plate_ring_painter.dart';

/// Screen 5: 3-Second Indian "Plate Check" AI Engine modeled on ICMR-NIN 2024
/// "My Plate for the Day". Zero calorie counting, zero medical claims.
class FuelScreen extends ConsumerStatefulWidget {
  const FuelScreen({super.key});

  @override
  ConsumerState<FuelScreen> createState() => _FuelScreenState();
}

class _FuelScreenState extends ConsumerState<FuelScreen> {
  final TextEditingController _inputController = TextEditingController();
  final SpeechToText _speech = SpeechToText();
  final ImagePicker _picker = ImagePicker();

  PlateParseResult _result = PlateParseResult.empty;
  bool _isListening = false;
  String? _inlineNotice;
  Uint8List? _localPhotoBytes;

  @override
  void initState() {
    super.initState();
    _inputController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _inputController.removeListener(_onTextChanged);
    _inputController.dispose();
    _speech.stop();
    super.dispose();
  }

  void _onTextChanged() {
    final parsed = PlateParser.parse(_inputController.text);
    setState(() => _result = parsed);
  }

  Future<void> _toggleVoice() async {
    HapticFeedback.selectionClick();
    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);
      return;
    }

    try {
      final available = await _speech.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            if (mounted) setState(() => _isListening = false);
          }
        },
        onError: (_) {
          if (mounted) {
            setState(() {
              _isListening = false;
              _inlineNotice =
                  'Voice unavailable here — tap a meal chip or type in English/Hinglish.';
            });
          }
        },
      );

      if (!available) {
        setState(() {
          _inlineNotice =
              'Microphone permission or speech service unavailable — tap a chip or type below.';
        });
        return;
      }

      setState(() {
        _isListening = true;
        _inlineNotice = 'Listening… try "2 roti, 1 katori dal, bhindi sabzi aur dahi"';
      });

      await _speech.listen(
        onResult: (res) {
          if (!mounted) return;
          setState(() {
            _inputController.text = res.recognizedWords;
            _inputController.selection = TextSelection.fromPosition(
              TextPosition(offset: _inputController.text.length),
            );
          });
        },
        listenOptions: SpeechListenOptions(
          listenFor: const Duration(seconds: 12),
        ),
      );
    } catch (_) {
      setState(() {
        _isListening = false;
        _inlineNotice = 'Voice input unavailable on this device — tap chips or type anytime.';
      });
    }
  }

  Future<void> _pickLocalPhoto() async {
    HapticFeedback.selectionClick();
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 900,
        imageQuality: 80,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() {
        _localPhotoBytes = bytes;
        _inlineNotice = 'Meal snapshot saved locally only — never uploaded.';
      });
    } catch (_) {
      setState(() {
        _inlineNotice = 'Could not open photos on this device.';
      });
    }
  }

  void _applyChip(QuickMealChip chip) {
    HapticFeedback.selectionClick();
    final current = _inputController.text.trim();
    final next = current.isEmpty ? chip.inputText : '$current, ${chip.inputText}';
    _inputController.text = next;
    _inputController.selection = TextSelection.fromPosition(
      TextPosition(offset: next.length),
    );
  }

  void _logPlate() {
    final state = ref.read(crewProvider);
    if (state.plateChecksToday >= kMaxPlateChecksPerDay) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Daily Plate Fuel limit (2/2) reached — nicely fueled today!'),
          backgroundColor: InchbyColors.surfaceElevated,
        ),
      );
      return;
    }

    final text = _inputController.text.trim();
    final summary = text.isEmpty
        ? 'Quick balanced check'
        : '${_result.pillarCount}/4 pillars • $text';

    final breakdown = ref.read(crewProvider.notifier).logPlateCheck(summary: summary);
    if (breakdown == null) return;

    final note = breakdown.overflowToLedger > 0
        ? '+${breakdown.addedToSquad} m Squad + ${breakdown.overflowToLedger} m Ledger'
        : '+${breakdown.addedToSquad} m Trail Fuel logged!';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(note),
        backgroundColor: InchbyColors.surfaceElevated,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(crewProvider);
    final textTheme = Theme.of(context).textTheme;
    final checksLeft = (kMaxPlateChecksPerDay - state.plateChecksToday).clamp(0, 2);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        InchbyDimens.screenHorizontalPadding,
        12,
        InchbyDimens.screenHorizontalPadding,
        106,
      ),
      children: [
        // Header
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Fuel your next step',
                    style: InchbyTypography.heading(textTheme, size: 22),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Balance your plate — zero calorie counting',
                    style: textTheme.bodySmall?.copyWith(
                      color: InchbyColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: InchbyColors.accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${state.plateChecksToday} / $kMaxPlateChecksPerDay • +$kMetersPerPlateCheck m',
                style: textTheme.labelSmall?.copyWith(
                  color: InchbyColors.accent,
                  fontWeight: FontWeight.w800,
                  fontFeatures: InchbyTypography.tabular,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // 4-Quadrant Plate Balance Ring Card
        InchbyCard(
          child: Column(
            children: [
              PlateBalanceRing(coveredPillars: _result.coveredPillars, size: 176),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: PlatePillar.values.map((pillar) {
                  final lit = _result.coveredPillars.contains(pillar);
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: lit
                          ? InchbyColors.accent.withValues(alpha: 0.16)
                          : Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: lit ? InchbyColors.accent : InchbyColors.cardBorder,
                      ),
                    ),
                    child: Text(
                      lit ? '✓ ${pillar.label}' : pillar.label,
                      style: textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: lit ? InchbyColors.accent : InchbyColors.textSecondary,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),

        const SizedBox(height: InchbyDimens.sectionGap),

        // Interactive Triple-Modal Input Card
        InchbyCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Speak, snap, or tap what you ate',
                      style: textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  // Voice Mic Button
                  GestureDetector(
                    onTap: _toggleVoice,
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _isListening
                            ? InchbyColors.accent
                            : InchbyColors.accent.withValues(alpha: 0.12),
                        border: Border.all(
                          color: InchbyColors.accent,
                          width: 1.3,
                        ),
                      ),
                      child: Icon(
                        _isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                        size: 19,
                        color: _isListening
                            ? InchbyColors.accentInk
                            : InchbyColors.accent,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Local Photo Snap Button
                  GestureDetector(
                    onTap: _pickLocalPhoto,
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.05),
                        border: Border.all(color: InchbyColors.subtleBorder),
                      ),
                      child: const Icon(
                        Icons.photo_camera_outlined,
                        size: 18,
                        color: InchbyColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _inputController,
                maxLines: 2,
                style: textTheme.bodyMedium?.copyWith(
                  color: InchbyColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  hintText: 'e.g. "2 roti, 1 katori dal, bhindi sabzi aur dahi"',
                  suffixIcon: _inputController.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () {
                            _inputController.clear();
                            setState(() => _inlineNotice = null);
                          },
                        ),
                ),
              ),
              if (_inlineNotice != null) ...[
                const SizedBox(height: 8),
                Text(
                  _inlineNotice!,
                  style: textTheme.labelSmall?.copyWith(
                    color: InchbyColors.accent.withValues(alpha: 0.9),
                  ),
                ),
              ],
              if (_localPhotoBytes != null) ...[
                const SizedBox(height: 12),
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.memory(
                        _localPhotoBytes!,
                        width: double.infinity,
                        height: 118,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      right: 8,
                      top: 8,
                      child: GestureDetector(
                        onTap: () => setState(() => _localPhotoBytes = null),
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: const BoxDecoration(
                            color: Colors.black87,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close_rounded,
                              size: 14, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: kQuickMealChips.map((chip) {
                  return GestureDetector(
                    onTap: () => _applyChip(chip),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.045),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: InchbyColors.cardBorder),
                      ),
                      child: Text(
                        '${chip.emoji} ${chip.label}',
                        style: textTheme.labelSmall?.copyWith(
                          color: InchbyColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Warm non-medical suggestion box
        InchbyCard(
          accentHighlight: _result.pillarCount >= 3,
          padding: const EdgeInsets.all(15),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.auto_awesome_rounded,
                  size: 18, color: InchbyColors.accent),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _result.summaryHeadline,
                      style: textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: InchbyColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _result.suggestion,
                      style: textTheme.bodySmall?.copyWith(
                        color: InchbyColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        // Strictly ONE primary lime CTA
        InchbyPrimaryButton(
          label: checksLeft > 0
              ? 'Log Plate (+$kMetersPerPlateCheck m Fuel)'
              : 'All 2 Plate Checks Logged Today',
          enabled: checksLeft > 0 && _result.hasAnyMatch,
          onPressed: _logPlate,
        ),

        const SizedBox(height: 12),

        // Mandatory calm general-wellness disclaimer
        Text(
          'General wellness guidance inspired by ICMR-NIN balanced plate principles — not medical or dietary advice.',
          textAlign: TextAlign.center,
          style: textTheme.labelSmall?.copyWith(
            color: InchbyColors.textMuted,
            fontSize: 10.5,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}
