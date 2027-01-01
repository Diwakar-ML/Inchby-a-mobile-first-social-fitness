/// Single Source of Truth for Inchby's Effort-Normalized Stride Math,
/// exercise library, weekly expedition trail, and synthetic demo crew.
///
/// Every rule is kept here so reviewers or developers can inspect or live-edit
/// any business constant (daily cap, trail goal, exercises) in seconds.
library;

// ---------------------------------------------------------------------------
// Effort-Normalized Stride Math constants
// ---------------------------------------------------------------------------
const int kMetersPerRep = 4;
const int kMetersPerActiveMin = 10;
const int kMetersPerPlateCheck = 30;
const int kMaxPlateChecksPerDay = 2;
const int kDailySquadCap = 160;
const int kCampfireShieldWarmth = 20;
const int kComebackSparkBonus = 60;
const int kComebackSparkReps = 10;
const int kComebackSparkMinutes = 3;
const int kWeeklyTrailGoal = 2400;
const String kWeeklyTrailName = 'Sunrise Ridge';
const int kMinMembersPerCoopGate = 2;

// ---------------------------------------------------------------------------
// Enums
// ---------------------------------------------------------------------------
enum ComfortLevel {
  l1('L1', 'Starting fresh'),
  l2('L2', 'Moving a bit'),
  l3('L3', 'Regular');

  const ComfortLevel(this.badge, this.label);
  final String badge;
  final String label;
}

enum WorkoutSetting {
  bedroom('Bedroom Floor'),
  dumbbells('Dumbbells'),
  gym('Gym');

  const WorkoutSetting(this.label);
  final String label;
}

enum PoseMode {
  squat('Squat'),
  pushup('Push-Up'),
  reach('Reach');

  const PoseMode(this.label);
  final String label;
}

enum CrewStatusKind {
  pending(''),
  completed('✓'),
  shield('⛺'),
  spark('⚡');

  const CrewStatusKind(this.emoji);
  final String emoji;
}

enum ReactionType {
  fire('🔥', 'Hype'),
  campfire('⛺', 'Warmth'),
  spark('⚡', 'Spark');

  const ReactionType(this.emoji, this.label);
  final String emoji;
  final String label;
}

// ---------------------------------------------------------------------------
// Models
// ---------------------------------------------------------------------------
class ExerciseVariant {
  const ExerciseVariant({
    required this.id,
    required this.category,
    required this.name,
    required this.level,
    required this.poseMode,
    required this.quietFriendly,
    required this.defaultReps,
    required this.cues,
    this.quietSwapName,
    this.quietSwapCues,
  });

  final String id;
  final String category;
  final String name;
  final ComfortLevel level;
  final PoseMode poseMode;
  final bool quietFriendly;
  final int defaultReps;
  final List<String> cues;
  final String? quietSwapName;
  final List<String>? quietSwapCues;

  String displayName({required bool quietMode}) {
    if (quietMode && !quietFriendly && quietSwapName != null) {
      return quietSwapName!;
    }
    return name;
  }

  List<String> displayCues({required bool quietMode}) {
    if (quietMode && !quietFriendly && quietSwapCues != null) {
      return quietSwapCues!;
    }
    return cues;
  }
}

class CoopGate {
  const CoopGate({
    required this.id,
    required this.name,
    required this.meters,
    required this.distinctContributors,
  });

  final String id;
  final String name;
  final int meters;
  final Set<String> distinctContributors;

  bool isReached(int totalMeters) => totalMeters >= meters;

  bool isUnlocked(int totalMeters) =>
      isReached(totalMeters) && distinctContributors.length >= kMinMembersPerCoopGate;

  CoopGate copyWith({Set<String>? distinctContributors}) => CoopGate(
        id: id,
        name: name,
        meters: meters,
        distinctContributors: distinctContributors ?? this.distinctContributors,
      );
}

class CrewMember {
  const CrewMember({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.foreverLedger,
    required this.todaySquadMeters,
    required this.todayOverflowMeters,
    required this.status,
    required this.isUser,
    required this.avatarInitial,
    this.ghostPacerLabel,
    this.reactions = const {},
  });

  final String id;
  final String name;
  final String subtitle;
  final int foreverLedger;
  final int todaySquadMeters;
  final int todayOverflowMeters;
  final CrewStatusKind status;
  final bool isUser;
  final String avatarInitial;
  final String? ghostPacerLabel;
  final Map<String, int> reactions;

