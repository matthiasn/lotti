import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/ai/state/consts.dart';
import 'package:lotti/features/ai/ui/ai_response_summary.dart';
import 'package:lotti/features/ai_consumption/ui/widgets/ai_attribution_summary.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/model/entry_state.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/state/entry_summary_providers.dart';
import 'package:lotti/features/journal/state/journal_detail_slots.dart';
import 'package:lotti/features/journal/ui/widgets/editor/editor_widget.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details/entry_detail_footer.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details/habit_summary.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details/header/entry_detail_header.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details/health_summary.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details/measurement_summary.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details/survey_summary.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details/workout_summary.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details_borders.dart';
import 'package:lotti/features/journal/ui/widgets/entry_image_widget.dart';
import 'package:lotti/features/journal/ui/widgets/entry_labels_display.dart';
import 'package:lotti/features/journal/ui/widgets/list_cards/card_image_widget.dart';
import 'package:lotti/features/journal/ui/widgets/list_cards/journal_card.dart';
import 'package:lotti/features/journal/ui/widgets/nested_ai_responses_widget.dart';
import 'package:lotti/features/journal/ui/widgets/recording_corrections.dart';
import 'package:lotti/features/journal/util/audio_entry_one_liner.dart';
import 'package:lotti/features/labels/state/labels_list_controller.dart';
import 'package:lotti/features/ratings/ui/rating_summary.dart';
import 'package:lotti/features/speech/ui/widgets/audio_player.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/themes/theme.dart';
import 'package:lotti/utils/color.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/widgets/layout/viewport_stable_animated_size.dart';
import 'package:lotti/widgets/transcript/folded_words.dart';
import 'package:material_ui/material_ui.dart';

/// Renders a single journal entry of any type, watching
/// [entryControllerProvider] for `itemId` and choosing a layout based on the
/// resolved entity.
///
/// This is the outer shell: it hides deleted/AI-suppressed entries, renders a
/// task as a [ModernJournalCard] when `showTaskDetails` is false (so a linked
/// task collapses to a compact card), and otherwise wraps
/// [EntryDetailsContent] in a [DesignSystemSectionCard]. It also paints the two
/// mutually exclusive border decorations: a persistent [TimerBorder] for the
/// actively-recording entry (`isActiveTimer`) and a temporary [PulsingBorder]
/// in the entry's category color for scroll-to highlights (`isHighlighted`).
/// Per-type body rendering lives in [EntryDetailsContent].
class EntryDetailsWidget extends ConsumerWidget {
  const new({
    required this.itemId,
    required this.showAiEntry,
    super.key,
    this.showTaskDetails = false,
    this.hideTaskEntries = false,
    this.linkedFrom,
    this.link,
    this.isHighlighted = false,
    this.isActiveTimer = false,
  });

  final String itemId;
  final bool showTaskDetails;
  final bool showAiEntry;
  final bool hideTaskEntries;
  final bool isHighlighted;
  final bool isActiveTimer;

  final JournalEntity? linkedFrom;
  final EntryLink? link;

