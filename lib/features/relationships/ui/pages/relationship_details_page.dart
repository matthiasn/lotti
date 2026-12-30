import 'dart:async';
import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/state/agent_query_providers.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/empty_states/design_system_empty_state.dart';
import 'package:lotti/features/design_system/components/layout/detail_content_width.dart';
import 'package:lotti/features/design_system/components/layout/detail_split_view.dart';
import 'package:lotti/features/design_system/components/spinners/design_system_spinner.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/ui/create/entry_creation_service.dart';
import 'package:lotti/features/relationships/model/person_name.dart';
import 'package:lotti/features/relationships/model/person_timeline.dart';
import 'package:lotti/features/relationships/model/relationship_agent_identity.dart';
import 'package:lotti/features/relationships/model/relationship_meetings.dart';
import 'package:lotti/features/relationships/repository/relationship_repository.dart';
import 'package:lotti/features/relationships/service/check_in_transcription_service.dart';
import 'package:lotti/features/relationships/service/person_photo_timeline_trigger.dart';
import 'package:lotti/features/relationships/state/person_page_ready_provider.dart';
import 'package:lotti/features/relationships/state/relationship_agent_providers.dart';
import 'package:lotti/features/relationships/state/relationships_providers.dart';
import 'package:lotti/features/relationships/ui/model/people_list_model.dart';
import 'package:lotti/features/relationships/ui/widgets/paused_reminder_callout.dart';
import 'package:lotti/features/relationships/ui/widgets/person_avatar_sheet.dart';
import 'package:lotti/features/relationships/ui/widgets/person_brief_card.dart';
import 'package:lotti/features/relationships/ui/widgets/person_capture_sheet.dart';
import 'package:lotti/features/relationships/ui/widgets/person_contact_row.dart';
import 'package:lotti/features/relationships/ui/widgets/person_cover.dart';
import 'package:lotti/features/relationships/ui/widgets/person_cover_scroll.dart';
import 'package:lotti/features/relationships/ui/widgets/person_create_menu.dart';
import 'package:lotti/features/relationships/ui/widgets/person_header.dart';
import 'package:lotti/features/relationships/ui/widgets/person_meeting_sheet.dart';
import 'package:lotti/features/relationships/ui/widgets/person_note_sheet.dart';
import 'package:lotti/features/relationships/ui/widgets/person_task_actions.dart';
import 'package:lotti/features/relationships/ui/widgets/person_timeline_view.dart';
import 'package:lotti/features/relationships/ui/widgets/post_interaction_prompt.dart';
import 'package:lotti/features/relationships/ui/widgets/relationship_action_bar.dart';
import 'package:lotti/features/relationships/ui/widgets/relationship_briefing_card.dart';
import 'package:lotti/features/relationships/ui/widgets/relationship_chat_sheet.dart';
import 'package:lotti/features/relationships/ui/widgets/unsorted_capture_offer.dart';
import 'package:lotti/features/tasks/state/task_due_day_provider.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/image_import.dart';
import 'package:lotti/logic/video_import.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/widgets/layout/first_load_hold.dart';
import 'package:lotti/widgets/layout/viewport_stable_animated_size.dart';
import 'package:lotti/widgets/modal/confirmation_modal.dart';
import 'package:material_ui/material_ui.dart';

/// One person's page (design panel 2026-10-15): who they are, what to know
/// before you talk, and everything that happened and will happen, in time
/// order — one story rather than a stack of cards.
///
/// The hero and the header block with the cadence pills, the person's
/// labelled ways to reach them, then *Before you talk* — the user's own
/// notes for next time over the agent's briefing — then the notes pinned
/// *About* them, then their timeline (ADR 0138): check-ins, notes, voice
/// notes, photos, tasks and meetings, a card per section. The sticky bar
/// captures — the mic, recording in place, and **+** for everything else.
///
/// On the desktop split the same page sits centred in the detail pane, no
/// wider than an event's page ([kEventsContentMaxWidth]). Deleting cascades
/// through the repository, the agent and the reminder (the same three legs as
/// before).
class RelationshipDetailsPage extends ConsumerStatefulWidget {
  const new({required this.relationshipId, this.onBack, super.key});

