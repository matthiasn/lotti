import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/agents/state/agent_query_providers.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/ds_quiet_ink.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_today_briefing.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_checkin_providers.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/ui/checkins/goal_checkin_composer.dart';
import 'package:lotti/features/goals/ui/goal_action_bar.dart';
import 'package:lotti/features/goals/ui/goal_log_today_sheet.dart';
import 'package:lotti/features/goals/ui/unified/unified_goal_status.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/goal_routes.dart';
import 'package:material_ui/material_ui.dart';

/// The day's briefing across goals: for each, where it stands in its agent's
/// own words and the first thing to do next, the goals behind first.
///
/// Current evidence controls the available actions and whether the existing
/// briefing is still safe to quote. This costs no extra inference. A goal
/// whose agent has not written one yet is simply not listed, and with none
/// the card does not render at all.
///
/// Each goal is a card of its own with its status as a coloured leading edge
/// ([unifiedGoalStatusColor]), so which goals need attention reads down the
/// stack before a word of them does; the status mark on the title's line
/// still says it in words.
class GoalTodayBriefingCard extends ConsumerWidget {
  const new({
    required this.identities,
    this.recordableHabitIds = const {},
    this.recordedHabitIds = const {},
    this.recordedAt = const {},
    super.key,
  });

  final Set<String> recordableHabitIds;
  final Set<String> recordedHabitIds;
  final Map<String, DateTime> recordedAt;

  final List<AgentIdentityEntity> identities;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = GoalWindow.dayUtc(clock.now());
    final items = goalTodayBriefingItems(
      todayPeriodKey: const GoalWindow.day().periodKey(clock.now()),
      [
        for (final identity in identities)
          if (ref.watch(goalAgentHealthProvider(identity.agentId)).value
              case final health?)
            (
              agentId: identity.agentId,
              title: health.spec?.title ?? identity.displayName,
              status: health.trackStatus,
              specVersionId: health.spec?.id,
              specCreatedAt: health.spec?.createdAt,
              report: switch (ref
                  .watch(agentReportProvider(identity.agentId))
                  .value) {
                final AgentReportEntity report => report,
                _ => null,
              },
            ),
      ],
    );
    if (items.isEmpty) return const SizedBox.shrink();