  @override
  Widget build(
    BuildContext context,
    WidgetRef ref,
  ) {
    final provider = entryControllerProvider(itemId);
    final entryState = ref.watch(provider).value;

    final item = entryState?.entry;

    // Coding prompts are first-class task activities gated by the "Code"
    // activity-filter pill, not by the generic `showAiEntry` flag (which
    // hides transcripts, image analyses, and image prompts in linked lists).
    // Exempt them here so a prompt linked to its task actually renders; other
    // AiResponseEntry kinds stay gated by `showAiEntry` as before.
    final isCodingPrompt =
        item is AiResponseEntry &&
        item.data.type == AiResponseType.promptGeneration;

    if (item == null ||
        item.meta.deletedAt != null ||
        (item is AiResponseEntry && !showAiEntry && !isCodingPrompt)) {
      return const SizedBox.shrink();
    }

    final isTask = item is Task;

    // Hide entries with a task section of their own (linked tasks, pull
    // requests, documents) when viewing from a task's linked entries.
    if (item.hasOwnTaskSection && hideTaskEntries) {
      return const SizedBox.shrink();
    }
    if (isTask && !showTaskDetails) {
      final tokens = context.designTokens;
      return Padding(
        padding: EdgeInsets.only(
          left: tokens.spacing.step2,
          right: tokens.spacing.step2,
          bottom: tokens.spacing.step2,
        ),
        child: ModernJournalCard(
          item: item,
          showLinkedDuration: true,
          removeHorizontalMargin: true,
        ),
      );
    }

    final tokens = context.designTokens;
    // Standalone detail pages share the list's step5 canvas gutter so the
    // list -> detail transition keeps one content rail; embedded in a
    // parent's linked-entries column the tighter step2 inset stays, since the
    // parent already supplies the outer gutter.
    final horizontalInset = linkedFrom == null
        ? tokens.spacing.step5
        : tokens.spacing.step2;
    final cardMargin = EdgeInsets.only(
      left: horizontalInset,
      right: horizontalInset,
      bottom: tokens.spacing.step4,
    );

    // Events render as their own compact, photo-led card that opens the
    // dedicated event page. With the Events feature off they're hidden entirely
    // rather than shown through a generic editor.
    if (item is JournalEvent) {
      final eventsEnabled =
          ref
              .watch(configFlagProvider(enableEventsFlag))
              .unwrapPrevious()
              .value ??
          false;
      if (!eventsEnabled) return const SizedBox.shrink();
      return Padding(
        padding: cardMargin,
        child:
            ref.watch(journalDetailSlotsProvider).linkedEventCard?.call(item) ??
            const SizedBox.shrink(),
      );
    }

    // One shared shell inset: a consistent left/right gutter so every card
    // type aligns to a single content edge. The top is tighter (step3) because
    // the header's tap targets already supply visual air; the bottom takes the
    // full gutter (step4) so the last content line does not crowd the edge.
    final shellPadding = EdgeInsets.fromLTRB(
      tokens.spacing.step4,
      tokens.spacing.step3,
      tokens.spacing.step4,
      tokens.spacing.step4,
    );
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EntryDetailsContent(
          itemId,
          linkedFrom: linkedFrom,
          link: link,
        ),
      ],
    );

    // Keyed by the entry alone, never by its version: a recording is written
    // several times after it stops (transcript, correction, summary), and a
    // key that changed with each write discarded the whole card — its opened
    // state, its player, and the height baseline the stabilizer inside it
    // needs to absorb the transcript arriving. The entry controller already
    // hands the editor the new text.
    final card = DesignSystemSectionCard(
      key: Key(itemId),
      margin: cardMargin,
      padding: shellPadding,
      child: body,
    );

    // Timer highlight takes precedence (persistent, border-centric glow)
    if (isActiveTimer) {
      final color = context.colorScheme.error;
      return Stack(
        children: [
          card,
          Positioned.fill(
            child: IgnorePointer(
              child: Padding(
                padding: cardMargin,
                child: TimerBorder(
                  color: color,
                  radius: AppTheme.cardBorderRadius,
                  strokeWidth: 1,
                ),
              ),
            ),
          ),
        ],
      );
    }

    // Scroll highlight (temporary, border-centric; color differs from timer)
    if (isHighlighted) {
      // Use the category color for the entry to match calendar tint
      final categoryId = item.meta.categoryId;
      final category = getIt<EntitiesCacheService>().getCategoryById(
        categoryId,
      );
      final fallback = context.designTokens.colors.interactive.enabled;
      final categoryColor = category != null
          ? colorFromCssHex(category.color)
          : fallback;
      return Stack(
        children: [
          card,
          Positioned.fill(
            child: IgnorePointer(
              child: Padding(
                padding: cardMargin,
                child: PulsingBorder(
                  color: categoryColor,
                  radius: AppTheme.cardBorderRadius,
                  strokeWidth: 1,
                  duration: const Duration(milliseconds: 4800),
                  startDelay: const Duration(milliseconds: 1000),
                  loopCount: 4,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return card;
  }
}

/// Builds the body of an entry detail card: header, optional editor, the
/// type-specific detail section, and footer.
///
/// The `switch (item)` here is the per-type dispatcher — each [JournalEntity]
/// subtype maps to its summary/player widget (audio player, health/workout/
/// survey/measurement summaries, event form, AI response, checklist, rating,
/// etc.), and `shouldHideEditor` suppresses the rich-text editor for types
/// that render their own content instead of free text.
///
/// When shown inside a parent's linked-entries list (`linkedFrom != null`)
/// and the entry is image/audio/text, the body becomes collapsible and the
/// header drives an animated expand/collapse plus a best-effort auto-scroll so
/// a newly expanded card is brought into view.
class EntryDetailsContent extends ConsumerStatefulWidget {
  const new(
    this.itemId, {
    this.linkedFrom,
    this.link,
    super.key,
  });

  final String itemId;

  final JournalEntity? linkedFrom;
  final EntryLink? link;

  @override
  ConsumerState<EntryDetailsContent> createState() =>
      _EntryDetailsContentState();
}

class _EntryDetailsContentState extends ConsumerState<EntryDetailsContent> {
  late final DomainLogger _logger;

  @override
  void initState() {
    super.initState();
    _logger = ref.read(domainLoggerProvider);
  }

  // Optimistic collapse state: flipped instantly on tap so a collapsed entry
  // expands the moment it is tapped, while the persisted `link.collapsed`
  // catches up asynchronously. Persisting runs inside a vector-clock scope that
  // can lag behind a large sync backlog, which made the tap feel unresponsive;
  // the override is cleared once the persisted value matches it again.
  bool? _collapsedOverride;

  @override
  void didUpdateWidget(EntryDetailsContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Only a persisted non-null value can retire the override: a toggle
    // always writes an explicit bool, and while the link still reads null the
    // persist is merely lagging — clearing early would snap an audio entry
    // back to its collapsed default under the user's expanding tap.
    if (_collapsedOverride != null &&
        widget.link?.collapsed == _collapsedOverride) {
      _collapsedOverride = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final itemId = widget.itemId;
    final linkedFrom = widget.linkedFrom;
    final link = widget.link;

    final provider = entryControllerProvider(itemId);
    final entryState = ref.watch(provider).value;

    final item = entryState?.entry;
    if (item == null || item.meta.deletedAt != null) {
      return const SizedBox.shrink();
    }

    final isCollapsible =
        linkedFrom != null &&
        (item is JournalImage || item is JournalAudio || item is JournalEntry);
    // Audio log entries default to the compressed view: `collapsed` is
    // nullable on the link, so null means "no explicit user choice" and only
    // audio reads that as collapsed — a recording's full transcript is the
    // stream's most verbose card, and the one-line preview below the header
    // carries its gist. A user's explicit toggle persists either way. Only
    // with a real link, though: without one the collapse toggle is disabled,
    // and defaulting collapsed there would lock the entry shut.
    final defaultCollapsed = item is JournalAudio && link != null;
    final isCollapsed =
        isCollapsible &&
        (_collapsedOverride ?? link?.collapsed ?? defaultCollapsed);

    final shouldHideEditor = switch (item) {
      JournalEvent() ||
      QuantitativeEntry() ||
      WorkoutEntry() ||
      Checklist() ||
      ChecklistItem() ||
      AiResponseEntry() ||
      RatingEntry() => true,
      _ => false,
    };

    final slots = ref.watch(journalDetailSlotsProvider);
    final detailSection = switch (item) {
      JournalAudio() => AudioPlayerWidget(item),
      WorkoutEntry() => WorkoutSummary(item),
      SurveyEntry() => SurveySummary(item),
      QuantitativeEntry() => HealthSummary(item),
      MeasurementEntry() => MeasurementSummary(item),
      // Events are rendered by EntryDetailsWidget as a LinkedEventCard (or
      // hidden when the feature is off), so they never reach this editor body.
      JournalEvent() => const SizedBox.shrink(),
      // No leading avatar glyph — the habit line uses the same plain
      // "label: value" grammar as the other value cards.
      HabitCompletionEntry() => HabitSummary(item, showText: false),
      AiResponseEntry() => AiResponseSummary(
        item,
        fadeOut: true,
        readAloud: (text) => TaskPromptReadAloudButton(
          taskId: linkedFrom is Task ? linkedFrom.id : null,
          sourceId: item.meta.id,
          text: text,
        ),
      ),
      Checklist() =>
        slots.checklistBody?.call(
              checklistId: item.meta.id,
              taskId: item.data.linkedTasks.first,
            ) ??
            const SizedBox.shrink(),
      // Standalone rendering — no parent task/checklist context available.
      // Standalone rendering — use the parent task id when available so
      // row actions/providers get proper task-scoped context.
      ChecklistItem() =>
        slots.checklistItemBody?.call(
              itemId: item.id,
              checklistId: item.data.linkedChecklists.isEmpty
                  ? ''
                  : item.data.linkedChecklists.first,
              taskId: linkedFrom is Task ? linkedFrom.id : '',
            ) ??
            const SizedBox.shrink(),
      RatingEntry() => RatingSummary(item),
      _ => null,
    };

    // A recording's player carries its transcription attribution caption
    // beneath it. The caption hides itself without attributions, gap
    // included, so it rides with the player instead of taking a rhythm step
    // of its own.
    final audioSection = item is JournalAudio
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              ?detailSection,
              AiAttributionSummaryGroup(
                label: context.messages.aiConsumptionTypeAudioTranscription,
                attributions: _transcriptAttributions(item),
                topSpacing: context.designTokens.spacing.cardItemSpacing,
              ),
            ],
          )
        : null;

    // Show labels for non-event, non-task entries (chips only, no header/edit button)
    final showLabels = item is! JournalEvent && item is! Task;

    final currentLink = link;
    final onToggleCollapse = isCollapsible && currentLink != null
        ? () async {
            final isExpanding = isCollapsed;
            // Flip the displayed state immediately so the tap is responsive
            // even if the persist (below) lags behind a sync backlog.
            setState(() => _collapsedOverride = !isCollapsed);
            final collapsed = !isCollapsed;
            try {
              // Set on the link as stored: a copy rendered before the link
              // was removed must not bring it back.
              await ref
                  .read(journalRepositoryProvider)
                  .changeLink(
                    currentLink.id,
                    (stored) => stored.copyWith(collapsed: collapsed),
                  );
            } catch (e, s) {
              _logger.error(
                LogDomain.persistence,
                e,
                stackTrace: s,
                subDomain: 'onToggleCollapse',
              );
            }
            // Only auto-scroll when expanding and the card top is pushed
            // above the visible viewport. Collapsing never needs a scroll.
            if (isExpanding) {
              Future.delayed(AppTheme.collapseAnimationDuration, () {
                if (!context.mounted) return;
                final renderObject = context.findRenderObject();
                if (renderObject == null) return;
                final viewport = RenderAbstractViewport.maybeOf(renderObject);
                if (viewport == null) return;
                final revealedOffset = viewport.getOffsetToReveal(
                  renderObject,
                  0,
                );
                final scrollable = Scrollable.maybeOf(context);
                if (scrollable == null) return;
                final currentOffset = scrollable.position.pixels;
                if (revealedOffset.offset < currentOffset) {
                  Scrollable.ensureVisible(
                    context,
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOutCubic,
                    alignment: 0.05,
                  );
                }
              });
            }
          }
        : null;

    // A recording in two tasks carries both tasks' coding prompts; each task
    // shows only its own under it.
    final contextTaskId = linkedFrom is Task ? linkedFrom.id : null;

    final header = EntryDetailHeader(
      entryId: itemId,
      inLinkedEntries: linkedFrom != null,
      linkedFromId: linkedFrom?.id,
      link: link,
      isCollapsible: isCollapsible,
      isCollapsed: isCollapsed,
      onToggleCollapse: onToggleCollapse,
    );

    // Only count labels that will actually render, so the rhythm never inserts
    // a gap before an empty (collapsed) labels row: an id of a deleted label,
    // or a private label while private entries are hidden, renders nothing.
    // The labels stream is watched like EntryLabelsDisplay watches it, so the
    // count follows a label being deleted or edited.
    final labelIds = showLabels ? item.meta.labelIds ?? const <String>[] : null;
    if (labelIds != null && labelIds.isNotEmpty) {
      ref.watch(labelsStreamProvider);
    }
    final hasLabels =
        labelIds != null &&
        labelIds.isNotEmpty &&
        visibleEntryLabels(labelIds).isNotEmpty;

    final footer = EntryDetailFooter(
      entryId: itemId,
      linkedFrom: linkedFrom,
    );

    if (!isCollapsible) {
      final body = <Widget>[
        if (hasLabels) EntryLabelsDisplay(entryId: itemId),
        if (item is JournalImage) EntryImageWidget(item),
        // Payload-first read order: the structured value / summary line (e.g.
        // "Habit completed: Flossing", "Coverage: 55%", the health value, the
        // audio player) leads directly under the timestamp, and the free-text
        // note (the editor) sits beneath it — the eye should land on the card's
        // defining value before any prose. For audio this also puts the player
        // above its transcript, matching the collapsible layout.
        ?(audioSection ?? detailSection),
        if (item is JournalAudio && item.pendingCorrections.isNotEmpty)
          RecordingCorrections(item, padding: EdgeInsets.zero),
        if (!shouldHideEditor)
          _bodyEditor(
            itemId,
            stabilizeGeneratedText:
                item is JournalImage || item is JournalAudio,
          ),
      ];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          header,
          // Explicit header→body boundary. The header's action buttons carry
          // tap-target overhang, but overhang is not rhythm — without a real
          // gap the first body line crowds the header on phones. A body that
          // opens on a generated prompt's own title row is the exception:
          // that row's copy/expand buttons bring the same overhang, so the
          // two overhangs already separate the rows and a gap on top of them
          // reads as a hole.
          if (!_bodyOpensWithPromptTitleRow(item, hasLabels: hasLabels))
            SizedBox(height: context.designTokens.spacing.step3),
          ..._withRhythm(context, body),
          if (item is JournalImage) _imageAttribution(item),
          if (item is JournalAudio || item is JournalImage)
            NestedAiResponsesWidget(
              parentEntryId: itemId,
              linkedFromEntity: item,
              contextTaskId: contextTaskId,
            ),
          // Footer self-collapses to zero when there is nothing to show, so it
          // carries its own (small) leading gap rather than a rhythm step.
          footer,
        ],
      );
    }

    // Collapsible layout for image/audio entries in linked context.
    // Date is shown in the header, not duplicated here.
    final collapsibleBody = <Widget>[
      if (item is JournalImage) EntryImageWidget(item),
      ?audioSection,
      if (hasLabels) EntryLabelsDisplay(entryId: itemId),
      if (!shouldHideEditor)
        _bodyEditor(
          itemId,
          stabilizeGeneratedText: item is JournalImage || item is JournalAudio,
          recording: item is JournalAudio && linkedFrom is Task
              ? entryState
              : null,
        ),
    ];
    final expandedContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ..._withRhythm(context, collapsibleBody),
        if (item is JournalImage) _imageAttribution(item),
        if (item is JournalAudio || item is JournalImage)
          NestedAiResponsesWidget(
            parentEntryId: itemId,
            linkedFromEntity: item,
            contextTaskId: contextTaskId,
          ),
        footer,
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        header,
        // The compressed audio view: a one-line preview of the recording's
        // (AI-transcribed) content, shown exactly while the full card is
        // collapsed — the inverse of the body below, on the same animation.
        // Tapping it expands, same as the header chevron.
        if (item is JournalAudio)
          _CollapsibleBody(
            isCollapsed: !isCollapsed,
            child: _CollapsedAudioOneLiner(
              audio: item,
              onTap: onToggleCollapse,
            ),
          ),
        if (item is JournalImage)
          _CollapsibleBody(
            isCollapsed: !isCollapsed,
            child: _CollapsedImagePreview(
              image: item,
              onTap: onToggleCollapse,
            ),
          ),
        // Outside the fold: a collapsed recording still says it is waiting.
        if (item is JournalAudio) RecordingCorrections(item),
        _CollapsibleBody(
          isCollapsed: isCollapsed,
          child: expandedContent,
        ),
      ],
    );
  }

  /// Who made a generated or analysed image, as a caption under it. It
  /// renders nothing for a photo with no AI work behind it, so it brings its
  /// own leading gap instead of taking a rhythm step that would stay behind
  /// as a hole when it is empty.
  Widget _imageAttribution(JournalImage image) => AiAttributionSummary(
    artifact: AiArtifactReference(
      type: AiArtifactType.journalImage,
      id: image.id,
    ),
    attribution: image.data.aiAttribution,
    asCaption: true,
  );

  /// The entry's body/note editor, nudged left so its text hangs from the same
  /// content gutter as the timestamp and value lines. flutter_quill insets a
  /// read-only line's text ~3px from the editor's own left edge; without this
  /// the body sat on a second, inboard left rail (the most-flagged break in the
  /// card family's alignment).
  // Zero the Material Card's default margin (EdgeInsets.all(4)): the stray
  // vertical band sat above the read-only markdown, and the horizontal inset
  // shifted the body off the shared content gutter. With no margin the read-only
  // text and the (now outlined) editing panel both sit flush on the gutter,
  // aligned with the timestamp/labels and symmetric within the card.
  Widget _bodyEditor(
    String itemId, {
    required bool stabilizeGeneratedText,
    EntryState? recording,
  }) {
    // Running text keeps the reading measure however wide the card is.
    final field = EditorWidget(entryId: itemId, margin: EdgeInsets.zero);
    final editor = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: kProseMeasureWidth),
      child: recording == null
          ? field
          : FoldedWords(
              id: itemId,
              words: recording.entry?.entryText?.plainText.trimRight() ?? '',
              canFold:
                  recording is! EntryStateDirty &&
                  !recording.shouldShowEditorToolBar,
              lineLimit: 6,
              fullContent: field,
            ),
    );
    if (!stabilizeGeneratedText) return editor;

    // Transcription and image analysis update the source entry's `entryText`
    // directly rather than creating a nested AI response. Keep this editor in
    // the same viewport-stable size path as nested responses so a result above
    // the task viewport cannot displace the passage currently being read.
    return ViewportStableAnimatedSize(
      key: ValueKey('ai-generated-entry-text-size-$itemId'),
      child: editor,
    );
  }

  List<AiWorkAttribution> _transcriptAttributions(JournalAudio audio) =>
      audio.data.transcripts
          ?.map((transcript) => transcript.aiAttribution)
          .whereType<AiWorkAttribution>()
          .toList() ??
      const [];

  /// Whether the first body section under the header is a generated prompt's
  /// title row (coding or image prompt), which already has icon-button
  /// padding above it. A labels row renders ahead of the prompt when the
  /// entry has labels, and then the body opens with plain chips instead.
  static bool _bodyOpensWithPromptTitleRow(
    JournalEntity item, {
    required bool hasLabels,
  }) =>
      !hasLabels &&
      item is AiResponseEntry &&
      (item.data.type?.isPromptGenerationType ?? false);

  /// Interleaves ONE shared vertical-rhythm step (`cardItemSpacing`) *between*
  /// stacked body sections — but not before the first one. The header row is
  /// taller than its timestamp text (its 48px icon-button tap targets overhang
  /// below the baseline), so an explicit leading gap stacked on top of that
  /// overhang made the header→body gap visibly larger than every body→body and
  /// body→value gap, leaving the card front-loaded. Letting the overhang serve
  /// as the header→first-content gap evens the cadence top to bottom.
  List<Widget> _withRhythm(BuildContext context, List<Widget> sections) {
    final tokens = context.designTokens;
    final out = <Widget>[];
    for (var i = 0; i < sections.length; i++) {
      if (i > 0) out.add(SizedBox(height: tokens.spacing.cardItemSpacing));
      out.add(sections[i]);
    }
    return out;
  }
}

