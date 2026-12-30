import 'dart:async';

import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/companion_slot.dart';
import 'package:lotti/features/companion/rig/companion_painter.dart';
import 'package:lotti/features/companion/ui/companion_speaker.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_briefing.dart';
import 'package:lotti/features/daily_os_next/state/actual_time_blocks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_tally_provider.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_companion.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/live_task_metadata.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';

/// The utterance id of the planner reply [messageId] read aloud.
String dayPlannerReplySourceId(String messageId) =>
    '$_replySourcePrefix$messageId';
const _replySourcePrefix = 'day-planner-reply:';

/// Where the day stands, at the head of its planning chat: the companion, a
/// sentence or two on what is planned now and next, and a quiet line of
/// counts.
///
/// Counted from the plan, the due tasks, the recorded time and the goals,
/// never written by a model, so it is there at once and follows a change the
/// moment it is accepted. It is rewritten when a block starts or ends.
/// [compact] — once the chat is under way — keeps the words, and on a phone,
/// where the chat covers the day's own companion, her bust. Nothing is drawn
/// until the plan has been read.
class DayPlannerBriefing extends ConsumerStatefulWidget {
  const new({required this.day, required this.compact, super.key});

  /// The day being planned.
  final DateTime day;
  final bool compact;

  @override
  ConsumerState<DayPlannerBriefing> createState() => _DayPlannerBriefingState();
}

class _DayPlannerBriefingState extends ConsumerState<DayPlannerBriefing> {
  Timer? _rewrite;

  @override
  void dispose() {
    _rewrite?.cancel();
    super.dispose();
  }

  /// Rebuilds when the next of [blocks] starts or ends.
  void _rewriteAtNextBoundary(List<TimeBlock> blocks, DateTime now) {
    _rewrite?.cancel();
    final next = minBy(
      [
        for (final block in blocks) ...[block.start, block.end],
      ].where((moment) => moment.isAfter(now)),
      (moment) => moment,
    );
    _rewrite = next == null
        ? null
        : Timer(next.difference(now), () {
            if (mounted) setState(() {});
          });
  }