  bool get isCapped => todaySquadMeters >= kDailySquadCap;

  CrewMember copyWith({
    String? name,
    String? subtitle,
    int? foreverLedger,
    int? todaySquadMeters,
    int? todayOverflowMeters,
    CrewStatusKind? status,
    String? avatarInitial,
    String? ghostPacerLabel,
    Map<String, int>? reactions,
  }) {
    return CrewMember(
      id: id,
      name: name ?? this.name,
      subtitle: subtitle ?? this.subtitle,
      foreverLedger: foreverLedger ?? this.foreverLedger,
      todaySquadMeters: todaySquadMeters ?? this.todaySquadMeters,
      todayOverflowMeters: todayOverflowMeters ?? this.todayOverflowMeters,
      status: status ?? this.status,
      isUser: isUser,
      avatarInitial: avatarInitial ?? this.avatarInitial,
      ghostPacerLabel: ghostPacerLabel ?? this.ghostPacerLabel,
      reactions: reactions ?? this.reactions,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'subtitle': subtitle,
        'foreverLedger': foreverLedger,
        'todaySquadMeters': todaySquadMeters,
        'todayOverflowMeters': todayOverflowMeters,
        'status': status.name,
        'isUser': isUser,
        'avatarInitial': avatarInitial,
        'ghostPacerLabel': ghostPacerLabel,
        'reactions': reactions,
      };

  factory CrewMember.fromJson(Map<String, dynamic> json) {
    final rawReactions = (json['reactions'] as Map<String, dynamic>?) ?? {};
    return CrewMember(
      id: json['id'] as String,
      name: json['name'] as String,
      subtitle: json['subtitle'] as String,
      foreverLedger: (json['foreverLedger'] as num).toInt(),
      todaySquadMeters: (json['todaySquadMeters'] as num).toInt(),
      todayOverflowMeters: (json['todayOverflowMeters'] as num).toInt(),
      status: CrewStatusKind.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => CrewStatusKind.pending,
      ),
      isUser: json['isUser'] as bool? ?? false,
      avatarInitial: json['avatarInitial'] as String,
      ghostPacerLabel: json['ghostPacerLabel'] as String?,
      reactions: rawReactions.map((k, v) => MapEntry(k, (v as num).toInt())),
    );
  }
}

class StrideBreakdown {
  const StrideBreakdown({
    required this.rawMeters,
    required this.addedToSquad,
    required this.overflowToLedger,
    required this.bonusMeters,
  });

  final int rawMeters;
  final int addedToSquad;
  final int overflowToLedger;
  final int bonusMeters;
}

class WeeklyChallenge {
  const WeeklyChallenge({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.progressLabel,
    required this.progress,
  });

  final String id;
  final String title;
  final String subtitle;
  final String progressLabel;
  final double progress;
}

// ---------------------------------------------------------------------------
// Effort-Normalized Stride Math helpers
// ---------------------------------------------------------------------------
class StrideMath {
  static int projectedSessionMeters({
    required int minutes,
    required List<ExerciseVariant> plan,
    bool comebackSpark = false,
  }) {
    if (comebackSpark) {
      return (kComebackSparkReps * kMetersPerRep) +
          (kComebackSparkMinutes * kMetersPerActiveMin) +
          kComebackSparkBonus;
    }
    final repCount = totalPlannedReps(plan, minutes);
    return (repCount * kMetersPerRep) + (minutes * kMetersPerActiveMin);
  }

  static int totalPlannedReps(List<ExerciseVariant> plan, int minutes) {
    final scale = minutes <= 5 ? 0.65 : (minutes >= 15 ? 1.35 : 1.0);
    return plan.fold<int>(
      0,
      (sum, e) => sum + (e.defaultReps * scale).round(),
    );
  }

  static int computeRawSessionMeters({
    required int repsCompleted,
    required int activeMinutes,
    bool comebackSpark = false,
  }) {
    final bonus = comebackSpark ? kComebackSparkBonus : 0;
    return (repsCompleted * kMetersPerRep) +
        (activeMinutes * kMetersPerActiveMin) +
        bonus;
  }

