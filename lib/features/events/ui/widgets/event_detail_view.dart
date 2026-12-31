import 'dart:math' as math;

import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/supported_language.dart';
import 'package:lotti/features/agents/ui/agent_surface_menu.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/context_menus/design_system_context_menu.dart';
import 'package:lotti/features/design_system/components/dividers/design_system_divider.dart';
import 'package:lotti/features/design_system/components/ds_quiet_ink.dart';
import 'package:lotti/features/design_system/components/layout/detail_content_width.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/ds_surface_elevation.dart';
import 'package:lotti/features/design_system/theme/photo_chrome_tokens.dart';
import 'package:lotti/features/events/ui/model/event_view_data.dart';
import 'package:lotti/features/events/ui/widgets/event_cover_image.dart';
import 'package:lotti/features/events/ui/widgets/event_novelty_question.dart';
import 'package:lotti/features/events/ui/widgets/event_overlay_pill.dart';
import 'package:lotti/features/events/ui/widgets/event_passive_summary_card.dart';
import 'package:lotti/features/events/ui/widgets/event_people_row.dart';
import 'package:lotti/features/events/ui/widgets/event_photo_gallery.dart';
import 'package:lotti/features/events/ui/widgets/event_places_section.dart';
import 'package:lotti/features/events/ui/widgets/event_project_row.dart';
import 'package:lotti/features/events/ui/widgets/event_section_header.dart';
import 'package:lotti/features/events/ui/widgets/event_star_rating.dart';
import 'package:lotti/features/events/ui/widgets/event_status_picker.dart';
import 'package:lotti/features/events/ui/widgets/event_timeline.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/linked_task_row.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/themes/event_status_colors.dart';
import 'package:lotti/themes/theme.dart';
import 'package:lotti/widgets/layout/report_height.dart';
import 'package:lotti/widgets/layout/viewport_stable_animated_size.dart';
import 'package:material_ui/material_ui.dart';

part 'event_detail_view_hero_content_part.dart';

/// The redesigned event detail surface: a photographic hero header carrying the
/// event's identity (cover, title, when/where, status, rating), followed by an
/// AI summary, a vertical timeline of linked entries and — once the event has
/// any — its prep/follow-up tasks. On wide screens with tasks the body splits
/// into a main column (summary + timeline) and a tasks rail; otherwise it is
/// one column.
///
/// Editing happens inline: the title is tap-to-rename, the category/status pills
/// and the rating open pickers — so the page never bounces to a separate
/// editor. Adding to the event is the job of the [bottomBar] the page docks
/// along the bottom edge (add a linked task, record, the Add sheet), the same
/// bar an entry's page ends in: the sections carry no add buttons of their own,
/// and the Tasks section appears only once a task is linked. An empty timeline
/// shows a quiet hint pointing at that bar rather than a blank void. All
/// mutations are surfaced as callbacks; with none wired the view is read-only.
class EventDetailView extends StatelessWidget {
  const new({
    required this.data,
    this.people = const [],
    this.onOpenPerson,
    this.onEditPeople,
    this.project,
    this.onOpenProject,
    this.onEditProject,
    this.recapOneLiner,
    this.onBack,
    this.onRenameTitle,
    this.onTapCategory,
    this.onTapStatus,
    this.onTapLanguage,
    this.onTapDateTime,
    this.onSetRating,
    this.onSetNovelty,
    this.onAddCover,
    this.onChangeCover,
    this.onShowInTunnel,
    this.onShare,
    this.onSetCover,
    this.onDelete,
    this.onOpenTimelineEntry,
    this.onOpenPhoto,
    this.onUnlinkTimelineEntry,
    this.onOpenTask,
    this.aiSummaryCard,
    this.report,
    this.bottomBar,
    super.key,
  });

  final EventDetailData data;

  /// Who the event was with — the people whose timeline holds it.
  final List<EventPerson> people;

  /// Opens a person's page (receives their relationship id).
  final ValueChanged<String>? onOpenPerson;

  /// Opens the picker for who was there. Null leaves the people read-only.
  final VoidCallback? onEditPeople;

  /// The project the event belongs to.
  final EventProject? project;

  /// Opens the page of [project]. Null while that cannot be reached.
  final VoidCallback? onOpenProject;

  /// Opens the picker for the project. Null leaves it read-only.
  final VoidCallback? onEditProject;