    final tokens = context.designTokens;
    // The gap below travels with the card: absent, it leaves no hole.
    return Padding(
      key: const ValueKey('goal-today-briefing'),
      padding: EdgeInsets.only(bottom: tokens.spacing.sectionGap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(
              left: tokens.spacing.step2,
              bottom: tokens.spacing.step3,
            ),
            child: Text(
              context.messages.goalTodayBriefingTitle,
              style: tokens.typography.styles.subtitle.subtitle1.copyWith(
                color: tokens.colors.text.highEmphasis,
              ),
            ),
          ),
          // One card per goal, so each reads as a unit of its own rather
          // than a paragraph in a shared block.
          for (final (index, item) in items.indexed) ...[
            if (index > 0) SizedBox(height: tokens.spacing.cardItemSpacing),
            DesignSystemSectionCard(
              key: ValueKey((item.agentId, today)),
              accentColor: switch (_statusOf(item)) {
                final status? => unifiedGoalStatusColor(status, tokens.colors),
                null => null,
              },
              child: _BriefingRow(
                item: item,
                today: today,
                recordable: recordableHabitIds,
                recorded: recordedHabitIds,
                recordedAt: recordedAt,
                primary: index == 0,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The status a briefing card shows — as its edge and as its mark — or null
/// when it shows none. A listed goal always has a standing assessment: its
/// briefing is one.
UnifiedGoalStatus? _statusOf(GoalTodayBriefingItem item) =>
    unifiedGoalStatusChip(item.status, hasStandingAssessment: true);

class _BriefingRow extends ConsumerStatefulWidget {
  const new({
    required this.item,
    required this.today,
    required this.recordable,
    required this.recorded,
    required this.recordedAt,
    required this.primary,
  });

  final GoalTodayBriefingItem item;
  final DateTime today;
  final Set<String> recordable;
  final Set<String> recorded;
  final Map<String, DateTime> recordedAt;
  final bool primary;

  @override
  ConsumerState<_BriefingRow> createState() => _BriefingRowState();
}

class _BriefingRowState extends ConsumerState<_BriefingRow> {
  // Bridge the interval between a successful write and the overview
  // receiving its notification. The overview then owns corrections again.
  final _confirmed = <String>{};
  // Each in-flight save tracks whether the overview saw a winning edit
  // before persistence finished scheduling reminders.
  final _observedDuringSave = <String, bool>{};
  ValueNotifier<Set<String>>? _sheetRecorded;

  Set<String> get _currentOutcomes => {...widget.recorded, ..._confirmed};

  @override
  void didUpdateWidget(_BriefingRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    for (final id in {..._confirmed, ..._observedDuringSave.keys}) {
      if (widget.recorded.contains(id) ||
          widget.recordedAt[id] != oldWidget.recordedAt[id]) {
        _confirmed.remove(id);
        if (_observedDuringSave.containsKey(id)) _observedDuringSave[id] = true;
      }
    }
    // A modal lives in a separate route. Notify it after this build.
    if (_sheetRecorded != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _sheetRecorded?.value = _currentOutcomes;
      });
    }
  }

  Future<GoalHabitWriteResult> _record(String id) async {
    if (!mounted ||
        _observedDuringSave.containsKey(id) ||
        _confirmed.contains(id) ||
        widget.recorded.contains(id) ||
        !widget.recordable.contains(id) ||
        GoalWindow.dayUtc(clock.now()) != widget.today) {
      return GoalHabitWriteResult.failed;
    }
    setState(() => _observedDuringSave[id] = false);
    final result = await markGoalHabitDoneToday(
      ref,
      agentId: widget.item.agentId,
      habitId: id,
    );
    if (!mounted) return GoalHabitWriteResult.failed;
    setState(() {
      final observed = _observedDuringSave.remove(id)!;
      if (result != GoalHabitWriteResult.failed && !observed) {
        _confirmed.add(id);
      }
    });
    _sheetRecorded?.value = _currentOutcomes;
    return result;
  }

  Future<void> _choose(List<GoalHabitProgressView> habits) async {
    if (GoalWindow.dayUtc(clock.now()) != widget.today) return;
    final agentId = widget.item.agentId;
    final scoped = GoalProgressView(today: widget.today, habits: habits);
    final recorded = ValueNotifier(_currentOutcomes);
    _sheetRecorded = recorded;
    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => ValueListenableBuilder<Set<String>>(
          valueListenable: recorded,
          builder: (_, ids, _) => GoalLogTodaySheet(
            agentId: agentId,
            progress: scoped,
            recordedHabitIds: ids,
            onMarkDone: _record,
          ),
        ),
      );
    } finally {
      _sheetRecorded = null;
      recorded.dispose();
    }
  }

  bool _settled(GoalHabitProgressView habit) =>
      widget.recorded.contains(habit.habitId) ||
      _confirmed.contains(habit.habitId) ||
      habit.days.any(
        (d) =>
            d.day == widget.today &&
            (d.hasValue ||
                (d.habitCompletionType != null &&
                    d.habitCompletionType != HabitCompletionType.open)),
      );

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final item = widget.item;
    final status = _statusOf(item);
    final messages = context.messages;
    final id = item.agentId;
    final spec = ref.watch(goalAgentHealthProvider(id)).value?.spec;
    final state = spec == null ? null : ref.watch(agentStateProvider(id)).value;
    final stale = state is AgentStateEntity && state.isReportStale;
    final view = spec == null
        ? null
        : ref.watch(goalAgentProgressViewProvider(id)).value;
    final question = spec == null
        ? null
        : ref.watch(goalOpenQuestionProvider(id))?.text.trim();
    final asking = question != null && question.isNotEmpty;

    // Stored nextActions contain prose only. A write is always bound to a
    // current criterion and a recordable, visible, unfinished habit.
    final claimed = spec == null
        ? const <String>{}
        : goalCriterionHabitIds(spec.criteria);
    final visible = claimed.intersection(widget.recordable);
    final current = view != null && view.today == widget.today;
    final habits = [
      if (current)
        for (final habit in view.habits)
          if (visible.contains(habit.habitId)) habit,
    ];
    final settled = {
      ...visible.intersection(widget.recorded),
      ...visible.intersection(_confirmed),
      for (final habit in habits)
        if (_settled(habit)) habit.habitId,
    };
    final recorded = settled.isNotEmpty;
    final met =
        item.status == GoalTrackStatus.achieved ||
        (current && view.rootSatisfied);
    final remaining = {
      if (!met)
        for (final habit in habits)
          if (!settled.contains(habit.habitId) &&
              habit.days.any((day) => day.day == widget.today) &&
              habit.deficit > 0 &&
              habit.name.trim().isNotEmpty)
            habit.habitId: habit,
    }.values.toList();
    final direct =
        spec?.criteria is GoalCriterionHabit &&
        remaining.length == 1 &&
        view?.dimensionCount == 1;
    // Unknown ordering is not proof that the report has caught up.
    final report = ref.watch(agentReportProvider(id)).value;
    final canQuote =
        !stale &&
        _confirmed.isEmpty &&
        settled.every((habitId) {
          final at = widget.recordedAt[habitId];
          return at != null &&
              report is AgentReportEntity &&
              report.createdAt.isAfter(at);
        });
    final variant = widget.primary
        ? DesignSystemButtonVariant.primary
        : DesignSystemButtonVariant.secondary;
    return DsQuietInk(
      key: ValueKey('goal-today-briefing-${item.agentId}'),
      borderRadius: BorderRadius.circular(tokens.radii.m),
      onTap: () => beamToNamed(goalDetailPath(item.agentId)),
      builder: (context, highlighted) => Padding(
        padding: EdgeInsets.symmetric(vertical: tokens.spacing.step2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: tokens.spacing.step2,
                runSpacing: tokens.spacing.step1,
                children: [
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.typography.styles.subtitle.subtitle2.copyWith(
                      color: tokens.colors.text.highEmphasis,
                    ),
                  ),
                  if (status != null) UnifiedGoalStatusMark(status: status),
                ],
              ),
            ),
            if (recorded || stale) ...[
              SizedBox(height: tokens.spacing.step2),
              Semantics(
                liveRegion: true,
                child: Text(
                  recorded
                      ? messages.goalTodayRecorded
                      : messages.taskAgentStatusOutOfDate,
                  style: tokens.typography.styles.body.bodySmall.copyWith(
                    color: tokens.colors.text.mediumEmphasis,
                  ),
                ),
              ),
            ],
            if (canQuote && !asking && item.read.isNotEmpty) ...[
              SizedBox(height: tokens.spacing.step2),
              // The clipped text stays whole in the tooltip (hover or long
              // press); the Text itself already hands screen readers all of it.
              Tooltip(
                message: item.read,
                excludeFromSemantics: true,
                child: Text(
                  item.read,
                  maxLines: _readMaxLines,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.typography.styles.body.bodySmall.copyWith(
                    color: tokens.colors.text.mediumEmphasis,
                  ),
                ),
              ),
            ],
            if (canQuote && !asking && !met && item.nextStep != null) ...[
              SizedBox(height: tokens.spacing.step3),
              _NextStep(step: item.nextStep!),
            ],
            if (asking) ...[
              SizedBox(height: tokens.spacing.step3),
              Text(
                question,
                style: tokens.typography.styles.body.bodySmall.copyWith(
                  color: tokens.colors.text.highEmphasis,
                ),
              ),
              SizedBox(height: tokens.spacing.step3),
              Wrap(
                spacing: tokens.spacing.step2,
                runSpacing: tokens.spacing.step2,
                children: [
                  DesignSystemButton(
                    label: messages.goalCheckInKindVoice,

                    variant: variant,
                    onPressed: () => startGoalVoiceCheckIn(ref, agentId: id),
                  ),
                  DesignSystemButton(
                    label: messages.goalAddWriteCheckIn,

                    variant: DesignSystemButtonVariant.secondary,
                    onPressed: () => GoalCheckInComposer.show(
                      context,
                      agentId: id,
                      goalTitle: item.title,
                    ),
                  ),
                ],
              ),
            ] else if (remaining.isNotEmpty) ...[
              SizedBox(height: tokens.spacing.step3),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: tokens.spacing.step2,
                  runSpacing: tokens.spacing.step2,
                  children: [
                    if (direct)
                      Text(
                        remaining.single.name,
                        style: tokens.typography.styles.body.bodySmall.copyWith(
                          color: tokens.colors.text.highEmphasis,
                        ),
                      ),
                    DesignSystemButton(
                      label: direct
                          ? messages.goalHabitCheckOffAction
                          : messages.goalLogTodayTitle,
                      variant: variant,

                      leadingIcon: direct ? LottiIcons.confirm : null,
                      isLoading: _observedDuringSave.isNotEmpty,
                      onPressed: _observedDuringSave.isNotEmpty
                          ? null
                          : direct
                          ? () => _record(remaining.single.habitId)
                          : () => _choose(remaining),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The one line of a briefing to act on: the step itself in the semibold
/// weight, the "Next:" that introduces it in the regular one, so the eye
/// lands on what to do rather than on the label.
///
/// The sentence stays whole and localized (`goalTodayBriefingNext`); only
/// the stretch of it that is the step is set heavier. A translation that
/// inflects the step, so that it no longer appears verbatim, keeps the whole
/// line regular rather than emphasising the wrong words.
class _NextStep extends StatelessWidget {
  const new({required this.step});

  final String step;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final sentence = context.messages.goalTodayBriefingNext(step);
    final style = tokens.typography.styles.body.bodySmall.copyWith(
      color: tokens.colors.interactive.enabled,
    );
    final start = sentence.indexOf(step);
    return Text.rich(
      TextSpan(
        children: [
          if (start < 0)
            TextSpan(text: sentence)
          else ...[
            TextSpan(text: sentence.substring(0, start)),
            TextSpan(
              text: step,
              style: style.copyWith(
                fontWeight: tokens.typography.weight.semiBold,
              ),
            ),
            TextSpan(text: sentence.substring(start + step.length)),
          ],
        ],
      ),
      maxLines: _readMaxLines,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
  }
}

/// Lines of a goal's read or next step the list shows before clipping; the
/// whole text is one tap away on the goal's page.
const _readMaxLines = 3;
