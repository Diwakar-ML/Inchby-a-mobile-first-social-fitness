import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/stride_config.dart';
import '../utils/baton_codec.dart';

/// Persisted snapshot of a completed workout shown in TrailCardModal.
class SessionSummary {
  const SessionSummary({
    required this.previousTrailMeters,
    required this.newTrailMeters,
    required this.repsCompleted,
    required this.activeMinutes,
    required this.breakdown,
    required this.wasComebackSpark,
    required this.milestoneCleared,
    required this.headlineMove,
  });

  final int previousTrailMeters;
  final int newTrailMeters;
  final int repsCompleted;
  final int activeMinutes;
  final StrideBreakdown breakdown;
  final bool wasComebackSpark;
  final String? milestoneCleared;
  final String headlineMove;
}

class InchbyState {
  const InchbyState({
    required this.hasCompletedQuickStart,
    required this.userName,
    required this.comfortLevel,
    required this.setting,
    required this.quietMode,
    required this.selectedMinutes,
    required this.trailBaseMeters,
    required this.crew,
    required this.gates,
    required this.plateChecksToday,
    required this.activeChallengeIndex,
    required this.comebackSparkActive,
    required this.shieldLitToday,
    required this.activeTabIndex,
    required this.receivedBaton,
    required this.lastSession,
    required this.lastLoggedMealSummary,
  });

  final bool hasCompletedQuickStart;
  final String userName;
  final ComfortLevel comfortLevel;
  final WorkoutSetting setting;
  final bool quietMode;
  final int selectedMinutes;
  final int trailBaseMeters;
  final List<CrewMember> crew;
  final List<CoopGate> gates;
  final int plateChecksToday;
  final int activeChallengeIndex;
  final bool comebackSparkActive;
  final bool shieldLitToday;
  final int activeTabIndex;
  final BatonPayload? receivedBaton;
  final SessionSummary? lastSession;
  final String? lastLoggedMealSummary;

  CrewMember get user => crew.firstWhere((m) => m.isUser, orElse: () => crew.first);

  int get totalTrailMeters {
    final todaySum = crew.fold<int>(0, (sum, m) => sum + m.todaySquadMeters);
    return trailBaseMeters + todaySum;
  }

  List<ExerciseVariant> get currentPlan => buildPlanFor(
        level: comfortLevel,
        setting: setting,
        quietMode: quietMode,
      );

  int get projectedTodayMeters => StrideMath.projectedSessionMeters(
        minutes: selectedMinutes,
        plan: currentPlan,
        comebackSpark: comebackSparkActive,
      );

  WeeklyChallenge get activeChallenge =>
      kWeeklyChallenges[activeChallengeIndex % kWeeklyChallenges.length];

  InchbyState copyWith({
    bool? hasCompletedQuickStart,
    String? userName,
    ComfortLevel? comfortLevel,
    WorkoutSetting? setting,
    bool? quietMode,
    int? selectedMinutes,
    int? trailBaseMeters,
    List<CrewMember>? crew,
    List<CoopGate>? gates,
    int? plateChecksToday,
    int? activeChallengeIndex,
    bool? comebackSparkActive,
    bool? shieldLitToday,
    int? activeTabIndex,
    BatonPayload? receivedBaton,
    bool clearReceivedBaton = false,
    SessionSummary? lastSession,
    bool clearLastSession = false,
    String? lastLoggedMealSummary,
  }) {
    return InchbyState(
      hasCompletedQuickStart: hasCompletedQuickStart ?? this.hasCompletedQuickStart,
      userName: userName ?? this.userName,
      comfortLevel: comfortLevel ?? this.comfortLevel,
      setting: setting ?? this.setting,
      quietMode: quietMode ?? this.quietMode,
      selectedMinutes: selectedMinutes ?? this.selectedMinutes,
      trailBaseMeters: trailBaseMeters ?? this.trailBaseMeters,
      crew: crew ?? this.crew,
      gates: gates ?? this.gates,
      plateChecksToday: plateChecksToday ?? this.plateChecksToday,
      activeChallengeIndex: activeChallengeIndex ?? this.activeChallengeIndex,
      comebackSparkActive: comebackSparkActive ?? this.comebackSparkActive,
      shieldLitToday: shieldLitToday ?? this.shieldLitToday,
      activeTabIndex: activeTabIndex ?? this.activeTabIndex,
      receivedBaton: clearReceivedBaton ? null : (receivedBaton ?? this.receivedBaton),
      lastSession: clearLastSession ? null : (lastSession ?? this.lastSession),
      lastLoggedMealSummary: lastLoggedMealSummary ?? this.lastLoggedMealSummary,
    );
  }