/// The compressed audio-entry view: one line describing the recording at
/// medium emphasis, truncated with an ellipsis. Renders nothing while the
/// entry has nothing to preview. Tapping it expands the full card, same as
/// the header chevron.
///
/// Prefers the newest AI summary's one-liner, which is written to *be* this
/// label. Falls back to the transcript's opening line for recordings that
/// have not been summarized — not yet, or never, because they are too short,
/// belong to no task, or were transcribed before summaries existed.
/// Lines of AI summary a collapsed audio card shows before it ellipsizes.
///
/// Enough for a real two-to-five-sentence summary to land, still far shorter
/// than the transcript the collapsed state exists to fold away.
const int _collapsedAudioSummaryMaxLines = 5;

/// Lines of raw transcript a collapsed audio card shows when it has no
/// summary yet. Stays at one: that text is a *preview* of what expanding
/// reveals in full, not a condensation of it, so giving it five lines would
/// just paste five lines of meeting notes into the list.
const int _collapsedAudioTranscriptMaxLines = 1;

class _CollapsedAudioOneLiner extends ConsumerWidget {
  const new({required this.audio, this.onTap});

  final JournalAudio audio;
  final Future<void> Function()? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = audioSummaryOneLiner(ref, audio.meta.id);
    final oneLiner = summary ?? audioEntryOneLiner(audio);
    if (oneLiner == null) return const SizedBox.shrink();
    final tokens = context.designTokens;
    // Two voices: a summary is the agent's words, so it reads in the agent's
    // violet behind its sparkle. The transcript's opening line is what the
    // user said, and stays in neutral ink.
    final isSummary = summary != null;
    final line = Text(
      oneLiner,
      // A summary clamped to one line is not a summary — at phone width the
      // first clause plus an ellipsis was all that survived, which is the
      // one thing summarizing an hour of meeting notes was meant to avoid.
      // Several lines still collapse the entry to a fraction of the full
      // transcript, so the collapsed card can afford them.
      maxLines: isSummary
          ? _collapsedAudioSummaryMaxLines
          : _collapsedAudioTranscriptMaxLines,
      overflow: TextOverflow.ellipsis,
      style: tokens.typography.styles.body.bodySmall.copyWith(
        color: isSummary
            ? tokens.colors.aiCard.accent
            : tokens.colors.text.mediumEmphasis,
      ),
    );
    final text = Padding(
      padding: EdgeInsets.only(top: tokens.spacing.step2),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: kProseMeasureWidth),
        child: !isSummary
            ? line
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Centred on the first text line (20 line height).
                  Padding(
                    padding: EdgeInsets.only(top: tokens.spacing.step1),
                    child: Icon(
                      LottiIcons.magic,
                      size: IconSizes.s,
                      color: tokens.colors.aiCard.accent,
                    ),
                  ),
                  SizedBox(width: tokens.spacing.step2),
                  Expanded(child: line),
                ],
              ),
      ),
    );
    final onTap = this.onTap;
    if (onTap == null) return text;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(tokens.radii.s),
        onTap: () => unawaited(onTap()),
        child: text,
      ),
    );
  }
}

