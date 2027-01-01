import 'package:flutter_test/flutter_test.dart';
import 'package:inchby/data/indian_foods.dart';
import 'package:inchby/data/stride_config.dart';
import 'package:inchby/services/plate_parser.dart';
import 'package:inchby/services/pose_rep_engine.dart';
import 'package:inchby/utils/baton_codec.dart';

void main() {
  group('Effort-Normalized Stride Math', () {
    test('routes meters above 160 m/day squad cap into Forever Ledger overflow', () {
      final breakdown = StrideMath.applyDailySquadCap(
        currentTodaySquad: 100,
        rawMeters: 120,
      );
      expect(breakdown.addedToSquad, 60);
      expect(breakdown.overflowToLedger, 60);
      expect(breakdown.rawMeters, 120);

      final alreadyCapped = StrideMath.applyDailySquadCap(
        currentTodaySquad: kDailySquadCap,
        rawMeters: 80,
      );
      expect(alreadyCapped.addedToSquad, 0);
      expect(alreadyCapped.overflowToLedger, 80);
    });

    test('Comeback Spark yields exactly 10*4 + 3*10 + 60 = 130 m', () {
      final meters = StrideMath.computeRawSessionMeters(
        repsCompleted: kComebackSparkReps,
        activeMinutes: kComebackSparkMinutes,
        comebackSpark: true,
      );
      expect(meters, 130);

      final projected = StrideMath.projectedSessionMeters(
        minutes: 3,
        plan: buildPlanFor(
          level: ComfortLevel.l1,
          setting: WorkoutSetting.bedroom,
          quietMode: true,
        ),
        comebackSpark: true,
      );
      expect(projected, 130);
    });

    test('Campfire Shield warmth constant is 20 m and respects cap', () {
      expect(kCampfireShieldWarmth, 20);
      final breakdown = StrideMath.applyDailySquadCap(
        currentTodaySquad: 0,
        rawMeters: kCampfireShieldWarmth,
      );
      expect(breakdown.addedToSquad, 20);
      expect(breakdown.overflowToLedger, 0);
    });

    test('Co-op Gate requires >= 2 distinct crew members to unlock', () {
      const soloGate = CoopGate(
        id: 'summit',
        name: 'Summit',
        meters: 2400,
        distinctContributors: {'meera'},
      );
      expect(soloGate.isReached(2400), isTrue);
      expect(soloGate.isUnlocked(2400), isFalse);

      final unlockedGate = soloGate.copyWith(
        distinctContributors: {'meera', 'user'},
      );
      expect(unlockedGate.isUnlocked(2400), isTrue);
      expect(unlockedGate.isUnlocked(2399), isFalse);
    });

    test('Pre-seeded crew starts at exactly 1,900 / 2,400 m with zero real PII', () {
      final crew = seedCrew();
      final total = kInitialTrailBaseMeters +
          crew.fold<int>(0, (sum, m) => sum + m.todaySquadMeters);
      expect(total, 1900);
      expect(crew.map((m) => m.name).toList(), ['Aarav', 'Meera', 'Kabir', 'Diya']);
      final kabir = crew.firstWhere((m) => m.id == 'kabir');
      expect(kabir.todaySquadMeters, kDailySquadCap);
      expect(kabir.todayOverflowMeters, 180);
    });
  });

  group('Hinglish Plate Check Parser', () {
    test('detects all 4 ICMR-NIN balanced pillars from Hinglish meal', () {
      final result = PlateParser.parse(
        '2 roti, 1 katori dal, bhindi sabzi aur dahi with glass of water',
      );
      expect(result.coveredPillars, containsAll(PlatePillar.values));
      expect(result.pillarCount, 4);
    });

    test('offers warm protein suggestion when only grain & sabzi are logged', () {
      final result = PlateParser.parse('2 roti and bhindi sabzi');
      expect(result.coveredPillars, containsAll([PlatePillar.grains, PlatePillar.produce]));
      expect(result.coveredPillars.contains(PlatePillar.protein), isFalse);
      expect(result.suggestion.toLowerCase(), contains('dal'));
    });

    test('returns empty state cleanly on blank input', () {
      final result = PlateParser.parse('   ');
      expect(result.hasAnyMatch, isFalse);
    });
  });

  group('Baton Codec', () {
    test('round-trips raw token, web ?baton= URL, and mobile deep link', () {
      const original = BatonPayload(
        crewName: 'Sunrise Ridge',
        sender: 'Aarav',
        sessionMeters: 112,
        trailMeters: 2012,
      );

      final token = BatonCodec.encode(original);
      final webUrl = BatonCodec.buildWebUrl(original);
      final deepLink = BatonCodec.buildDeepLink(original);

      for (final encoded in [token, webUrl, deepLink]) {
        final decoded = BatonCodec.decode(encoded);
        expect(decoded, isNotNull);
        expect(decoded!.crewName, original.crewName);
        expect(decoded.sender, original.sender);
        expect(decoded.sessionMeters, original.sessionMeters);
        expect(decoded.trailMeters, original.trailMeters);
      }
    });

    test('returns null cleanly on malformed tokens', () {
      expect(BatonCodec.decode('not-valid-base64!!!'), isNull);
      expect(BatonCodec.decode(''), isNull);
    });
  });

  group('PoseRepEngine Kinematics', () {
    test('counts one complete squat cycle UP -> DOWN -> UP', () {
      final engine = PoseRepEngine(mode: PoseMode.squat, emaAlpha: 1.0, maxPointStepPerFrame: 10.0);

      Map<LandmarkId, PosePoint> squatFrame(double kneeX) => {
            LandmarkId.leftShoulder: const PosePoint(x: 0.0, y: 0.0),
            LandmarkId.rightShoulder: const PosePoint(x: 0.2, y: 0.0),
            LandmarkId.leftHip: const PosePoint(x: 0.0, y: 1.0),
            LandmarkId.rightHip: const PosePoint(x: 0.2, y: 1.0),
            LandmarkId.leftKnee: PosePoint(x: kneeX, y: 2.0),
            LandmarkId.rightKnee: PosePoint(x: kneeX + 0.2, y: 2.0),
            LandmarkId.leftAnkle: const PosePoint(x: 0.0, y: 3.0),
            LandmarkId.rightAnkle: const PosePoint(x: 0.2, y: 3.0),
          };

      // Standing straight (~180 deg)
      var u = engine.processFrame(squatFrame(0.0), timestampMs: 0);
      expect(u.reps, 0);

      // Squat bottom (~80 deg)
      u = engine.processFrame(squatFrame(1.2), timestampMs: 600);
      expect(u.phase, RepPhase.down);
      expect(u.reps, 0);

      // Stand back up
      u = engine.processFrame(squatFrame(0.0), timestampMs: 1200);
      expect(u.phase, RepPhase.up);
      expect(u.reps, 1);
      expect(u.didCountRep, isTrue);
      expect(u.cue, isNotNull);
    });
  });
}
