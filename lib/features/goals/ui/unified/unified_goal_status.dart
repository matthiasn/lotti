import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// One vocabulary for the goal list, briefing, detail and conversation.
/// A comeback still has a deficit, but its recent pace deserves recognition.
enum UnifiedGoalStatus { onTrack, recovering, achieved, atRisk, behind, noData }

/// A goal without an evaluation yet also has insufficient evidence.
UnifiedGoalStatus unifiedGoalStatusOf(GoalTrackStatus? status) =>
    switch (status) {
      GoalTrackStatus.onTrack => UnifiedGoalStatus.onTrack,
      GoalTrackStatus.achieved => UnifiedGoalStatus.achieved,
      GoalTrackStatus.atRisk => UnifiedGoalStatus.atRisk,
      GoalTrackStatus.recovering => UnifiedGoalStatus.recovering,
      GoalTrackStatus.offTrack => UnifiedGoalStatus.behind,
      GoalTrackStatus.insufficientData || null => UnifiedGoalStatus.noData,
    };

/// The status a surface should show, or null when it must show none.
///
/// "Not enough data" is a statement about the agent's ability to judge. Once it HAS
/// judged — once a standing report on the same screen says what is above and
/// below target — the label contradicts the very thing it sits beside, and
/// the reader has to decide which of the two to believe. Coverage can still
/// be genuinely thin, and the report says so in its own coverage sentence;
/// that is a caveat inside an assessment, which is honest — a headline
/// replacing the assessment is not.
UnifiedGoalStatus? unifiedGoalStatusChip(
  GoalTrackStatus? status, {
  required bool hasStandingAssessment,
}) {
  final unified = unifiedGoalStatusOf(status);
  if (unified == UnifiedGoalStatus.noData && hasStandingAssessment) {
    return null;
  }
  return unified;
}

String unifiedGoalStatusLabel(
  AppLocalizations messages,
  UnifiedGoalStatus status,
) => switch (status) {
  UnifiedGoalStatus.onTrack => messages.goalDimensionOnTrackStatus,
  UnifiedGoalStatus.atRisk => messages.unifiedGoalStatusAtRisk,
  UnifiedGoalStatus.behind => messages.goalCoarseHealthBehind,
  UnifiedGoalStatus.noData => messages.goalCoarseHealthNotEnoughData,
  UnifiedGoalStatus.recovering => messages.unifiedGoalStatusRecovering,
  UnifiedGoalStatus.achieved => messages.unifiedGoalStatusAchieved,
};

/// The glyph that says [status] without its word, in its ink; null for "no
/// data", which has none.
(IconData, Color)? unifiedGoalStatusGlyph(
  UnifiedGoalStatus status,
  DsColors colors,
) => switch (status) {
  UnifiedGoalStatus.behind => (LottiIcons.warning, colors.alert.warning.ink),
  UnifiedGoalStatus.atRisk => (LottiIcons.schedule, colors.alert.warning.ink),
  UnifiedGoalStatus.recovering => (
    LottiIcons.trendingUp,
    colors.alert.success.defaultColor,
  ),
  UnifiedGoalStatus.achieved => (
    LottiIcons.flag,
    colors.alert.success.defaultColor,
  ),
  UnifiedGoalStatus.onTrack => (
    LottiIcons.confirmCircled,
    colors.alert.success.defaultColor,
  ),
  UnifiedGoalStatus.noData => null,
};

/// The hue a goal's face — its monogram or the companion — is washed in, per
/// status. Behind and At risk share the warning hue, never a red: the surface
/// stays calm and every negative state carries a recovery door instead. The
/// status mark tells the two apart by glyph and ink ([UnifiedGoalStatusMark]).
Color unifiedGoalStatusColor(UnifiedGoalStatus status, DsColors colors) =>
    switch (status) {
      UnifiedGoalStatus.recovering ||
      UnifiedGoalStatus.achieved ||
      UnifiedGoalStatus.onTrack => colors.alert.success.defaultColor,
      UnifiedGoalStatus.atRisk ||
      UnifiedGoalStatus.behind => colors.alert.warning.defaultColor,
      UnifiedGoalStatus.noData => colors.text.lowEmphasis,
    };

