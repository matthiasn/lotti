import 'dart:async';

import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/agents/ui/agent_automation_row.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/companion_report_layout.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/companion_stage_page.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/tldr_section_part.dart';
import 'package:lotti/features/agents/ui/task_agent_identity_region.dart';
import 'package:lotti/features/agents/ui/task_agent_model_identity.dart';
import 'package:lotti/features/agents/ui/widgets/ai_card_chrome.dart';
import 'package:lotti/features/companion/ui/companion_speaker.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_briefing_writer.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_plan_models.dart';
import 'package:lotti/features/daily_os_next/state/actual_time_blocks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_briefing_controller.dart';
import 'package:lotti/features/daily_os_next/state/day_due_tasks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_focus_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_goals_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_companion.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_goals.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_today_session.dart';
import 'package:lotti/features/goals/ui/a2ui/goal_block_catalog.dart';
import 'package:lotti/features/goals/ui/pages/goal_today_session_page.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart' as nav_service;
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';

/// The day briefing at the head of the Agenda: the planner's model, asked
/// through the card's Update button, says where the day stands and what
/// remains — a morning briefing before any time is recorded, an update
/// report after. The companion stands beside it, her card-sized figure on a
/// wide card, her bust in the header on a narrow one, and speaks it while
/// read-aloud is on.
///
/// Today's card leads with the goals, without a model: the coach's line
/// about them and the goals that ask for something today, drawn from the
/// goal block catalog ([watchDayBriefingGoals]). They are read aloud first.
///
/// Nothing is written unasked. The briefing is gathered at the tap from the
/// day's facts (`DayBriefingFacts`: titles, statuses, minutes, checklist
/// items, goals; never an entry's text, a transcript or a recording), and
/// it stays on the card until written again. The footer names the model
/// and provider it is sent to before the tap (ADR 0061). A day with nothing
/// due, planned, recorded or aimed at has nothing to brief, and says so.
class DayBriefingCard extends ConsumerStatefulWidget {
  const new({
    required this.draft,
    super.key,
  });

  final DraftPlan draft;

  /// The read-aloud utterance id of [day]'s written briefing.
  static String sourceIdFor(DateTime day) =>
      'day-briefing-report:${DateFormat('yyyy-MM-dd').format(day)}';

  @override
  ConsumerState<DayBriefingCard> createState() => _DayBriefingCardState();
}

class _DayBriefingCardState extends ConsumerState<DayBriefingCard> {
  Timer? _timeBegins;

  @override
  void dispose() {
    _timeBegins?.cancel();
    super.dispose();
  }

  /// Rebuilds at [at], when recorded time still ahead begins to count.
  void _rebuildAt(DateTime? at, DateTime now) {
    _timeBegins?.cancel();
    _timeBegins = at == null
        ? null
        : Timer(at.difference(now), () {
            if (mounted) setState(() {});
          });
  }

  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;
    final tokens = context.designTokens;
    final messages = context.messages;
    final day = draft.dayDate;
    final briefing = ref.watch(dayBriefingControllerProvider(day));
    final report = briefing.report;
    final due = ref.watch(dayDueTasksProvider(day)).value;
    final goals = ref.watch(dayGoalsProvider(day)).value;
    final focusTaskId = watchDayFocusTaskId(ref.watch, day);
    final leading = watchDayBriefingGoals(context, ref, day);
    // Recorded time is part of the facts: no briefing before it has loaded.
    final actual = ref.watch(dailyOsActualTimeBlocksProvider(day)).value;
    final now = clock.now();
    // Only once all have loaded: a load in flight is not an empty day. A
    // briefing already written stays shown, but an emptied day sends nothing.
    final empty =
        due != null &&
        goals != null &&
        due.notDone.isEmpty &&
        due.done.isEmpty &&
        goals.open.isEmpty &&
        goals.achieved.isEmpty &&
        draft.agendaItems.isEmpty &&
        focusTaskId == null &&
        actual != null &&
        // As the facts count it: time not yet begun is not recorded.
        !actual.any((block) => block.start.isBefore(now));
    // A day whose only time is ahead turns briefable once that time begins.
    _rebuildAt(
      actual == null || actual.any((block) => block.start.isBefore(now))
          ? null
          : actual.map((block) => block.start).minOrNull,
      now,
    );

