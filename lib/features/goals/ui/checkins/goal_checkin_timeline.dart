import 'dart:async';
import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/ai_response_type.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/state/inference_status_controller.dart';
import 'package:lotti/features/ai/state/skill_trigger_providers.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/captions/ds_tiered_text.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/empty_states/design_system_empty_state.dart';
import 'package:lotti/features/design_system/components/spinners/design_system_spinner.dart';
import 'package:lotti/features/design_system/components/timeline/design_system_timeline_card.dart';
import 'package:lotti/features/design_system/components/timeline/design_system_timeline_row.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_timeline_projection.dart';
import 'package:lotti/features/goals/model/goal_timeline_item.dart';
import 'package:lotti/features/goals/state/goal_assessment_state.dart';
import 'package:lotti/features/goals/state/goal_checkin_providers.dart';
import 'package:lotti/features/goals/ui/checkins/goal_checkin_day.dart';
import 'package:lotti/features/goals/ui/checkins/goal_checkin_duration.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/features/journal/ui/widgets/photo_strip.dart';
import 'package:lotti/features/journal/ui/widgets/recording_corrections.dart';
import 'package:lotti/features/speech/ui/widgets/recording_playback.dart';
import 'package:lotti/features/tasks/state/task_due_day_provider.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/themes/theme_text_styles.dart';
import 'package:lotti/utils/goal_routes.dart';
import 'package:lotti/widgets/day_indicators/day_mark.dart';
import 'package:lotti/widgets/day_indicators/day_mark_styles.dart';
import 'package:lotti/widgets/transcript/folded_words.dart';
import 'package:lotti/widgets/transcript/recording_transcript.dart';
import 'package:lotti/widgets/transcript/transcript_status.dart';
import 'package:material_ui/material_ui.dart';

/// The goal's rail of check-ins, reflections and photos.
///
/// Presentation only: the merge and the day grouping are pure functions
/// (`goalTimelineItems`, `groupGoalItemsByDay`), and this draws their output
/// with the design system's timeline rows — the person timeline's anatomy —
/// and the shared transcript and fold, so a goal's check-ins and a person's
/// look alike. Each day is a section card of its own, as a task page's
/// sections are.
class GoalCheckInTimeline extends ConsumerStatefulWidget {
  const new({
    required this.agentId,
    this.maxBeats,
    this.onOpenReflection,
    this.fromTimeline = false,
    super.key,
  });

  final String agentId;

  /// Whether this rail is the full history page rather than the goal page's
  /// preview: a check-in opened from it goes back to the history.
  final bool fromTimeline;

  /// Caps the rail to the most recent N beats — the inline preview on a phone.
  /// Null shows everything loaded.
  final int? maxBeats;

  /// Reopens a day's reflection sheet. Null renders reflections as static.
  final ValueChanged<DateTime>? onOpenReflection;

  @override
  ConsumerState<GoalCheckInTimeline> createState() =>
      _GoalCheckInTimelineState();
}