  static InchbyState initial() => InchbyState(
        hasCompletedQuickStart: false,
        userName: 'Aarav',
        comfortLevel: ComfortLevel.l1,
        setting: WorkoutSetting.bedroom,
        quietMode: true,
        selectedMinutes: 10,
        trailBaseMeters: kInitialTrailBaseMeters,
        crew: seedCrew(userName: 'Aarav'),
        gates: seedGates(),
        plateChecksToday: 0,
        activeChallengeIndex: 0,
        comebackSparkActive: false,
        shieldLitToday: false,
        activeTabIndex: 0,
        receivedBaton: null,
        lastSession: null,
        lastLoggedMealSummary: null,
      );
}

const String _kStorageKey = 'inchby_state_v1';

final crewProvider = NotifierProvider<CrewNotifier, InchbyState>(CrewNotifier.new);

class CrewNotifier extends Notifier<InchbyState> {
  SharedPreferences? _prefs;

  @override
  InchbyState build() {
    _hydrateAsync();
    return InchbyState.initial();
  }

  Future<void> _hydrateAsync() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      final raw = _prefs?.getString(_kStorageKey);
      if (raw == null || raw.isEmpty) return;
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final crewList = (map['crew'] as List<dynamic>?)
              ?.map((e) => CrewMember.fromJson(e as Map<String, dynamic>))
              .toList() ??
          seedCrew(userName: (map['userName'] as String?) ?? 'Aarav');

      final gatesList = (map['gates'] as List<dynamic>?)?.map((g) {
            final gm = g as Map<String, dynamic>;
            return CoopGate(
              id: gm['id'] as String,
              name: gm['name'] as String,
              meters: (gm['meters'] as num).toInt(),
              distinctContributors:
                  ((gm['contributors'] as List<dynamic>?) ?? []).cast<String>().toSet(),
            );
          }).toList() ??
          seedGates();