    final setup = ref
        .watch(agentResolvedSetupProvider(dailyOsPlannerAgentId))
        .value;
    final identityData = TaskAgentModelIdentityViewData.fromResolution(
      setup: setup,
      reportProvenance: null,
      // The model row only: the briefing is no stored report to attribute.
      hasReport: false,
    );
    final inferenceAvailable =
        identityData.presentation != TaskAgentIdentityPresentation.disabled &&
        identityData.presentation != TaskAgentIdentityPresentation.broken;
    final languageCode = Localizations.localeOf(context).languageCode;

    final sourceId = DayBriefingCard.sourceIdFor(day);
    // The goals first, as on the card.
    final spokenText = [
      ?leading?.spoken,
      if (report != null) spokenDayBriefing(report),
    ].where((part) => part.isNotEmpty).join('\n');
    final cloudRoute = SummaryReadAloudButton.taskVoice(
      ref,
      context,
      agentId: dailyOsPlannerAgentId,
      taskId: null,
    );
    final playbackControl =
        spokenText.isNotEmpty &&
            SummaryReadAloudButton.canSpeak(ref, cloudRoute)
        ? SummaryReadAloudButton(
            sourceId: sourceId,
            text: spokenText,
            cloudRoute: cloudRoute,
          )
        : null;
    final showCompanion =
        ref.watch(configFlagProvider(enableCompanionFlag)).value ?? false;

    final meta = tokens.typography.styles.body.bodySmall.copyWith(
      color: tokens.colors.aiCard.metaText,
    );
    final failure = switch (briefing.error) {
      null => null,
      DayBriefingNoModelException() => messages.dailyOsBriefingNoModel,
      // The model answered, but without a briefing: no internal words shown.
      DayBriefingException() => messages.dailyOsBriefingUnreadable,
      final error => messages.dailyOsBriefingFailed('$error'),
    };