class _GoalCheckInTimelineState extends ConsumerState<GoalCheckInTimeline>
    with TranscriptGraceRebuild {
  static const _pageSize = 20;

  int _visibleCount = _pageSize;

  /// When the soonest beat still inside its grace window leaves it.
  ///
  /// Collected while building the beats, then used to arm the rebuild.
  DateTime? _nextGraceExpiry;

  @override
  void didUpdateWidget(covariant GoalCheckInTimeline oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.agentId != widget.agentId ||
        oldWidget.maxBeats != widget.maxBeats) {
      _visibleCount = _pageSize;
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(goalTimelineItemsProvider(widget.agentId));
    // The day headings say Today and Yesterday: rebuild when the day turns,
    // as the person timeline does.
    ref.watch(taskDueDayProvider);
    _nextGraceExpiry = null;
    if (items.isEmpty) {
      // An empty list is only "no check-ins yet" once the history has been
      // read: a first load and a failed read both arrive here as `[]`.
      return switch (ref.watch(goalCheckInsLoadProvider(widget.agentId))) {
        GoalCheckInsLoad.loading => Padding(
          key: const ValueKey('goal-checkin-loading'),
          padding: EdgeInsets.symmetric(
            vertical: context.designTokens.spacing.step5,
          ),
          child: Center(
            child: DesignSystemSpinner(
              semanticsLabel: context.messages.commonLoading,
            ),
          ),
        ),
        GoalCheckInsLoad.failed => DesignSystemEmptyState(
          key: const ValueKey('goal-checkin-load-failed'),
          icon: LottiIcons.warning,
          hint: context.messages.goalCheckInsLoadFailed,
          action: DesignSystemButton(
            key: const ValueKey('goal-checkin-retry'),
            label: context.messages.goalTryAgain,
            variant: DesignSystemButtonVariant.secondary,
            onPressed: () {
              ref.invalidate(goalAssessmentHistoryProvider(widget.agentId));
              final goalId = ref.read(goalEntryIdProvider(widget.agentId));
              if (goalId != null) {
                ref.invalidate(linkedEntriesControllerProvider(goalId));
              }
            },
          ),
        ),
        GoalCheckInsLoad.settled => const _Empty(),
      };
    }
    final cap = widget.maxBeats ?? _visibleCount;
    final visible = items.length <= cap ? items : items.sublist(0, cap);
    final hasOlder = widget.maxBeats == null && visible.length < items.length;

    final locale = Localizations.localeOf(context).toLanguageTag();
    final groups = groupGoalItemsByDay(
      visible,
      labelForDay: (day) => _dayLabel(context, day),
    );

    // One card per day, in the task page's section material, holding the
    // person timeline's own rows — tile on a rail, caption meta line, body,
    // trailing control — so a goal's check-ins and a person's read as one
    // kind of history while a day reads as one unit.
    final rows = <Widget>[
      for (final (groupIndex, group) in groups.indexed)
        Padding(
          // The calendar day, not its label: Today becomes Yesterday at
          // midnight, and the card must stay the same card.
          key: ValueKey('goal-checkin-day-${group.day.toIso8601String()}'),
          padding: EdgeInsets.only(
            top: groupIndex == 0 ? 0 : context.designTokens.spacing.step3,
          ),
          child: DesignSystemSectionCard(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                DesignSystemTimelineCardHeader(
                  title: group.label,
                  subtitle: _daySubtitle(context, group.items),
                ),
                for (final (index, item) in group.items.indexed)
                  _row(
                    context,
                    item,
                    locale,
                    last: index == group.items.length - 1,
                  ),
              ],
            ),
          ),
        ),
    ];
    // After the rows, because building them is what discovers the deadline.
    // Arming only changes a timer, so it is safe from inside build.
    armGraceRebuild(_nextGraceExpiry);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ...rows,
        if (hasOlder)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: DesignSystemButton(
              key: const ValueKey('goal-checkin-load-older'),
              label: context.messages.timelineLoadOlder,
              variant: DesignSystemButtonVariant.tertiary,
              size: DesignSystemButtonSize.dense,
              onPressed: () => setState(
                () => _visibleCount = math.min(
                  items.length,
                  _visibleCount + _pageSize,
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Today and yesterday read as words; anything older carries its date, so a
  /// rail spanning months stays navigable. Sentence case, as the person
  /// timeline's sections are.
  String _dayLabel(BuildContext context, DateTime day) {
    final now = clock.now();
    final today = DateTime(now.year, now.month, now.day);
    final difference = today.difference(day).inDays;
    if (difference == 0) return context.messages.timelineDayToday;
    if (difference == 1) return context.messages.timelineDayYesterday;
    // A localized skeleton: the weekday, day and month in the order and
    // with the separators each locale writes them, not one fixed pattern.
    return DateFormat.MMMMEEEEd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(day);
  }

  /// How many check-ins and photos a day holds, naming only what it has.
  String _daySubtitle(BuildContext context, List<GoalTimelineItem> items) {
    final messages = context.messages;
    final photos = items.whereType<GoalPhotosItem>().fold(
      0,
      (count, item) => count + item.photos.length,
    );
    final checkIns = items.where((item) => item is! GoalPhotosItem).length;
    return [
      if (checkIns > 0) messages.goalDayCheckInCount(checkIns),
      if (photos > 0) messages.relationshipCheckInPhotoCount(photos),
    ].join(' · ');
  }

  /// The meta line every row leads with — the time, then the kind — in the
  /// person timeline's caption grammar.
  Widget _meta(BuildContext context, String time, String kind) {
    final tokens = context.designTokens;
    final style = tokens.typography.styles.others.caption.copyWith(
      fontFeatures: dateFigureFontFeatures,
      color: tokens.colors.text.mediumEmphasis,
    );
    // Both at every width, as the person timeline keeps its time and kind.
    return DsTieredText(tiers: ['$time · $kind'], style: style);
  }

  /// Opens a check-in's or photo's own entry, where it can be read whole,
  /// edited or deleted — inside the Goals tab, over this page, so back comes
  /// here rather than to the Logbook.
  void _open(String entryId) => beamToNamed(
    goalCheckInPath(
      widget.agentId,
      entryId,
      fromTimeline: widget.fromTimeline,
    ),
  );

  void _retry(String entryId) => unawaited(
    ref.read(
      triggerSkillProvider((
        entityId: entryId,
        skillId: skillTranscribeContextId,
        linkedTaskId: null,
        referenceImages: null,
        overrideModelId: null,
        geminiThinkingMode: null,
      )).future,
    ),
  );

  Widget _row(
    BuildContext context,
    GoalTimelineItem item,
    String locale, {
    required bool last,
  }) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final time = DateFormat.Hm(locale).format(item.at.toLocal());

    switch (item) {
      case final GoalAudioCheckIn checkIn:
        final inferenceStatus = ref.watch(
          inferenceStatusControllerProvider((
            id: checkIn.id,
            aiResponseType: AiResponseType.audioTranscription,
          )),
        );
        final durableFailure =
            checkIn.transcript == null &&
            (ref
                    .watch(
                      goalAudioTranscriptionFailedProvider(checkIn.id),
                    )
                    .value ??
                false);
        // Absent words are normal, not an error: the recording is saved first
        // and transcribed after. Only once the grace window has closed does
        // the same picture mean nobody picked the recording up.
        final graceExpiry = checkIn.at.add(kTranscriptGrace);
        final waiting =
            checkIn.transcript == null &&
            inferenceStatus == InferenceStatus.idle &&
            !durableFailure;
        if (waiting && graceExpiry.isAfter(clock.now())) {
          // The rail has to wake itself for this one: nothing else is coming.
          _nextGraceExpiry =
              _nextGraceExpiry == null ||
                  graceExpiry.isBefore(_nextGraceExpiry!)
              ? graceExpiry
              : _nextGraceExpiry;
        }
        final kind = messages.goalCheckInKindVoice;
        // Under another day than the one it was made on, the row says when
        // it was recorded: its time alone would read as that day's.
        final when = checkIn.backfilled
            ? messages.goalCheckInRecordedOn(
                DateFormat.MMMd(locale).format(checkIn.at.toLocal()),
                time,
              )
            : time;
        return DesignSystemTimelineRow(
          key: ValueKey('goal-checkin-row-${checkIn.id}'),
          leading: const DesignSystemTimelineTile(icon: LottiIcons.mic),
          meta: _meta(context, when, kind),
          semanticsLabel: messages.goalTimelineRowLabel(
            kind,
            when,
            checkIn.transcript?.trim() ?? '',
          ),
          // The time this check-in counts for, correctable in place — the
          // recording's own length until the user says otherwise.
          trailing: GoalCheckInTimeChip(checkIn: checkIn),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              RecordingPlayback(
                checkIn.audio,
                // The day it is about, for a recording made a day or two
                // late. On the play line, so it takes no width from the
                // words.
                trailing: GoalCheckInDayAction(checkIn: checkIn),
              ),
              RecordingTranscript(
                id: checkIn.id,
                status: transcriptStatusOf(
                  hasTranscript: checkIn.transcript != null,
                  running: inferenceStatus == InferenceStatus.running,
                  failed:
                      inferenceStatus == InferenceStatus.error ||
                      durableFailure,
                  graceExpiry: graceExpiry,
                  now: clock.now(),
                ),
                transcript: checkIn.transcript,
                onRetry: () => _retry(checkIn.id),
              ),
              RecordingCorrections(checkIn.audio),
            ],
          ),
          onTap: () => _open(checkIn.id),
          last: last,
        );

      case final GoalTextCheckIn checkIn:
        final kind = messages.goalCheckInKindNote;
        return DesignSystemTimelineRow(
          key: ValueKey('goal-checkin-row-${checkIn.id}'),
          leading: const DesignSystemTimelineTile(icon: LottiIcons.note),
          meta: _meta(context, time, kind),
          semanticsLabel: messages.goalTimelineRowLabel(
            kind,
            time,
            checkIn.text.trim(),
          ),
          trailing: GoalCheckInTimeChip(checkIn: checkIn),
          body: FoldedWords(id: checkIn.id, words: checkIn.text.trim()),
          onTap: () => _open(checkIn.id),
          last: last,
        );

      case final GoalPhotosItem row:
        final kind = messages.relationshipCheckInPhotoCount(row.photos.length);
        return DesignSystemTimelineRow(
          key: ValueKey('goal-checkin-row-${row.id}'),
          leading: const DesignSystemTimelineTile(icon: LottiIcons.image),
          meta: _meta(context, time, kind),
          semanticsLabel: messages.goalTimelineRowLabel(kind, time, ''),
          footer: PhotoStrip(
            photos: row.photos,
            // The phone's preview stays short; the full history shows all.
            limit: widget.maxBeats == null ? null : PhotoStrip.previewLimit,
            onOpen: (photo) => _open(photo.meta.id),
          ),
          onTap: () => _open(row.photos.first.meta.id),
          last: last,
        );

      case final GoalReflectionItem reflection:
        final record = reflection.record;
        final note = record.note?.trim();
        final onOpen = widget.onOpenReflection;
        final dimensions = record.dimensionRatings.length;
        final kind = messages.goalCheckInKindReflection;
        return DesignSystemTimelineRow(
          key: ValueKey('goal-checkin-row-${reflection.id}'),
          // The verdict's glyph names the day; its colour is the pill's, so
          // the tile stays the one neutral tile every row wears.
          leading: DesignSystemTimelineTile(
            icon: dayVerdictGlyph(record.rating),
          ),
          meta: _meta(context, time, kind),
          semanticsLabel: messages.goalTimelineRowLabel(
            kind,
            time,
            note == null || note.isEmpty
                ? dayVerdictLabel(context, record.rating)
                : '${dayVerdictLabel(context, record.rating)}. $note',
          ),
          // No "Rated by you"-style attribution — the provenance stays on
          // the record, it is not day-to-day reading.
          trailing: _VerdictPill(rating: record.rating),
          body: note == null || note.isEmpty
              ? null
              : FoldedWords(id: reflection.id, words: note),
          footer: dimensions == 0
              ? null
              : Text(
                  messages.goalCheckInDimensionsRated(dimensions),
                  style: tokens.typography.styles.others.caption.copyWith(
                    color: tokens.colors.text.lowEmphasis,
                  ),
                ),
          onTap: onOpen == null ? null : () => onOpen(record.day),
          last: last,
        );
    }
  }
}