  @override
  Widget build(BuildContext context) {
    final day = widget.day;
    final plan = ref.watch(currentDraftPlanProvider(day));
    if (!plan.hasValue) return const SizedBox.shrink();
    final tokens = context.designTokens;
    final draft = plan.value ?? DraftPlan.emptyForDay(day);
    final now = clock.now();
    _rewriteAtNextBoundary(draft.blocks, now);

    final companion =
        ref.watch(configFlagProvider(enableCompanionFlag)).value ?? false;
    // Read large, the words need all the room there is.
    final large = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _headline(draft, hasPlan: plan.value != null, now: now),
          key: const Key('day_planner_briefing_headline'),
          style:
              (widget.compact || large
                      ? tokens.typography.styles.subtitle.subtitle2
                      : tokens.typography.styles.subtitle.subtitle1)
                  .copyWith(color: tokens.colors.text.highEmphasis),
        ),
        if (_counts(draft) case final counts when counts.isNotEmpty) ...[
          SizedBox(height: tokens.spacing.step2),
          Text(
            counts,
            key: const Key('day_planner_briefing_counts'),
            style: tokens.typography.styles.others.caption.copyWith(
              color: tokens.colors.text.mediumEmphasis,
              fontFeatures: dayFigures,
            ),
          ),
        ],
      ],
    );
    final figure =
        !companion || large || (widget.compact && isDesktopLayout(context))
        ? null
        : ExcludeSemantics(
            child: widget.compact
                ? SizedBox.square(
                    dimension: ControlSizes.avatar,
                    child: _companion(CompanionFraming.bust),
                  )
                : CompanionSlot(
                    height: ControlSizes.companionCard,
                    child: _companion(CompanionFraming.full),
                  ),
          );
    return DecoratedBox(
      key: const Key('day_planner_briefing'),
      decoration: BoxDecoration(
        color: tokens.colors.aiCard.background,
        border: Border.symmetric(
          horizontal: BorderSide(color: tokens.colors.aiCard.border),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: tokens.spacing.step5,
          vertical: widget.compact
              ? tokens.spacing.step3
              : tokens.spacing.step4,
        ),
        child: figure == null
            ? SizedBox(width: double.infinity, child: words)
            : Row(
                spacing: tokens.spacing.step4,
                children: [
                  figure,
                  Expanded(child: words),
                ],
              ),
      ),
    );
  }

  /// Dressed as she is everywhere on this day; her mouth follows the planner's
  /// reply that is being read aloud.
  Widget _companion(CompanionFraming framing) => CompanionSpeaker(
    sourceId:
        ref.watch(
          ttsPlaybackControllerProvider.select(
            (s) => s.sourceId?.startsWith(_replySourcePrefix) ?? false
                ? s.sourceId
                : null,
          ),
        ) ??
        _replySourcePrefix,
    dressedFor: DayBriefingCompanion.sourceIdFor(widget.day),
    framing: framing,
  );

  /// What is planned now, then what is next; what is next first of all while
  /// the day has not begun.
  String _headline(
    DraftPlan draft, {
    required bool hasPlan,
    required DateTime now,
  }) {
    final messages = context.messages;
    if (!hasPlan) {
      final drafted = ref
          .watch(pendingPlanDiffsProvider(widget.day))
          .value
          ?.any((diff) => diff.isDraft && diff.changes.any((c) => c.kept));
      return drafted ?? false
          ? messages.dailyOsPlanCardWaiting
          : messages.dailyOsNextBriefingNoPlan;
    }
    final briefing = DayBriefing.of(draft: draft, hasPlan: true, now: now);
    if (briefing.blockCount == 0) {
      return messages.dailyOsNextBriefingBlockCount(0);
    }
    final work = draft.blocks.where(
      (block) =>
          block.type != TimeBlockType.buffer &&
          block.state != TimeBlockState.dropped,
    );
    final current = work.firstWhereOrNull(
      (block) => !block.start.isAfter(now) && block.end.isAfter(now),
    );
    final begun = work.any((block) => !block.start.isAfter(now));
    final next = briefing.next;
    // A no-break space keeps "4:15 PM" on one line.
    String at(DateTime time) =>
        formatClock(context, time).replaceAll(' ', '\u00A0');
    String titleOf(TimeBlock block) =>
        watchLiveTaskMetadata(
          ref,
          block.linkedId,
          isEvent: block.eventId != null,
        ).title ??
        block.title;
    return [
      if (current != null)
        messages.dailyOsPlannerBriefingNow(titleOf(current), at(current.end)),
      if (next != null)
        if (begun)
          messages.dailyOsNextBriefingNext(at(next.start), titleOf(next))
        else
          messages.dailyOsPlannerBriefingFirst(at(next.start), titleOf(next))
      else if (briefing.nothingLeftToday && current == null)
        messages.dailyOsNextBriefingNothingLeft,
    ].map(withoutDoubledStop).join(' ');
  }

  String _counts(DraftPlan draft) {
    final messages = context.messages;
    final day = widget.day;
    final tally = ref.watch(dayTallyProvider(day));
    final recorded =
        ref.watch(dailyOsActualTimeBlocksProvider(day)).value?.totalMinutes ??
        0;
    final leaving = draft.blocks
        .where((block) => block.isLeaving)
        .map((block) => block.start)
        .minOrNull;
    return [
      if (leaving != null)
        messages.dailyOsPlannerBriefingLeaving(formatClock(context, leaving)),
      if (tally.dueTotal > 0)
        messages.dailyOsPlannerBriefingDue(tally.dueDone, tally.dueTotal),
      if (recorded > 0)
        messages.dailyOsNextBriefingTrackedCaption(
          formatMinutesCompact(recorded),
        ),
      if (tally.goalsDone > 0)
        messages.dailyOsPlannerBriefingGoals(tally.goalsDone),
    ].join(' · ');
  }
}