  /// The event agent's one-line recap of what happened, carried in the hero
  /// under the title. The whole recap is a tap away, through [aiSummaryCard].
  final String? recapOneLiner;
  final VoidCallback? onBack;

  /// Inline rename — receives the new (trimmed-by-caller) title.
  final ValueChanged<String>? onRenameTitle;

  /// Opens the category / status / date-time pickers. The rating is set
  /// directly.
  final VoidCallback? onTapCategory;
  final VoidCallback? onTapStatus;

  /// Opens the language picker for the event's record (see
  /// `EventData.languageCode`).
  final VoidCallback? onTapLanguage;
  final VoidCallback? onTapDateTime;
  final ValueChanged<double>? onSetRating;
  final ValueChanged<EventNovelty?>? onSetNovelty;

  /// Adds a cover photo (shown only while the event has no cover).
  final VoidCallback? onAddCover;

  /// Changes the cover photo through the picker, offered only in the hero's
  /// overflow menu once the event has a cover.
  final VoidCallback? onChangeCover;

  /// Opens the time tunnel at the event. Null for one it does not hold.
  final VoidCallback? onShowInTunnel;

  /// Lets the user pick what of the event to share. Null for one that holds
  /// nothing yet.
  final VoidCallback? onShare;

  /// Makes the linked photo with this id the cover, from the photo gallery:
  /// the full-screen viewer's "Set cover" pill reports the photo in view,
  /// awaits the write and undoes its optimistic state unless it was stored.
  final Future<bool> Function(String id)? onSetCover;

  /// Deletes the event (offered in the overflow menu).
  final VoidCallback? onDelete;

  /// Opens a timeline beat's source journal entry. When null, the rows render
  /// as static (and drop the trailing "open" chevron) so the affordance always
  /// matches the actual behavior.
  final ValueChanged<String>? onOpenTimelineEntry;

  /// Opens a timeline photo's analysis (receives the image's entry id). When
  /// null the photo is part of its row and opens the entry like the rest.
  final ValueChanged<String>? onOpenPhoto;

  /// Takes a timeline entry off the event (receives the entry id). When
  /// null the rows carry no menu.
  final ValueChanged<String>? onUnlinkTimelineEntry;

  /// Opens a linked task's detail page (receives the task id). When null a
  /// row opens its task the way the task page's linked tasks do
  /// (`LinkedTaskRow`'s own navigation), so a tap is never a dead end.
  final ValueChanged<String>? onOpenTask;

  /// Provider-backed AI summary card injected by the page (the event agent's
  /// living recap). When provided it replaces the passive [EventDetailData.summary]
  /// card; when null the view falls back to the passive summary.
  final Widget? aiSummaryCard;

  /// The report on the event, the user's own word on it, above what the
  /// agent made of it. Null for an event that is not over.
  final Widget? report;

  /// The sticky action bar for the bottom edge — the page docks the shared
  /// `EntryActionBar` here (add a linked task, record, the Add sheet). It sits
  /// in the Scaffold's `bottomNavigationBar` slot over an extended body, so
  /// its glass blur samples the scrolling content, and a trailing sliver
  /// consumes its height so the last section scrolls clear of it. Null leaves
  /// the bottom edge bare, for read-only renders.
  final Widget? bottomBar;

  /// At/above this body width the layout splits into two columns.
  static const double _twoColumnBreakpoint = 900;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final styles = tokens.typography.styles;