class _VerdictPill extends StatelessWidget {
  const new({required this.rating});

  final DayVerdict rating;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spacing.step2,
        vertical: tokens.spacing.step1,
      ),
      decoration: BoxDecoration(
        color: dayVerdictFill(
          tokens,
          rating,
        ).withValues(alpha: SurfaceAlphas.washChip),
        // Informative, not tappable: the small-chip radius, never the pill —
        // full rounding is reserved for clickable elements on this surface.
        borderRadius: BorderRadius.circular(tokens.radii.smallChips),
      ),
      child: Text(
        dayVerdictLabel(context, rating),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: tokens.typography.styles.others.caption.copyWith(
          color: dayVerdictSurfaceInk(tokens, rating),
          fontWeight: tokens.typography.weight.semiBold,
        ),
      ),
    );
  }
}

/// An invitation, not an apology: the empty rail says what a check-in is
/// for — in the design system's empty state, as the person timeline's is.
/// It carries no button: the page's action bar is the way to make one.
class _Empty extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => DesignSystemEmptyState(
    key: const ValueKey('goal-checkin-empty'),
    // The person timeline's empty glyph, so the two histories look alike —
    // and not `micIdle`, Lucide's slashed mic-off, beside a call to speak.
    icon: LottiIcons.timeline,
    hint: context.messages.goalCheckInsEmptyInvitation,
  );
}