/// The compressed image-entry view: a thumbnail with a short description of
/// what the image shows beside it, wrapping to at most two lines. Tapping it
/// expands the full card, same as the header chevron.
///
/// The thumbnail is the point. An image's payload IS the picture, so a
/// collapsed image that showed only text would be harder to place than the
/// expanded card it replaced — the reverse of the audio case, where the
/// verbose transcript is what the user wanted out of the way.
///
/// The line prefers the newest analysis's one-liner, which is written to be
/// exactly this label, and falls back to the image's own entry text — where
/// the legacy analysis path appends, and where a user's own caption lives.
/// With neither, the thumbnail stands alone.
class _CollapsedImagePreview extends ConsumerWidget {
  const new({required this.image, this.onTap});

  final JournalImage image;
  final Future<void> Function()? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final oneLiner =
        imageAnalysisOneLiner(ref, image.meta.id) ?? _entryTextPreview(image);

    final row = Padding(
      padding: EdgeInsets.only(top: tokens.spacing.step2),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(tokens.radii.s),
            child: SizedBox(
              height: ControlSizes.mediaThumbnail,
              width: ControlSizes.mediaThumbnail,
              child: CardImageWidget(
                journalImage: image,
                height: ControlSizes.mediaThumbnail.round(),
                fit: BoxFit.cover,
              ),
            ),
          ),
          SizedBox(width: tokens.spacing.step3),
          Expanded(
            child: oneLiner == null
                ? const SizedBox.shrink()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        oneLiner,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.typography.styles.body.bodySmall.copyWith(
                          color: tokens.colors.text.mediumEmphasis,
                        ),
                      ),
                      // The same caption the expanded card carries, so a
                      // collapsed photo says who wrote the line above it
                      // rather than leaving a model's words in the ink of
                      // the user's own caption. It hides itself when the
                      // image carries no AI work at all.
                      Padding(
                        padding: EdgeInsets.only(top: tokens.spacing.step1),
                        child: AiAttributionSummary(
                          key: const ValueKey('image-analysis-attribution'),
                          artifact: AiArtifactReference(
                            type: AiArtifactType.journalImage,
                            id: image.id,
                          ),
                          attribution: image.data.aiAttribution,
                          asCaption: true,
                          includeTopSpacing: false,
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );

    final onTap = this.onTap;
    if (onTap == null) return row;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(tokens.radii.s),
        onTap: () => unawaited(onTap()),
        child: row,
      ),
    );
  }

  /// First non-empty line of the image's own text, whitespace collapsed.
  static String? _entryTextPreview(JournalImage image) {
    final text = image.entryText?.plainText.trim();
    if (text == null || text.isEmpty) return null;
    return text.replaceAll(RegExp(r'\s+'), ' ');
  }
}