  /// Applies the anti-carrying daily squad cap (`160 m/day`).
  /// Any overflow above `160 m` banks safely into the user's personal Forever Ledger.
  static StrideBreakdown applyDailySquadCap({
    required int currentTodaySquad,
    required int rawMeters,
    int bonusMeters = 0,
  }) {
    final remaining = (kDailySquadCap - currentTodaySquad).clamp(0, kDailySquadCap);
    final addedToSquad = rawMeters.clamp(0, remaining);
    final overflow = (rawMeters - addedToSquad).clamp(0, 100000);
    return StrideBreakdown(
      rawMeters: rawMeters,
      addedToSquad: addedToSquad,
      overflowToLedger: overflow,
      bonusMeters: bonusMeters,
    );
  }
}

// ---------------------------------------------------------------------------
// Pre-seeded Library & Synthetic Crew (ZERO Real PII)
// ---------------------------------------------------------------------------
const List<WeeklyChallenge> kWeeklyChallenges = [
  WeeklyChallenge(
    id: 'sunrise-6am',
    title: '6 AM Sunrise Squad',
    subtitle: 'Log any 5-min session or walk before noon with 1+ crew mate.',
    progressLabel: '3 / 4 friends checked in',
    progress: 0.75,
  ),
  WeeklyChallenge(
    id: 'post-dinner-walk',
    title: 'Post-Dinner 10-Min Walk Chain',
    subtitle: 'Gentle evening strolls count at +10 m/min — keep the chain glowing.',
    progressLabel: '24 / 40 squad min',
    progress: 0.60,
  ),
  WeeklyChallenge(
    id: 'squad-squats',
    title: '400 Squad Squats Before Sunday',
    subtitle: 'Chair, bodyweight, or tempo — every rep moves the pin forward.',
    progressLabel: '268 / 400 reps',
    progress: 0.67,
  ),
];

List<ExerciseVariant> buildPlanFor({
  required ComfortLevel level,
  required WorkoutSetting setting,
  required bool quietMode,
}) {
  final suffix = setting == WorkoutSetting.dumbbells
      ? ' (Goblet Option)'
      : (setting == WorkoutSetting.gym ? ' (Rack Free)' : '');

  switch (level) {
    case ComfortLevel.l1:
      return [
        ExerciseVariant(
          id: 'l1-squat',
          category: 'Lower Body',
          name: 'Chair-Assisted Squats$suffix',
          level: ComfortLevel.l1,
          poseMode: PoseMode.squat,
          quietFriendly: true,
          defaultReps: 8,
          cues: const [
            'Feet shoulder-width apart near a sturdy chair',
            'Sit hips back gently until light touch',
            'Drive through heels and stand tall',
          ],
        ),
        const ExerciseVariant(
          id: 'l1-pushup',
          category: 'Upper Body',
          name: 'Wall Push-Ups',
          level: ComfortLevel.l1,
          poseMode: PoseMode.pushup,
          quietFriendly: true,
          defaultReps: 8,
          cues: [
            'Hands flat on wall at chest height',
            'Lower nose gently toward the wall',
            'Keep core calm and elbows soft',
          ],
        ),
        const ExerciseVariant(
          id: 'l1-reach',
          category: 'Cardio / Mobility',
          name: 'Standing Overhead Reaches',
          level: ComfortLevel.l1,
          poseMode: PoseMode.reach,
          quietFriendly: true,
          defaultReps: 10,
          cues: [
            'Reach both arms gently overhead',
            'Lift tall through ribs without arching',
            'Exhale as arms float back down',
          ],
        ),
      ];
    case ComfortLevel.l2:
      return [
        ExerciseVariant(
          id: 'l2-squat',
          category: 'Lower Body',
          name: 'Bodyweight Squats$suffix',
          level: ComfortLevel.l2,
          poseMode: PoseMode.squat,
          quietFriendly: true,
          defaultReps: 10,
          cues: const [
            'Keep chest open and gaze softly ahead',
            'Lower hips smoothly with knees tracking toes',
            'Pause a beat and rise evenly',
          ],
        ),
        const ExerciseVariant(
          id: 'l2-pushup',
          category: 'Upper Body',
          name: 'Incline / Knee Push-Ups',
          level: ComfortLevel.l2,
          poseMode: PoseMode.pushup,
          quietFriendly: true,
          defaultReps: 8,
          cues: [
            'Set hands slightly wider than shoulders',
            'Lower body as one calm straight line',
            'Press floor away steadily',
          ],
        ),
        const ExerciseVariant(
          id: 'l2-reach',
          category: 'Cardio / Mobility',
          name: 'Step-Out Jacks',
          level: ComfortLevel.l2,
          poseMode: PoseMode.reach,
          quietFriendly: true,
          defaultReps: 12,
          cues: [
            'Step one foot sideways — zero jumping',
            'Sweep arms smoothly above your head',
            'Alternate sides in a steady rhythm',
          ],
        ),
      ];
    case ComfortLevel.l3:
      return [
        ExerciseVariant(
          id: 'l3-squat',
          category: 'Lower Body',
          name: 'Tempo Squats$suffix',
          level: ComfortLevel.l3,
          poseMode: PoseMode.squat,
          quietFriendly: true,
          defaultReps: 12,
          cues: const [
            'Lower smoothly on a 3-second count',
            'Hold depth calmly at the bottom',
            'Drive up strong without bouncing',
          ],
        ),
        const ExerciseVariant(
          id: 'l3-pushup',
          category: 'Upper Body',
          name: 'Full Push-Ups',
          level: ComfortLevel.l3,
          poseMode: PoseMode.pushup,
          quietFriendly: true,
          defaultReps: 10,
          cues: [
            'Brace glutes and keep neck neutral',
            'Track elbows about 45 degrees back',
            'Full steady lockout at the top',
          ],
        ),
        const ExerciseVariant(
          id: 'l3-reach',
          category: 'Cardio / Mobility',
          name: 'Jumping Jacks',
          level: ComfortLevel.l3,
          poseMode: PoseMode.reach,
          quietFriendly: false,
          quietSwapName: 'Step-Out Jacks (Quiet Swap)',
          defaultReps: 14,
          cues: [
            'Land softly on the balls of your feet',
            'Full arm sweep overhead every rep',
            'Breathe smoothly through your nose',
          ],
          quietSwapCues: [
            'Step laterally — silent on bedroom floors',
            'Keep full overhead arm reach',
            'Steady brisk rhythm without impact',
          ],
        ),
      ];
  }
}