/// The goal card's one-line summary — TEMPLATED from live deterministic state,
/// never generated prose, so it can never be stale (design handover §4.8).
///
/// Habit-ONLY goals summarise their on-track fraction. Goals with any
/// non-habit dimension — signal-only goals like Steps, and mixed composites
/// — fall back to the agent's standing [oneLiner]: a habit fraction beside
/// a pill that also weighs a metric could contradict it ("Behind" next to
/// "all habits on track"). In the no-data state the summary is the setup
/// nudge unless a standing one-liner already describes the goal (the same
/// "never contradict a standing assessment" display rule
/// [unifiedGoalStatusChip] follows). Null means: render no summary line.
String? unifiedGoalSummary(
  AppLocalizations messages, {
  required UnifiedGoalStatus status,
  required GoalProgressView? progress,
  String? oneLiner,
}) {
  final standing = (oneLiner?.trim().isNotEmpty ?? false) ? oneLiner : null;
  if (status == UnifiedGoalStatus.noData) {
    return standing ?? messages.unifiedGoalSummaryNoData;
  }
  final habits = progress?.habits ?? const <GoalHabitProgressView>[];
  final metrics = progress?.metrics ?? const <GoalMetricProgressView>[];
  if (habits.isEmpty || metrics.isNotEmpty) return standing;
  final onTrackCount = habits.where((habit) => habit.deficit == 0).length;
  // The "nothing needed today" all-clear only beside an on-track pill: right
  // after a quick-complete the live projection can reach full count while
  // the pill still carries the evaluator's persisted Behind register — until
  // the runtime ticks, the factual fraction ("2 of 2 habits on track")
  // must not escalate to an all-clear the pill contradicts.
  if (onTrackCount == habits.length && status == UnifiedGoalStatus.onTrack) {
    return messages.unifiedGoalSummaryAllOnTrack(habits.length);
  }
  return messages.unifiedGoalSummaryPartial(onTrackCount, habits.length);
}

/// The status in words, with the recovery hint folded in for the states
/// that have a way back ("Behind · 1 day to recover"). A hint on an
/// on-track status would blow the glance budget for no decision value. The
/// status mark shows it and a goal row's spoken label says it, so the two
/// can never word it differently.
///
/// [readingHint] is what the status leaves out (`goalReadingHint`): "On track
/// · Blood pressure: above target". It is said whatever the status.
String unifiedGoalStatusText(
  AppLocalizations messages,
  UnifiedGoalStatus status, {
  String? recoveryHint,
  String? readingHint,
}) {
  final hint =
      recoveryHint != null &&
          (status == UnifiedGoalStatus.behind ||
              status == UnifiedGoalStatus.atRisk ||
              status == UnifiedGoalStatus.recovering)
      ? recoveryHint
      : null;
  return [
    unifiedGoalStatusLabel(messages, status),
    ?hint,
    ?readingHint,
  ].join(' · ');
}

/// The goal's status as a glyph and a word, the way a People row carries
/// *5 days overdue* and a task row its status: never a filled block, and
/// never on the title's line. An off-track or at-risk status folds its
/// recovery hint into the words ("Behind · 1 day to recover"), so the way
/// back is part of the state, not garnish.
///
/// Behind leads with the warning glyph and is set in the warning ink and
/// semibold — the strongest signal on the row without a block of colour.
/// At risk wears the clock in the warning ink, On track the circled check in
/// the success hue, both with the word in the medium ink. Not enough data is the
/// word alone in the low ink: there is nothing to flag.
///
/// The words wrap rather than clip, so a long recovery hint at large text
/// takes a second line.
class UnifiedGoalStatusMark extends StatelessWidget {
  const new({
    required this.status,
    this.recoveryHint,
    this.readingHint,
    super.key,
  });

  final UnifiedGoalStatus status;

  /// Deterministic recovery copy folded into the label after a separator.
  /// Rendered while there is effort left — a hint on an on-track status
  /// would blow the glance budget for no decision value.
  final String? recoveryHint;

  /// See [unifiedGoalStatusText].
  final String? readingHint;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final colors = tokens.colors;
    final label = unifiedGoalStatusText(
      context.messages,
      status,
      recoveryHint: recoveryHint,
      readingHint: readingHint,
    );
    final (glyph, glyphColor) =
        unifiedGoalStatusGlyph(status, colors) ?? (null, null);
    final behind = status == UnifiedGoalStatus.behind;
    final ink = switch (status) {
      UnifiedGoalStatus.behind => colors.alert.warning.ink,
      UnifiedGoalStatus.noData => colors.text.lowEmphasis,
      _ => colors.text.mediumEmphasis,
    };
    return Row(
      key: ValueKey('unified-goal-status-${status.name}'),
      mainAxisSize: MainAxisSize.min,
      children: [
        if (glyph != null) ...[
          Icon(glyph, size: IconSizes.xs, color: glyphColor),
          SizedBox(width: tokens.spacing.step2),
        ],
        Flexible(
          child: Text(
            label,
            style: tokens.typography.styles.others.caption.copyWith(
              color: ink,
              fontWeight: behind ? tokens.typography.weight.semiBold : null,
            ),
          ),
        ),
      ],
    );
  }
}