/// Animates expand/collapse with synchronized size and opacity transitions.
///
/// Uses [SizeTransition] (clips from bottom, no squishing) combined with
/// [FadeTransition] for a smooth reveal/hide effect.
class _CollapsibleBody extends StatefulWidget {
  const new({
    required this.isCollapsed,
    required this.child,
  });

  final bool isCollapsed;
  final Widget child;

  @override
  State<_CollapsibleBody> createState() => _CollapsibleBodyState();
}

class _CollapsibleBodyState extends State<_CollapsibleBody>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _sizeAnimation;
  late final Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppTheme.collapseAnimationDuration,
      vsync: this,
      value: widget.isCollapsed ? 0.0 : 1.0,
    );
    // Symmetric smooth easing in BOTH directions. The old easeOutCubic reverse
    // curve front-loaded the collapse (most of the height vanished in the first
    // frames), so it lurched and felt abrupt next to the eased expand;
    // easeInOutCubic both ways gives the same calm accel/decel opening and
    // closing.
    _sizeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
    // Tie content opacity to the box being open in BOTH directions (no separate
    // reverse curve): it fades in only once the box has grown on expand, and
    // fades out before the box shrinks on collapse, so the content never
    // visibly squishes as the height changes.
    _opacityAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.3, 1, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(_CollapsibleBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isCollapsed != oldWidget.isCollapsed) {
      if (widget.isCollapsed) {
        _controller.reverse();
      } else {
        _controller.forward();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizeTransition(
      sizeFactor: _sizeAnimation,
      alignment: AlignmentGeometry.topStart,
      child: FadeTransition(
        opacity: _opacityAnimation,
        child: widget.child,
      ),
    );
  }
}
