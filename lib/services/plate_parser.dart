import '../data/indian_foods.dart';

class PlateParseResult {
  const PlateParseResult({
    required this.coveredPillars,
    required this.matchedKeywords,
    required this.suggestion,
    required this.summaryHeadline,
  });

  final Set<PlatePillar> coveredPillars;
  final Map<PlatePillar, List<String>> matchedKeywords;
  final String suggestion;
  final String summaryHeadline;

  int get pillarCount => coveredPillars.length;
  double get balanceFraction => pillarCount / PlatePillar.values.length;
  bool get hasAnyMatch => coveredPillars.isNotEmpty;

  static const PlateParseResult empty = PlateParseResult(
    coveredPillars: {},
    matchedKeywords: {},
    suggestion:
        'Tap a quick meal chip or speak what you ate — e.g. "2 roti, 1 katori dal, bhindi sabzi aur dahi".',
    summaryHeadline: 'Ready to check your plate',
  );
}

/// 100% on-device English & Hinglish balanced plate parser inspired by ICMR-NIN 2024.
/// Zero calorie math, zero weight-loss claims, zero guilt phrasing.
class PlateParser {
  static PlateParseResult parse(String input) {
    final normalized = input.toLowerCase().replaceAll(RegExp(r'[^a-z0-9\s-]'), ' ');
    if (normalized.trim().isEmpty) return PlateParseResult.empty;

    final covered = <PlatePillar>{};
    final matches = <PlatePillar, List<String>>{};

    for (final entry in kPlateKeywordMap.entries) {
      final found = <String>[];
      for (final keyword in entry.value) {
        final pattern = RegExp('(^|\\s)${RegExp.escape(keyword)}(\\s|\$)');
        if (pattern.hasMatch(normalized)) {
          if (!found.contains(keyword)) {
            found.add(keyword);
          }
        }
      }
      if (found.isNotEmpty) {
        covered.add(entry.key);
        matches[entry.key] = found;
      }
    }

    if (covered.isEmpty) {
      return const PlateParseResult(
        coveredPillars: {},
        matchedKeywords: {},
        suggestion:
            'Try naming an everyday staple like roti, rice, dal, paneer, egg, sabzi, fruit, or water.',
        summaryHeadline: 'No food groups matched yet',
      );
    }

    final suggestion = _buildWarmSuggestion(covered);
    final headline = switch (covered.length) {
      4 => 'Balanced plate — all 4 pillars lit!',
      3 => 'Great balance — 3 of 4 pillars lit',
      2 => 'Solid start — 2 of 4 pillars lit',
      _ => 'Logged — 1 pillar lit so far',
    };

    return PlateParseResult(
      coveredPillars: covered,
      matchedKeywords: matches,
      suggestion: suggestion,
      summaryHeadline: headline,
    );
  }

  static String _buildWarmSuggestion(Set<PlatePillar> covered) {
    if (covered.length == 4) {
      return 'Energy, protein, fresh produce, and hydration all showed up. Enjoy your meal and keep moving light.';
    }
    if (!covered.contains(PlatePillar.protein)) {
      return 'Easy boost if you feel like it: add a katori of dal, dahi, sprouts, paneer, or an egg on the side.';
    }
    if (!covered.contains(PlatePillar.produce)) {
      return 'Nice base! A handful of cucumber salad, seasonal fruit, or sabzi adds calm crunch and fiber.';
    }
    if (!covered.contains(PlatePillar.hydration)) {
      return 'Pair this meal with a cool glass of water, chaas, or nimbu paani whenever you are ready.';
    }
    if (!covered.contains(PlatePillar.grains)) {
      return 'Light protein and veggies look great — a roti, small bowl of rice, or oats can round out steady energy.';
    }
    return 'Simple balanced fuel goes a long way.';
  }
}