    return _HeroLayout(
      builder: (context, layout) => Scaffold(
        backgroundColor: dsPageSurface(context),
        // extendBody so the backdrop blur inside [bottomBar]'s glass strip has
        // body content underneath to sample. The Scaffold then publishes the
        // bar's height as the body's bottom inset, which the trailing sliver
        // below consumes — no magic-number bottom padding.
        extendBody: true,
        bottomNavigationBar: bottomBar,
        // MediaQuery.paddingOf below the LayoutBuilder reads the
        // Scaffold-modified value.
        body: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final framed = width >= kEventsWideMinWidth;
            final insets = detailContentInsets(
              context,
              availableWidth: width,
              maxWidth: kEventsContentMaxWidth,
            );
            // Less than half the window, so the summary starts above the fold.
            final coverHeight = (MediaQuery.sizeOf(context).height * 0.46)
                .clamp(
                  280.0,
                  framed ? 400.0 : 420.0,
                );
            final heroContent = _HeroContent(
              key: layout.contentKey,
              card: data.card,
              onBelowTitleHeight: layout.onBelowTitleHeight,
              // display2 is too large for a phone and truncates long titles.
              titleStyle: width < 600
                  ? styles.heading.heading1
                  : styles.display.display2,
              whenLabel: data.whenLabel,
              recapOneLiner: recapOneLiner,
              onRenameTitle: onRenameTitle,
              onTapCategory: onTapCategory,
              onTapStatus: onTapStatus,
              onTapLanguage: onTapLanguage,
              onTapDateTime: onTapDateTime,
              onSetRating: onSetRating,
              onSetNovelty: onSetNovelty,
              onAddCover: onAddCover,
            );
            return CustomScrollView(
              // The controller of [_HeroLayout], so a tap on the status bar
              // finds it too.
              primary: true,
              slivers: [
                ViewportStableSliver(
                  controller: layout.scrollController,
                  child: _HeroBar(
                    title: data.card.title,
                    framed: framed,
                    gutter: insets.left,
                    coverHeight: coverHeight,
                    layout: layout,
                    cover: _HeroCover(
                      card: data.card,
                      onContentHeight: layout.onContentHeight,
                      child: heroContent,
                    ),
                    onBack: onBack,
                    onDelete: onDelete,
                    onChangeCover: onChangeCover,
                    onShowInTunnel: onShowInTunnel,
                    onShare: onShare,
                  ),
                ),
                ViewportStableSliver(
                  controller: layout.scrollController,
                  child: SliverPadding(
                    padding: insets,
                    sliver: SliverToBoxAdapter(
                      child: framed
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(
                                tokens.radii.l,
                              ),
                              child: _HeroCover(
                                card: data.card,
                                minHeight: coverHeight,
                                onContentHeight: layout.onContentHeight,
                                child: heroContent,
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
                // Right under the cover, before anything is asked or told.
                ViewportStableSliver(
                  controller: layout.scrollController,
                  child: SliverPadding(
                    padding: framed ? insets : EdgeInsets.zero,
                    sliver: SliverToBoxAdapter(
                      child: data.photos.isNotEmpty
                          ? Padding(
                              padding: EdgeInsets.only(
                                top: tokens.spacing.step3,
                              ),
                              child: EventPhotoStrip(
                                // Another event starts at its first photo.
                                key: ValueKey('event-photos-${data.card.id}'),
                                photos: data.photos,
                                tileSize: framed
                                    ? tokens.spacing.step13
                                    : tokens.spacing.step12,
                                padding: framed ? EdgeInsets.zero : insets,
                                onSetCover: onSetCover,
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: insets.copyWith(
                    top: tokens.spacing.step4,
                    bottom: tokens.spacing.step10,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        // The tasks rail exists only once there are tasks; an
                        // event without any reads as one column at every width
                        // instead of a column beside an empty rail.
                        final twoColumn =
                            data.tasks.isNotEmpty &&
                            constraints.maxWidth >= _twoColumnBreakpoint;
                        return _body(
                          context,
                          scrollController: layout.scrollController,
                          twoColumn: twoColumn,
                        );
                      },
                    ),
                  ),
                ),
                // The docked bar's height — or, with none, the home-indicator
                // inset — so the last section can scroll fully clear of the
                // bottom edge instead of ending behind it.
                SliverPadding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.paddingOf(context).bottom,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// The main column, with the tasks above its timeline or in a rail beside it.
  ///
  /// Both keep the main column at the same place in the tree, so a first task
  /// or a resized window does not reset what its sections hold.
  Widget _body(
    BuildContext context, {
    required ViewportStableScrollController scrollController,
    required bool twoColumn,
  }) {
    final tokens = context.designTokens;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          // The recap, the report and a photo's caption are written while the
          // reader is further down: none of it may move what they read.
          child: ViewportStableColumn(
            key: ValueKey('event-body-${data.card.id}'),
            controller: scrollController,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ..._mainColumn(context, twoColumn: twoColumn),
              if (!twoColumn) SizedBox(height: tokens.spacing.step2),
            ],
          ),
        ),
        if (twoColumn) ...[
          SizedBox(width: tokens.spacing.step6),
          SizedBox(
            width: 320,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _tasksBlock(context, leadsColumn: true),
            ),
          ),
        ],
      ],
    );
  }

  List<Widget> _mainColumn(BuildContext context, {required bool twoColumn}) {
    final spacing = context.designTokens.spacing;
    final invites = [
      if (people.isEmpty && onEditPeople != null)
        EventPeopleRow(people: const [], onEditPeople: onEditPeople),
      if (project == null && onEditProject != null)
        EventProjectRow(project: null, onEdit: onEditProject),
    ];
    return [
      // The date/time lives in the hero now (single source); the body opens
      // into the summary + sections, after at most one question. The page injects the agent-backed
      // recap card when events are enabled; otherwise the passive summary shows.
      if (onSetNovelty case final answer?
          when data.card.canBeRated && data.card.novelty == null) ...[
        EventNoveltyQuestion(onAnswer: answer),
        SizedBox(height: context.designTokens.spacing.step4),
      ],
      ?report,
      if (aiSummaryCard != null)
        aiSummaryCard!
      else if (data.summary != null)
        EventPassiveSummaryCard(summary: data.summary!),
      // Who it was with and what it was part of, under what happened: a
      // section each once there is anything, and until then only the chip that
      // adds it.
      if (people.isNotEmpty) ...[
        EventSectionHeader(
          key: const ValueKey('event-people-heading'),
          title: context.messages.eventsPeopleSection,
          count: people.length,
        ),
        EventPeopleRow(
          key: const ValueKey('event-people'),
          people: people,
          onOpenPerson: onOpenPerson,
          onEditPeople: onEditPeople,
        ),
      ],
      if (project != null) ...[
        EventSectionHeader(
          key: const ValueKey('event-project-heading'),
          title: context.messages.projectPickerLabel,
        ),
        EventProjectRow(
          key: const ValueKey('event-project'),
          project: project,
          onOpen: onOpenProject,
          onEdit: onEditProject,
        ),
      ],
      if (invites.isNotEmpty) ...[
        SizedBox(height: spacing.step4),
        Wrap(
          key: const ValueKey('event-invites'),
          spacing: spacing.step2,
          runSpacing: spacing.step2,
          children: invites,
        ),
      ],
      // Where it was, once anything linked knows.
      if (data.places.isNotEmpty)
        EventPlacesSection(
          // Sections above come and go; the key keeps the switch through
          // that, and drops it when the page turns to another event.
          key: ValueKey('event-places-${data.card.id}'),
          duringEvent: data.placesDuringEvent,
          all: data.places,
        ),
      if (!twoColumn && data.tasks.isNotEmpty) ..._tasksBlock(context),
      EventSectionHeader(
        key: const ValueKey('event-timeline-heading'),
        title: context.messages.eventsTimelineSection,
        count: data.timeline.length,
      ),
      if (data.timeline.isEmpty)
        _EmptyTimelineHint(label: context.messages.eventsTimelineEmpty)
      else
        EventTimeline(
          key: const ValueKey('event-timeline'),
          entries: data.timeline,
          onOpenEntry: onOpenTimelineEntry,
          onOpenPhoto: onOpenPhoto,
          onUnlinkEntry: onUnlinkTimelineEntry,
        ),
    ];
  }

  /// The Tasks section. Only ever built with at least one task: the bar adds
  /// the first one, so an empty section would only repeat what the bar says.
  List<Widget> _tasksBlock(BuildContext context, {bool leadsColumn = false}) {
    return [
      EventSectionHeader(
        key: const ValueKey('event-tasks-heading'),
        title: context.messages.eventsTasksSection,
        count: data.tasks.length,
        leadsColumn: leadsColumn,
      ),
      // The task page's own linked-tasks rows, in its card, so a task looks
      // the same wherever it is linked from.
      DesignSystemSectionCard(
        key: const ValueKey('event-tasks'),
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, task) in data.tasks.indexed) ...[
              if (index > 0) const DesignSystemDivider(),
              LinkedTaskRow(
                key: ValueKey('event-task-${task.meta.id}'),
                data: LinkedTaskRowData(task: task),
                onOpen: onOpenTask == null
                    ? null
                    : () => onOpenTask!(task.meta.id),
              ),
            ],
          ],
        ),
      ),
    ];
  }
}