  final String relationshipId;

  /// Where back leads when the page was not opened from the People tab.
  final VoidCallback? onBack;

  @override
  ConsumerState<RelationshipDetailsPage> createState() =>
      _RelationshipDetailsPageState();
}

class _RelationshipDetailsPageState
    extends ConsumerState<RelationshipDetailsPage> {
  PersonTimelineFilter _filter = PersonTimelineFilter.all;
  final _scrollController = ViewportStableScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  String get relationshipId => widget.relationshipId;

  @override
  void didUpdateWidget(RelationshipDetailsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The desktop split keeps this state when another person is picked: a
    // filter chosen for one person's history is not a choice about theirs.
    if (oldWidget.relationshipId != relationshipId) {
      _filter = PersonTimelineFilter.all;
    }
  }

  Future<void> _handleDelete(
    BuildContext context,
    RelationshipEntry relationship,
  ) async {
    final confirmed = await showConfirmationModal(
      context: context,
      title: context.messages.relationshipDeleteConfirmTitle(
        relationship.data.title,
      ),
      message: context.messages.relationshipDeleteConfirmMessage,
      confirmLabel: context.messages.deleteButton,
    );
    if (!confirmed || !context.mounted) return;

    final logger = ref.read(domainLoggerProvider);
    try {
      final deleted = await ref
          .read(relationshipRepositoryProvider)
          .deleteRelationship(relationship.id);
      if (deleted) {
        // The cascade's agent leg (ADR 0059 Decision 7): contained —
        // the person is gone either way, and a failed agent teardown is
        // repaired by runtime maintenance, not by failing this delete.
        unawaited(() async {
          try {
            await ref
                .read(relationshipAgentServiceProvider)
                .handleRelationshipDeleted(relationship.id);
          } catch (_) {
            // Logged by the service layer where possible; never surfaced.
          }
        }());
        // The cascade's reminder leg (ADR 0037 §5): an alarm armed weeks
        // ago would otherwise still fire, naming someone the user deleted.
        // Destroying the agent stops Phase A from clearing it later, so
        // this cannot be left to the next tick.
        //
        // Guarded like the agent leg, and for the same reason: `ref.read`
        // itself throws once this widget is disposed, and the await above is
        // long enough for that to happen. Unguarded it would surface as
        // "could not delete" for a delete that succeeded.
        unawaited(() async {
          try {
            await ref
                .read(relationshipReminderServiceProvider)
                .clearFor(relationship.id);
          } catch (_) {
            // clearFor is non-throwing by contract; this guards the read.
          }
        }());
      }
      if (!context.mounted) return;
      if (deleted) {
        beamToNamed('/people');
      } else {
        context.showToast(
          tone: DesignSystemToastTone.error,
          title: context.messages.relationshipErrorDeleteFailed,
        );
      }
    } catch (e, s) {
      logger.error(
        LogDomain.general,
        e,
        stackTrace: s,
        subDomain: 'RelationshipDetailsPage',
        message: 'Failed to delete relationship',
      );
      if (context.mounted) {
        context.showToast(
          tone: DesignSystemToastTone.error,
          title: context.messages.relationshipErrorDeleteFailed,
        );
      }
    }
  }

  /// Leaves the page. On a phone the page was pushed and pops; on the
  /// desktop split it is the detail pane, and leaving means clearing the
  /// selection so the list stands alone again.
  /// The page's two ways into the composer. A call or message just placed
  /// to this person is logged as that — channel, start and minutes — exactly
  /// as the offer under the name would, because reaching for the big button
  /// instead of the offer is the same intent. Otherwise the composer starts
  /// from how the two of you last connected ([latest]) rather than always
  /// from *In person*: for someone you phone every week, the chip is then
  /// already right.
  Future<void> _openComposer(
    BuildContext context, {
    required CheckInEntry? latest,
  }) async {
    await openCheckInForPerson(
      context: context,
      ref: ref,
      relationshipId: relationshipId,
      fallbackInteractionType: latest?.data.interactionType,
    );
  }

  void _back(BuildContext context) {
    if (widget.onBack case final onBack?) return onBack();
    if (isDesktopLayout(context)) {
      beamToNamed('/people');
      return;
    }
    Navigator.of(context).maybePop();
  }

  /// What stands in for the page while there is no person to show: back, and
  /// [body] in the middle.
  Widget _stateShell(BuildContext context, Widget body) => Scaffold(
    body: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(context.designTokens.spacing.step3),
            // The chevron the person hero and a check-in lead back with.
            child: DesignSystemIconAction(
              key: const ValueKey('person-page-state-back'),
              icon: LottiIcons.chevronLeft,
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: () => _back(context),
            ),
          ),
          Expanded(child: Center(child: body)),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => FirstLoadHold(
    subject: relationshipId,
    ready: personPageReadyProvider(relationshipId),
    loading: _stateShell(
      context,
      DesignSystemSpinner(semanticsLabel: context.messages.commonLoading),
    ),
    child: _page(context),
  );

  Widget _page(BuildContext context) {
    final tokens = context.designTokens;
    final detailAsync = ref.watch(
      relationshipDetailControllerProvider(relationshipId),
    );
    // Keep the last rendered detail during background reloads.
    final detail = detailAsync.value;

    if (detail == null) {
      // The error is checked first: while Riverpod retries a failed read the
      // state is loading *and* errored, and the retry's backoff must not
      // read as a load still on its way (the editor's rule). Resolved-null
      // means the person is gone — deleted here or on another device — which
      // is not an error, so it says so instead of alarming.
      final messages = context.messages;
      final Widget body;
      if (detailAsync.hasError) {
        body = DesignSystemEmptyState(
          key: const ValueKey('person-page-load-failed'),
          icon: LottiIcons.warning,
          title: messages.relationshipPageLoadFailed,
          action: DesignSystemButton(
            key: const ValueKey('person-page-retry'),
            label: messages.relationshipTryAgain,
            variant: DesignSystemButtonVariant.secondary,
            onPressed: () => ref.invalidate(
              relationshipDetailControllerProvider(relationshipId),
            ),
          ),
        );
      } else if (detailAsync.isLoading) {
        body = DesignSystemSpinner(semanticsLabel: messages.commonLoading);
      } else {
        body = DesignSystemEmptyState(
          key: const ValueKey('person-page-not-found'),
          icon: LottiIcons.people,
          title: messages.relationshipNotFound,
        );
      }
      return _stateShell(context, body);
    }

    final relationship = detail.relationship;
    final checkIns = detail.checkIns;
    final latest = checkIns.firstOrNull;
    final lastMeeting = relationshipLastMeeting(
      detail.timelineEntries,
      clock.now(),
    );
    final item = (
      relationship: relationship,
      lastCheckIn: latest,
      lastMeeting: lastMeeting,
    );
    final categoryId = relationship.meta.categoryId;

    // The health band is not read here: it belongs to the briefing card,
    // which is the only surface that can date it ("Thriving · as of 3 h
    // ago"). An undated copy of the same word in the header said the fact
    // twice and said it less truthfully, so the page no longer watches the
    // report at all.
    //
    // Whether an agent *can be talked to* is a different question from
    // whether reminders are on, and the hero needs the first one. Unmarking
    // a person, or making them dormant, stops the cadence but deliberately
    // keeps the agent and its conversation (`RelationshipAgentService`),
    // so gating the chat on enrolment would remove the only ordinary way
    // back into a chat that still exists. Once an identity row exists it
    // is the chat pane's own question — an ACTIVE relationship agent — and
    // enrolment no longer counts: pausing or destroying keeps the row (for
    // audit, and `ensureAgentForRelationship` preserves the lifecycle on
    // re-enrolment), so an enrolled person with a destroyed agent is a
    // persistent state, and a button there led to the pane's unavailable
    // screen. Only while no row exists yet — an enrolled person whose agent
    // has not named itself — does enrolment stand in for it.
    final agentId = relationshipAgentIdFor(relationshipId);
    final identity = ref.watch(agentIdentityProvider(agentId)).value;
    final hasAgent = identity == null
        ? isEnrolled(relationship)
        : usableRelationshipAgent(identity) != null;
    final personName = relationship.shortName;
    // The timeline's Upcoming / Today / This week, the cadence pill and the
    // Today / Yesterday dates turn over at midnight with no write to say so.
    ref.watch(taskDueDayProvider);
    final now = clock.now();
    final upcoming = buildPersonTimeline(
      now: now,
      checkIns: const [],
      entries: detail.timelineEntries,
      tasks: const [],
    ).sections.where((s) => s.kind == PersonTimelineSectionKind.upcoming);
    final nextMeeting = upcoming.isEmpty
        ? null
        : upcoming.first.items.whereType<TimelineMeeting>().firstOrNull;
    final timeline = buildPersonTimeline(
      now: now,
      checkIns: checkIns,
      entries: detail.timelineEntries,
      tasks: detail.linkedTasks,
      checkInEntries: detail.checkInEntries,
      filter: _filter,
    );
    final tasks = PersonTaskActions(
      relationshipId: relationshipId,
      linkedTaskIds: {for (final task in detail.linkedTasks) task.meta.id},
      personName: personName,
      categoryId: categoryId,
    );
    final actions = (
      openCheckIn: (CheckInEntry checkIn) => beamToNamed(
        '/people/$relationshipId/check-ins/${checkIn.meta.id}',
      ),
      openNote: (JournalEntry note) => showPersonNoteSheet(
        context: context,
        person: relationship,
        note: note,
      ),
      openEntry: (JournalEntity entry) {
        final eventRoute = '/events/${entry.meta.id}';
        // A meeting shows here even with the Events tab off, and then its
        // page cannot be reached.
        final opensEvent =
            entry is JournalEvent &&
            ref.read(navServiceProvider).canBeamTo(eventRoute);
        beamToNamed(opensEvent ? eventRoute : '/journal/${entry.meta.id}');
      },
      openTask: (Task task) => beamToNamed('/tasks/${task.meta.id}'),
      unlinkTask: (Task task) => tasks.unlinkTask(context, ref, task),
      sortVoiceNote: (JournalAudio audio) => showPersonCaptureSheet(
        context: context,
        person: relationship,
        sortAgain: (
          audioId: audio.meta.id,
          transcript: audio.entryText?.plainText ?? '',
        ),
      ),
      // The person's names corrected, and the one-line summary the row
      // leads with — what a check-in's recording asks for in the first place.
      retryTranscript: (JournalAudio audio) => ref
          .read(checkInTranscriptionServiceProvider)
          .transcribe(
            audioEntryId: audio.meta.id,
            relationshipId: relationshipId,
            summarize: true,
          ),
      correctionsSettled: (JournalAudio audio, {required bool summaryComing}) =>
          ref
              .read(checkInTranscriptionServiceProvider)
              .correctionsSettled(
                audioEntryId: audio.meta.id,
                relationshipId: relationshipId,
                summarize: !summaryComing,
              ),
    );

    Future<void> create() async {
      final choice = await showPersonCreateMenu(
        context: context,
        personName: personName,
      );
      if (choice == null || !context.mounted) return;
      switch (choice) {
        case PersonCreateChoice.note:
          await showPersonNoteSheet(context: context, person: relationship);
        case PersonCreateChoice.task:
          await tasks.pickTask(context, ref);
        case PersonCreateChoice.photos:
          final trigger = ref.read(personPhotoTimelineTriggerProvider);
          await importImagesForPlatform(
            context,
            linkedId: relationshipId,
            categoryId: categoryId,
            analysisTrigger: trigger,
            // A photo the journal already holds is linked, not created, so
            // the trigger's analysis never runs for it; it still belongs on
            // the timeline, through the same logged link.
            onExisting: (entryId) => trigger.putOnTimeline(
              personId: relationshipId,
              entryId: entryId,
            ),
          );
        case PersonCreateChoice.pastePhoto:
          await ref
              .read(entryCreationServiceProvider)
              .pasteImage(
                context,
                linkedId: relationshipId,
                categoryId: categoryId,
                analysisTrigger: ref.read(personPhotoTimelineTriggerProvider),
              );
        case PersonCreateChoice.videos:
          final trigger = ref.read(personPhotoTimelineTriggerProvider);
          await ref
              .read(videoImporterProvider)
              .importForPlatform(
                context,
                linkedId: relationshipId,
                categoryId: categoryId,
                onImported: (entryId) => trigger.putOnTimeline(
                  personId: relationshipId,
                  entryId: entryId,
                ),
              );
        case PersonCreateChoice.checkIn:
          await _openComposer(context, latest: latest);
        case PersonCreateChoice.meeting:
          await showPersonMeetingSheet(context: context, person: relationship);
      }
    }

    // The page's blocks sit a `step5` apart, not the cards' `sectionGap`:
    // header, notes, briefing, About and timeline are one person's page,
    // and a section gap between each read as a stack of separate cards
    // (design review 2026-10-17: "airy overall, vertically").
    final blockGap = tokens.spacing.step5;
    final gap = SizedBox(height: blockGap);
    // Every block is keyed. A list matches its children by position unless
    // it can match a key, and these blocks come and go above one another —
    // a check-in with notes for next time puts the brief card above the
    // agent's card — so an unkeyed block below the change was torn down and
    // built again on the reload that brought the check-in, folding a card
    // the reader had opened. The rule this keeps: `stay-while-reload` in
    // knowledge/conventions.
    PersonStateRow stateRow({
      required bool alignEnd,
      double bottomGap = 0,
    }) => PersonStateRow(
      key: const ValueKey('person-block-state'),
      item: item,
      alignEnd: alignEnd,
      bottomGap: bottomGap,
      // Overdue, the line is the way to plan the conversation it asks for.
      // The sheet reports its own failures, as the note sheet does.
      onPlanMeeting: () =>
          showPersonMeetingSheet(context: context, person: relationship),
    );
    // Under the cover, which says who this is.
    List<Widget> whoBlock({required bool wide}) => [
      gap,
      PersonContactRow(
        key: const ValueKey('person-block-contact'),
        relationship: relationship,
        bottomGap: wide || !PersonStateRow.showsFor(item)
            ? blockGap
            : tokens.spacing.step3,
      ),
      // On a wide page this row stands across from the buttons, at the head
      // of the timeline's column.
      if (!wide) stateRow(alignEnd: false, bottomGap: blockGap),
      // Under the person's cover: the reminder the user just tapped says it
      // is paused, and until when.
      PausedReminderCallout(
        key: const ValueKey('person-block-paused'),
        relationshipId: relationshipId,
        bottomGap: blockGap,
      ),
      // Renders nothing until the user comes back from a call placed on
      // this page; then it is the most time-sensitive thing here, so it
      // sits where they land.
      PostInteractionPrompt(
        key: const ValueKey('person-block-post-call'),
        relationshipId: relationshipId,
        bottomGap: blockGap,
      ),
      // A spoken capture the app was closed on before its review: offered
      // again here, where it was recorded.
      UnsortedCaptureOffer(
        key: const ValueKey('person-block-unsorted-capture'),
        relationshipId: relationshipId,
        personName: personName,
        entries: detail.timelineEntries,
        onSort: actions.sortVoiceNote,
        bottomGap: blockGap,
      ),
    ];
    final nextTime = PersonBriefCard.sourceOf(checkIns);
    final hasNotes = PersonBriefCard.hasContent(nextTime);
    // What to know before you talk: one card whose headline is the user's
    // own note to bring up — never under the agent's tint, so their words
    // read as theirs — with what to avoid and the next meeting under it;
    // then the agent's briefing, then what they pinned About the person.
    final showMeeting = nextMeeting != null;
    List<Widget> briefing({required bool compact}) => [
      if (hasNotes || (showMeeting && compact)) ...[
        PersonBriefCard(
          key: const ValueKey('person-block-brief'),
          source: nextTime,
          meeting: nextMeeting,
          // On a wide pane the timeline's own Upcoming row sits right beside
          // this rail and says it already; the card still keys its notes to
          // the meeting.
          showMeetingRow: compact,
          now: now,
          onOpenSource: hasNotes ? () => actions.openCheckIn(nextTime!) : null,
          onOpenMeeting: nextMeeting == null
              ? null
              : () => actions.openEntry(nextMeeting.event),
        ),
        SizedBox(height: tokens.spacing.step3),
      ],
      // Always present: an unenrolled person gets the offer that explains
      // what reminders turn on.
      RelationshipBriefingCard(
        key: const ValueKey('person-block-briefing'),
        relationship: relationship,
        checkIns: checkIns,
        lastMeeting: lastMeeting,
      ),
      // On a phone the folded rows under the card are one list of doors,
      // not sections of their own: they sit a step apart, not a section gap.
      if (timeline.pinned.isNotEmpty) ...[
        if (compact) SizedBox(height: tokens.spacing.step3) else gap,
        PersonAboutSection(
          key: const ValueKey('person-block-about'),
          personName: personName,
          pinned: timeline.pinned,
          onOpen: actions.openNote,
          compact: compact,
        ),
      ],
      gap,
    ];

    final bar = RelationshipActionBar(
      person: relationship,
      onAdd: () => unawaited(create()),
    );

    return Scaffold(
      backgroundColor: tokens.colors.background.level01,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final bottomInset = MediaQuery.paddingOf(context).bottom;
          // A wide pane is split as a goal's page is: the person — header,
          // what to know before you talk, About — on the left, and the
          // history beside it on the right, each scrolling on its own, so
          // what to know never scrolls away with the history (design panel
          // 2026-10-15).
          final wide = DetailSplitView.fits(constraints.maxWidth);
          final rowInset = tokens.spacing.step3;
          // The timeline grows without bound and renders lazily in its own
          // sliver. It is outdented by its rows' own inset, so a row's tile
          // sits on the column's text edge and its hover fill reaches into
          // the gutter.
          Widget timelineSliver(EdgeInsets insets) => SliverPadding(
            padding: insets.copyWith(
              left: math.max(0, insets.left - rowInset),
              right: math.max(0, insets.right - rowInset),
            ),
            sliver: PersonTimelineSliver(
              timeline: timeline,
              summaries: detail.recordingSummaries,
              personName: personName,
              filter: _filter,
              onFilter: (filter) => setState(() => _filter = filter),
              actions: actions,
              now: now,
            ),
          );
          final hasPicture = relationship.data.bannerImageId != null;
          Widget cover(PersonCoverExtent extent) => PersonCover(
            key: const ValueKey('person-hero'),
            relationship: relationship,
            lastContactAt: item.lastContactAt,
            extent: extent,
            onBack: () => _back(context),
            // Desktop: the side sheet over this page. A phone pushes the
            // conversation as its own page.
            onTalkToAgent: () => isDesktopLayout(context)
                ? showRelationshipChatSheet(
                    context,
                    relationshipId: relationshipId,
                  )
                : beamToNamed('/people/$relationshipId/chat'),
            onDelete: () => _handleDelete(context, relationship),
            hasAgent: hasAgent,
            onAvatarTap: () => showPersonAvatarSheet(
              context: context,
              relationship: relationship,
            ),
          );
          Widget pageBody(
            BuildContext context,
            BoxConstraints constraints, {
            required Widget header,
            Widget? filler,
          }) {
            final bottomInset = MediaQuery.paddingOf(context).bottom;
            final insets = detailContentInsets(
              context,
              availableWidth: constraints.maxWidth,
            );
            return CustomScrollView(
              // The controller of [page], so a tap on the status bar finds
              // it too.
              primary: true,
              // A couple of screens either way, as the chat keeps: at the
              // default 250 a row was dropped as soon as it left the screen
              // and built again on the way back up — its photos resolved
              // and decoded again in front of the reader.
              scrollCacheExtent: const ScrollCacheExtent.pixels(2000),
              slivers: [
                header,
                SliverPadding(
                  padding: insets,
                  // One box, always built — never a lazy list. A list drops
                  // these blocks once they are a cache extent behind the
                  // reader and builds them again, bottom-up, on the way back;
                  // most read something on being built (the post-call offer,
                  // the paused reminder, the briefing), so they came back at
                  // one height and settled at another. The list then had to
                  // correct the scroll offset, which put the block outside
                  // the cache again — dropped, rebuilt, corrected, for as
                  // long as the reader kept scrolling up slowly: the history
                  // snapped back to one place, and only a fling got past it.
                  sliver: SliverToBoxAdapter(
                    // The briefing is rewritten, asks something or fails
                    // while the reader is down in the history: none of it
                    // may move what they read.
                    child: ViewportStableColumn(
                      key: ValueKey('person-blocks-$relationshipId'),
                      controller: _scrollController,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ...whoBlock(wide: wide),
                        ...briefing(compact: !wide),
                      ],
                    ),
                  ),
                ),
                if (!wide) timelineSliver(insets),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: bottomInset + tokens.spacing.sectionGap,
                  ),
                ),
                ?filler,
              ],
            );
          }

          // The person's column — cover, contact buttons, briefing and, on a phone,
          // the timeline — with the capture bar docked under it: its own
          // Scaffold, so on a wide pane the bar sits on the person's column,
          // as a goal's sits on the goal's, and never covers the timeline.
          // extendBody so the glass strip's BackdropFilter has content
          // underneath to blur; the Scaffold reserves the bar's height as the
          // body's bottom inset, which the trailing spacer consumes.
          Widget page({
            required Widget header,
            Widget? filler,
          }) => PrimaryScrollController(
            controller: _scrollController,
            child: Scaffold(
              backgroundColor: tokens.colors.background.level01,
              extendBody: true,
              bottomNavigationBar: bar,
              // A LayoutBuilder for two reasons: MediaQuery.paddingOf below
              // it reads this Scaffold's value, and the column is centred
              // within the width the page actually has.
              body: LayoutBuilder(
                builder: (context, constraints) => pageBody(
                  context,
                  constraints,
                  header: header,
                  filler: filler,
                ),
              ),
            ),
          );

          if (!wide) {
            return page(
              header: PersonCoverSliver(
                controller: _scrollController,
                hasPicture: hasPicture,
                cover: cover,
              ),
            );
          }
          final split = PersonCoverSplit(
            detailsController: _scrollController,
            hasPicture: hasPicture,
            cover: cover,
            details: (header, filler) => page(header: header, filler: filler),
            timeline: (controller, header, filler) => LayoutBuilder(
              builder: (context, constraints) {
                final insets = detailContentInsets(
                  context,
                  availableWidth: constraints.maxWidth,
                );
                return CustomScrollView(
                  controller: controller,
                  // As the person's column keeps, so photos in rows a little
                  // off screen are not decoded again on the way back.
                  scrollCacheExtent: const ScrollCacheExtent.pixels(2000),
                  slivers: [
                    header,
                    SliverPadding(
                      padding: insets.copyWith(top: blockGap),
                      sliver: SliverToBoxAdapter(
                        child: stateRow(alignEnd: true),
                      ),
                    ),
                    timelineSliver(insets),
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: bottomInset + tokens.spacing.sectionGap,
                      ),
                    ),
                    filler,
                  ],
                );
              },
            ),
          );
          // The measure of an event's page, so a large window does not pull
          // the two halves apart.
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: kEventsContentMaxWidth,
              ),
              child: split,
            ),
          );
        },
      ),
    );
  }
}