/// Pre-seeded synthetic 4-friend crew (100% fictional, zero real PII).
List<CrewMember> seedCrew({String userName = 'Aarav'}) => [
      CrewMember(
        id: 'user',
        name: userName,
        subtitle: 'Day-1 beginner',
        foreverLedger: 420,
        todaySquadMeters: 0,
        todayOverflowMeters: 0,
        status: CrewStatusKind.pending,
        isUser: true,
        avatarInitial: userName.isNotEmpty ? userName[0].toUpperCase() : 'A',
      ),
      const CrewMember(
        id: 'meera',
        name: 'Meera',
        subtitle: 'Comeback Spark • 6:42 AM',
        foreverLedger: 680,
        todaySquadMeters: 130,
        todayOverflowMeters: 0,
        status: CrewStatusKind.spark,
        isUser: false,
        avatarInitial: 'M',
        ghostPacerLabel: 'Meera (10 squats • 6:42 AM)',
        reactions: {'fire': 2},
      ),
      const CrewMember(
        id: 'kabir',
        name: 'Kabir',
        subtitle: '3-mo lifter • +180 m overflow',
        foreverLedger: 1840,
        todaySquadMeters: 160,
        todayOverflowMeters: 180,
        status: CrewStatusKind.completed,
        isUser: false,
        avatarInitial: 'K',
        reactions: {'fire': 3, 'spark': 1},
      ),
      const CrewMember(
        id: 'diya',
        name: 'Diya',
        subtitle: 'Campfire Shield • Warmth',
        foreverLedger: 540,
        todaySquadMeters: 20,
        todayOverflowMeters: 0,
        status: CrewStatusKind.shield,
        isUser: false,
        avatarInitial: 'D',
        reactions: {'campfire': 2},
      ),
    ];

/// Starting trail distance puts the crew at 1,900 / 2,400 m — just past Echo Point
/// so the 2,400 m Summit feels visibly within reach during a live session!
const int kInitialTrailBaseMeters = 1590; // 1590 + (0 + 130 + 160 + 20) = 1900 m

List<CoopGate> seedGates() => const [
      CoopGate(
        id: 'pine',
        name: 'Pine Gate',
        meters: 600,
        distinctContributors: {'meera', 'kabir', 'diya'},
      ),
      CoopGate(
        id: 'mist',
        name: 'Mist Bridge',
        meters: 1200,
        distinctContributors: {'meera', 'kabir'},
      ),
      CoopGate(
        id: 'echo',
        name: 'Echo Point',
        meters: 1800,
        distinctContributors: {'kabir', 'diya'},
      ),
      CoopGate(
        id: 'summit',
        name: 'Summit',
        meters: 2400,
        distinctContributors: {'meera'},
      ),
    ];