    return AgentSummaryCardSurface(
      key: const ValueKey('day_briefing_card'),
      children: [
        CompanionReportScaffold(
          companion: showCompanion
              ? (framing) => CompanionSpeaker(
                  key: const ValueKey('dayBriefingCardCompanion'),
                  sourceId: sourceId,
                  // Dressed as the header's bust is for the day: one
                  // companion briefing it, however many places show her.
                  dressedFor: DayBriefingCompanion.sourceIdFor(day),
                  framing: framing,
                )
              : null,
          onFigureTap: () => openCompanionStage(
            context,
            sourceId: sourceId,
            spokenText: spokenText,
            cloudRoute: cloudRoute,
          ),
          header: (slot) => TldrHeader(
            title: messages.dailyOsBriefingTitle,
            agentName: messages.dailyOsPlannerChatTitle,
            figure: slot.figure,
            onFigureTap: slot.onFigureTap,
            figureLabel: messages.aiCardCompanionOpenFullScreen,
            badge: slot.badge,
            trailing: playbackControl,
          ),
          body: Padding(
            padding: EdgeInsets.only(
              left: tokens.spacing.cardPadding,
              right: tokens.spacing.cardPadding,
              bottom: tokens.spacing.step3,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (leading != null && leading.line.isNotEmpty) ...[
                  Text(
                    leading.line,
                    key: const ValueKey('day_briefing_goal_line'),
                    style: tokens.typography.styles.subtitle.subtitle2.copyWith(
                      color: tokens.colors.text.highEmphasis,
                    ),
                  ),
                  if (leading.surface case final surface?) ...[
                    SizedBox(height: tokens.spacing.step3),
                    GoalSurfaceView(
                      key: const ValueKey('day_briefing_goal_blocks'),
                      surface: surface,
                    ),
                  ],
                  // The same session as on Goals; gone once gone through.
                  Padding(
                    padding: EdgeInsets.only(top: tokens.spacing.step3),
                    child: GoalTodaySessionButton(
                      key: const ValueKey('day_briefing_go_through'),
                      door: GoalTodayDoor.day,
                      entries: leading.entries,
                      dueTasks: [
                        for (final task in due?.notDone ?? const <Task>[])
                          if (!leading.stepIds.contains(task.meta.id)) task,
                      ].length,
                    ),
                  ),
                  SizedBox(height: tokens.spacing.step4),
                ],
                if (report != null)
                  _BriefingBody(report: report)
                else
                  Text(
                    empty
                        ? messages.dailyOsBriefingEmpty
                        : messages.dailyOsBriefingIntro,
                    key: const ValueKey('day_briefing_hint'),
                    style: meta,
                  ),
                if (failure != null) ...[
                  SizedBox(height: tokens.spacing.step2),
                  Text(
                    failure,
                    key: const ValueKey('day_briefing_failure'),
                    style: meta.copyWith(color: tokens.colors.alert.error.ink),
                  ),
                ],
              ],
            ),
          ),
          footer: Padding(
            padding: EdgeInsets.only(
              left: tokens.spacing.cardPadding,
              right: tokens.spacing.cardPadding,
              bottom: tokens.spacing.step4,
            ),
            child: AgentAutomationRow.compact(
              key: const ValueKey('day_briefing_update'),
              leading: TaskAgentIdentityRegion(
                data: identityData,
                onSetupTap: () => nav_service.beamToNamed('/settings/daily-os'),
                // The row names where the facts go before Update sends them
                // (ADR 0061): no width may shed the provider.
                alwaysNameProvider: true,
              ),
              inferenceAvailable: inferenceAvailable,
              isRunning: briefing.writing,
              hasReportContent: report != null,
              isStale: false,
              reportUpdatedAt: report?.writtenAt,
              // An empty day has nothing to brief: no model call for it.
              onRunNow: inferenceAvailable && !empty && actual != null
                  ? () => ref
                        .read(dayBriefingControllerProvider(day).notifier)
                        .write(
                          draft: draft,
                          actual: actual,
                          languageCode: languageCode,
                          focusTaskId: focusTaskId,
                        )
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}

/// [report] as one text to read aloud, in the order the card shows it.
String spokenDayBriefing(DayBriefingReport report) => [
  report.headline,
  ?report.time,
  ...report.progress,
  ...report.remaining,
].join('\n');

/// The written briefing: the headline, then where the time went, what got
/// done and what is still open, each only when it has something to say.
class _BriefingBody extends StatelessWidget {
  const new({required this.report});

  final DayBriefingReport report;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    // The sizes of the strip above it and of every agent report: body
    // small, with the report's own subtitle for the headline.
    final text = tokens.typography.styles.body.bodySmall.copyWith(
      color: tokens.colors.text.highEmphasis,
    );
    final label = tokens.typography.styles.others.caption.copyWith(
      color: tokens.colors.aiCard.metaText,
    );
    Widget section(String title, List<String> lines, Key key) => Padding(
      key: key,
      padding: EdgeInsets.only(top: tokens.spacing.step4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: label),
          SizedBox(height: tokens.spacing.step1),
          for (final line in lines)
            Padding(
              padding: EdgeInsets.only(top: tokens.spacing.step1),
              child: Text(line, style: text),
            ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          report.headline,
          key: const ValueKey('day_briefing_headline'),
          style: tokens.typography.styles.subtitle.subtitle2.copyWith(
            color: tokens.colors.text.highEmphasis,
          ),
        ),
        if (report.time case final time?)
          section(messages.dailyOsBriefingTimeLabel, [
            time,
          ], const ValueKey('day_briefing_time')),
        if (report.progress.isNotEmpty)
          section(
            messages.dailyOsBriefingProgressLabel,
            report.progress,
            const ValueKey('day_briefing_progress'),
          ),
        if (report.remaining.isNotEmpty)
          section(
            messages.dailyOsBriefingRemainingLabel,
            report.remaining,
            const ValueKey('day_briefing_remaining'),
          ),
      ],
    );
  }
}