      state = state.copyWith(
        hasCompletedQuickStart: map['hasCompletedQuickStart'] as bool? ?? false,
        userName: (map['userName'] as String?) ?? 'Aarav',
        comfortLevel: ComfortLevel.values.firstWhere(
          (e) => e.name == map['comfortLevel'],
          orElse: () => ComfortLevel.l1,
        ),
        setting: WorkoutSetting.values.firstWhere(
          (e) => e.name == map['setting'],
          orElse: () => WorkoutSetting.bedroom,
        ),
        quietMode: map['quietMode'] as bool? ?? true,
        selectedMinutes: (map['selectedMinutes'] as num?)?.toInt() ?? 10,
        trailBaseMeters: (map['trailBaseMeters'] as num?)?.toInt() ?? kInitialTrailBaseMeters,
        crew: crewList,
        gates: gatesList,
        plateChecksToday: (map['plateChecksToday'] as num?)?.toInt() ?? 0,
        activeChallengeIndex: (map['activeChallengeIndex'] as num?)?.toInt() ?? 0,
        comebackSparkActive: map['comebackSparkActive'] as bool? ?? false,
        shieldLitToday: map['shieldLitToday'] as bool? ?? false,
        lastLoggedMealSummary: map['lastLoggedMealSummary'] as String?,
      );
    } catch (_) {
      // Ignore corrupt local state and keep fresh zero-login demo state.
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = _prefs ?? await SharedPreferences.getInstance();
      final map = {
        'hasCompletedQuickStart': state.hasCompletedQuickStart,
        'userName': state.userName,
        'comfortLevel': state.comfortLevel.name,
        'setting': state.setting.name,
        'quietMode': state.quietMode,
        'selectedMinutes': state.selectedMinutes,
        'trailBaseMeters': state.trailBaseMeters,
        'crew': state.crew.map((m) => m.toJson()).toList(),
        'gates': state.gates
            .map((g) => {
                  'id': g.id,
                  'name': g.name,
                  'meters': g.meters,
                  'contributors': g.distinctContributors.toList(),
                })
            .toList(),
        'plateChecksToday': state.plateChecksToday,
        'activeChallengeIndex': state.activeChallengeIndex,
        'comebackSparkActive': state.comebackSparkActive,
        'shieldLitToday': state.shieldLitToday,
        'lastLoggedMealSummary': state.lastLoggedMealSummary,
      };
      await prefs.setString(_kStorageKey, jsonEncode(map));
    } catch (_) {
      // Safe offline fallback.
    }
  }

  void completeQuickStart({
    required String handle,
    required ComfortLevel level,
    required WorkoutSetting setting,
    required bool quietMode,
  }) {
    final cleaned = handle.trim().isEmpty ? 'Aarav' : handle.trim();
    final updatedCrew = state.crew.map((m) {
      if (!m.isUser) return m;
      return m.copyWith(
        name: cleaned,
        avatarInitial: cleaned[0].toUpperCase(),
      );
    }).toList();

    state = state.copyWith(
      hasCompletedQuickStart: true,
      userName: cleaned,
      comfortLevel: level,
      setting: setting,
      quietMode: quietMode,
      crew: updatedCrew,
    );
    _persist();
  }

  void skipQuickStart() {
    state = state.copyWith(hasCompletedQuickStart: true);
    _persist();
  }

  void setTab(int index) {
    state = state.copyWith(activeTabIndex: index.clamp(0, 3));
  }

  void setSelectedMinutes(int minutes) {
    state = state.copyWith(selectedMinutes: minutes);
    _persist();
  }

  void toggleQuietMode() {
    state = state.copyWith(quietMode: !state.quietMode);
    _persist();
  }

  void cycleWeeklyChallenge() {
    state = state.copyWith(
      activeChallengeIndex: (state.activeChallengeIndex + 1) % kWeeklyChallenges.length,
    );
    _persist();
  }

  /// Records a Campfire Shield (+20 m Squad Warmth, zero streak-break guilt).
  void lightCampfireShield() {
    final user = state.user;
    final breakdown = StrideMath.applyDailySquadCap(
      currentTodaySquad: user.todaySquadMeters,
      rawMeters: kCampfireShieldWarmth,
    );
    final updatedCrew = state.crew.map((m) {
      if (!m.isUser) return m;
      return m.copyWith(
        subtitle: 'Campfire Shield • Warmth',
        todaySquadMeters: m.todaySquadMeters + breakdown.addedToSquad,
        todayOverflowMeters: m.todayOverflowMeters + breakdown.overflowToLedger,
        foreverLedger: m.foreverLedger + breakdown.rawMeters,
        status: CrewStatusKind.shield,
      );
    }).toList();

    final updatedGates = _addContributorToOpenGates(state.gates, 'user');
    state = state.copyWith(
      crew: updatedCrew,
      gates: updatedGates,
      shieldLitToday: true,
    );
    _persist();
  }

  /// Demo toggle to preview tomorrow's Comeback Spark recovery loop immediately.
  void previewComebackSpark() {
    state = state.copyWith(
      comebackSparkActive: true,
      selectedMinutes: kComebackSparkMinutes,
    );
    _persist();
  }

  /// Applies completed workout using Stride Math (160 m/day squad cap + Forever Ledger overflow).
  SessionSummary finishWorkout({
    required int repsCompleted,
    required int activeMinutes,
    required String headlineMove,
  }) {
    final prevTotal = state.totalTrailMeters;
    final user = state.user;
    final isSpark = state.comebackSparkActive;
    final raw = StrideMath.computeRawSessionMeters(
      repsCompleted: repsCompleted,
      activeMinutes: activeMinutes,
      comebackSpark: isSpark,
    );
    final breakdown = StrideMath.applyDailySquadCap(
      currentTodaySquad: user.todaySquadMeters,
      rawMeters: raw,
      bonusMeters: isSpark ? kComebackSparkBonus : 0,
    );

    final updatedCrew = state.crew.map((m) {
      if (!m.isUser) return m;
      final newSquad = m.todaySquadMeters + breakdown.addedToSquad;
      final newOverflow = m.todayOverflowMeters + breakdown.overflowToLedger;
      return m.copyWith(
        subtitle: isSpark
            ? 'Comeback Spark • +60 m bonus'
            : (newSquad >= kDailySquadCap
                ? 'Capped • +$newOverflow m overflow'
                : 'Checked in today'),
        todaySquadMeters: newSquad,
        todayOverflowMeters: newOverflow,
        foreverLedger: m.foreverLedger + raw,
        status: isSpark ? CrewStatusKind.spark : CrewStatusKind.completed,
      );
    }).toList();

    final updatedGates = _addContributorToOpenGates(state.gates, 'user');
    final newTotal = state.trailBaseMeters +
        updatedCrew.fold<int>(0, (sum, m) => sum + m.todaySquadMeters);

    String? cleared;
    for (final g in updatedGates) {
      if (prevTotal < g.meters && newTotal >= g.meters) {
        cleared = g.name;
      }
    }
    if (cleared == null && prevTotal < kWeeklyTrailGoal && newTotal >= kWeeklyTrailGoal) {
      cleared = 'Summit';
    }

    final summary = SessionSummary(
      previousTrailMeters: prevTotal,
      newTrailMeters: newTotal,
      repsCompleted: repsCompleted,
      activeMinutes: activeMinutes,
      breakdown: breakdown,
      wasComebackSpark: isSpark,
      milestoneCleared: cleared,
      headlineMove: headlineMove,
    );

    state = state.copyWith(
      crew: updatedCrew,
      gates: updatedGates,
      comebackSparkActive: false,
      lastSession: summary,
    );
    _persist();
    return summary;
  }

  /// Logs a balanced Indian plate check (+30 m Trail Fuel, max 2/day).
  StrideBreakdown? logPlateCheck({required String summary}) {
    if (state.plateChecksToday >= kMaxPlateChecksPerDay) return null;

    final user = state.user;
    final breakdown = StrideMath.applyDailySquadCap(
      currentTodaySquad: user.todaySquadMeters,
      rawMeters: kMetersPerPlateCheck,
    );

    final updatedCrew = state.crew.map((m) {
      if (!m.isUser) return m;
      return m.copyWith(
        todaySquadMeters: m.todaySquadMeters + breakdown.addedToSquad,
        todayOverflowMeters: m.todayOverflowMeters + breakdown.overflowToLedger,
        foreverLedger: m.foreverLedger + breakdown.rawMeters,
      );
    }).toList();

    state = state.copyWith(
      crew: updatedCrew,
      gates: _addContributorToOpenGates(state.gates, 'user'),
      plateChecksToday: state.plateChecksToday + 1,
      lastLoggedMealSummary: summary,
    );
    _persist();
    return breakdown;
  }

  void addReaction(String memberId, ReactionType type) {
    final updatedCrew = state.crew.map((m) {
      if (m.id != memberId) return m;
      final next = Map<String, int>.from(m.reactions);
      next[type.name] = (next[type.name] ?? 0) + 1;
      return m.copyWith(reactions: next);
    }).toList();
    state = state.copyWith(crew: updatedCrew);
    _persist();
  }

  void receiveBaton(BatonPayload payload) {
    state = state.copyWith(
      receivedBaton: payload,
      hasCompletedQuickStart: true,
    );
  }

  void clearBatonBanner() {
    state = state.copyWith(clearReceivedBaton: true);
  }

  void clearLastSession() {
    state = state.copyWith(clearLastSession: true);
  }

  BatonPayload buildCurrentBatonPayload() {
    final sessionMeters = state.lastSession?.breakdown.rawMeters ??
        (state.user.todaySquadMeters > 0 ? state.user.todaySquadMeters : 60);
    return BatonPayload(
      crewName: kWeeklyTrailName,
      sender: state.userName,
      sessionMeters: sessionMeters,
      trailMeters: state.totalTrailMeters,
    );
  }

  List<CoopGate> _addContributorToOpenGates(List<CoopGate> gates, String memberId) {
    return gates.map((g) {
      if (g.distinctContributors.contains(memberId)) return g;
      if (g.meters >= state.totalTrailMeters - 600) {
        return g.copyWith(
          distinctContributors: {...g.distinctContributors, memberId},
        );
      }
      return g;
    }).toList();
  }
}
