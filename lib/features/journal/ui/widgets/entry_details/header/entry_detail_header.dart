import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/ai/state/skill_trigger_providers.dart';
import 'package:lotti/features/ai/ui/unified_ai_popup_menu.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/ui/widgets/category_selection_icon_button.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details/entry_datetime_widget.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details/header/extended_header_modal.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details/header/switch_icon_widget.dart';
import 'package:lotti/features/journal/ui/widgets/video_thumbnail.dart';
import 'package:lotti/features/ratings/ui/session_rating_modal.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/themes/colors.dart';
import 'package:lotti/themes/theme.dart';
import 'package:lotti/utils/entry_tools.dart';
import 'package:lotti/utils/image_utils.dart';
import 'package:material_ui/material_ui.dart';

/// The header row above an entry's body in the detail view: category icon,
/// date/time editor, AI menu, and the overflow action menu (flag, star,
/// private, delete, etc.).
///
/// Renders one of two layouts. When the entry is collapsible (an image/audio/
/// text entry shown inside a parent's linked-entries list, `isCollapsible`),
/// the header gains a tap-to-toggle affordance wired to `onToggleCollapse`.
/// Otherwise it renders the standard full header.
class EntryDetailHeader extends ConsumerStatefulWidget {
  const new({
    required this.entryId,
    this.inLinkedEntries = false,
    super.key,
    this.linkedFromId,
    this.link,
    this.isCollapsible = false,
    this.isCollapsed = false,
    this.onToggleCollapse,
  }) : assert(
         !isCollapsible || inLinkedEntries,
         'A collapsible header only exists inside a parent entry, so it is '
         'always in linked entries. _headerRow derives the timestamp type '
         'tier from inLinkedEntries, and would render a collapsible row at '
         'the prominent tier if the two ever disagreed.',
       );

  final bool inLinkedEntries;
  final String entryId;
  final String? linkedFromId;
  final EntryLink? link;
  final bool isCollapsible;
  final bool isCollapsed;
  final VoidCallback? onToggleCollapse;

  @override
  ConsumerState<EntryDetailHeader> createState() => _EntryDetailHeaderState();
}

class _EntryDetailHeaderState extends ConsumerState<EntryDetailHeader> {
  @override
  Widget build(BuildContext context) {
    final provider = entryControllerProvider(widget.entryId);
    final notifier = ref.read(provider.notifier);
    final entryState = ref.watch(provider).value;
    if (entryState == null) {
      return const SizedBox.shrink();
    }

    final entry = entryState.entry;
    final id = entryState.entryId;

    final header = widget.isCollapsible
        ? _buildCollapsibleHeader(context, entry, id, notifier)
        : _headerRow(
            context,
            _trailingActions(
              context,
              entry,
              id,
              notifier,
              context.designTokens,
            ),
          );

    // Slim the action-button tap targets to a shorter oval (48 wide × 40 tall,
    // down from the default 48 × 48 square). The square hit areas made the
    // header row taller than its content, so the small timestamp was centred in
    // a tall row with noticeable dead space above it — unbalancing the card
    // against its bottom gutter. Width stays 48 to preserve horizontal tap
    // separation for motor-impaired users; only the height is reduced.
    return IconButtonTheme(
      data: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(
            AppTheme.headerActionWidth,
            AppTheme.headerActionHeight,
          ),
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
      child: header,
    );
  }

  /// The header row shared by both layouts: the timestamp leads and absorbs
  /// all the slack, the control rail is pinned to the trailing edge.
  ///
  /// The timestamp is [Expanded] (not a fixed widget plus a `Spacer`) so it
  /// *yields* space to the rail on narrow phones — stacking the date over the
  /// time rather than letting the row overflow and the card's rounded clip cut
  /// off the overflow `…`. The [Align] keeps the datetime widget's tap target
  /// at its intrinsic text width; without it the Expanded would stretch the
  /// underlying GestureDetector across the empty gap and make that whitespace
  /// open the date/time picker.
  ///
  /// Every control — including the category — lives in [actions], so the slack
  /// can only ever land in one place: between the timestamp and the rail. When
  /// the category sat inside the leading cluster instead, the leftover width
  /// collected *after* it, opening a gap between the category and the first
  /// action that grew with the window and left the category orphaned between
  /// two clusters.
  Widget _headerRow(BuildContext context, List<Widget> actions) {
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            // Width is left to expand (that is the point — the timestamp holds
            // the slack), but the height must shrink-wrap. Without the factor
            // an Align given a bounded maxHeight stretches to fill it, and the
            // header row silently takes the height of whatever box encloses
            // the card.
            heightFactor: 1,
            child: EntryDatetimeWidget(
              entryId: widget.entryId,
              // A journal entry has no title; in the standalone detail header
              // the date is the page's identity, so it anchors the pane at
              // title tier. Inside a parent's linked-entries list the date
              // stays quiet caption metadata. An imported post or song is itself what
              // the page is about, so its date stays quiet too.
              prominent:
                  !widget.inLinkedEntries &&
                  switch (ref
                      .watch(entryControllerProvider(widget.entryId))
                      .value
                      ?.entry) {
                    SocialPostEntry() || ListenEntry() => false,
                    _ => true,
                  },
            ),
          ),
        ),
        ..._spacedTrailing(context, actions),
      ],
    );
  }

  /// Whether the AI slot will actually render a control for [entry].
  ///
  /// [UnifiedAiPopUpMenu] collapses to a zero-width placeholder while no AI
  /// skills are available for the entry, so the header only adds the slot once
  /// skills exist: counting the invisible slot as a full-width action would
  /// reserve a whole slot and leave a doubled inter-control gap around the
  /// empty widget.
  bool _hasAiSkills(JournalEntity entry) {
    final hasSkills = ref.watch(
      hasAvailableSkillsProvider(
        (entityId: entry.id, linkedFromId: widget.linkedFromId),
      ),
    );
    // hasValue (not isLoading) so the slot survives background refreshes.
    return hasSkills.hasValue && hasSkills.value!;
  }

  /// The trailing action controls shared by both header layouts.
  ///
  /// Ordered left to right as: status glyphs that are only shown when they
  /// carry information (flag, star), then the AI menu, then the overflow `…`,
  /// and finally the collapse chevron — which is rightmost because it acts on
  /// the row itself rather than on the entry, so it reads as the row's own
  /// disclosure rather than as one more entry action.
  ///
  /// The overflow menu is the last *action*, so it sits at an identical x on
  /// every card type that has no chevron and a user can build muscle memory
  /// for it; the type-specific affordances grow inward from there.
  ///
  /// Flag and star are conditional on the same principle: neither is used for
  /// filtering here, so an inactive one is a grey glyph that costs a slot and
  /// says nothing. Both toggles stay reachable in the overflow menu
  /// (`ModernToggleStarredItem`, `ModernToggleFlaggedItem`) at all times; the
  /// header renders them only while they are *on*, where the glyph is a state
  /// readout the user can also tap to clear.
  List<Widget> _trailingActions(
    BuildContext context,
    JournalEntity? entry,
    String id,
    EntryController notifier,
    DsTokens tokens, {
    Widget? collapseChevron,
  }) {
    return <Widget>[
      // The category picker is a control like any other, so it belongs in the
      // rail rather than trailing the timestamp: that keeps one uniform gap
      // between every adjacent control and stops the header's leftover width
      // from pooling between the category and the AI menu. Tasks and events
      // carry their category elsewhere, and inside a parent's linked-entries
      // list the parent already establishes it.
      if (entry != null &&
          entry is! Task &&
          entry is! JournalEvent &&
          !widget.inLinkedEntries)
        CategorySelectionIconButton(entry: entry),
      if (entry?.meta.isFlagged ?? false)
        SwitchIconWidget(
          tooltip: context.messages.journalToggleFlaggedTitle,
          onPressed: notifier.toggleFlagged,
          value: entry?.meta.isFlagged ?? false,
          icon: LottiIcons.flag,
          activeIcon: LottiIconsFilled.flag,
          activeColor: context.colorScheme.error,
          iconSize: AppTheme.headerActionIconSize,
        ),
      // Shown only while starred — see the conditional-glyph note above.
      if (entry != null &&
          entry is! JournalEvent &&
          (entry.meta.starred ?? false))
        SwitchIconWidget(
          tooltip: context.messages.journalToggleStarredTitle,
          onPressed: notifier.toggleStarred,
          value: true,
          icon: LottiIcons.star,
          activeIcon: LottiIconsFilled.star,
          activeColor: starredGold,
          iconSize: AppTheme.headerActionIconSize,
        ),
      if (entry != null &&
          (entry is Task ||
              entry is JournalImage ||
              entry is JournalAudio ||
              entry is JournalEntry) &&
          _hasAiSkills(entry))
        UnifiedAiPopUpMenu(
          journalEntity: entry,
          linkedFromId: widget.linkedFromId,
          // mediumEmphasis keeps the assistant glyph a quiet header control
          // that does not steal first fixation from the value; the larger
          // headerActionIconSize (not brightness) carries its legibility.
          iconColor: tokens.colors.text.mediumEmphasis,
          iconSize: AppTheme.headerActionIconSize,
        ),
      // The rating edit affordance lives in the header action cluster (a real,
      // aligned, comfortably-sized control) rather than as a small icon orphaned
      // beside the note at the bottom of the card.
      if (entry is RatingEntry)
        IconButton(
          tooltip: context.messages.sessionRatingEditButton,
          iconSize: AppTheme.headerActionIconSize,
          icon: Icon(
            LottiIcons.edit,
            color: tokens.colors.text.mediumEmphasis,
          ),
          onPressed: () => RatingModal.show(
            context,
            entry.data.targetId,
            catalogId: entry.data.catalogId,
          ),
        ),
      IconButton(
        tooltip: context.messages.taskActionBarMoreActions,
        iconSize: AppTheme.headerActionIconSize,
        icon: Icon(LottiIcons.more, color: tokens.colors.text.mediumEmphasis),
        onPressed: () => ExtendedHeaderModal.show(
          context: context,
          entryId: id,
          inLinkedEntries: widget.inLinkedEntries,
          linkedFromId: widget.linkedFromId,
          link: widget.link,
        ),
      ),
      // Rightmost: the row's own disclosure, after every entry action.
      ?collapseChevron,
    ];
  }

  /// Interleaves one uniform inter-control gap between every adjacent header
  /// control.
  ///
  /// The compact step2 gap sits on top of each control's 48px hit area, so the
  /// header uses the available width for the timestamp without shrinking any
  /// accessible tap targets.
  ///
  /// The controls remain separated enough to avoid a mis-tap hazard for
  /// motor-impaired users, keeping the favorite toggle clear of the
  /// (destructive-capable) overflow menu.
  List<Widget> _spacedTrailing(
    BuildContext context,
    List<Widget> actions,
  ) {
    final spacing = context.designTokens.spacing;
    final out = <Widget>[];
    for (var i = 0; i < actions.length; i++) {
      if (i > 0) {
        out.add(SizedBox(width: spacing.step2));
      }
      out.add(actions[i]);
    }
    return out;
  }

  Widget _buildCollapsibleHeader(
    BuildContext context,
    JournalEntity? entry,
    String id,
    EntryController notifier,
  ) {
    final tokens = context.designTokens;
    final collapseLabel = widget.isCollapsed
        ? context.messages.checklistExpandTooltip
        : context.messages.checklistCollapseTooltip;
    final chevron = Semantics(
      label: collapseLabel,
      button: true,
      toggled: !widget.isCollapsed,
      excludeSemantics: true,
      onTap: widget.onToggleCollapse,
      child: AnimatedRotation(
        turns: widget.isCollapsed ? -0.25 : 0.0,
        duration: AppTheme.chevronRotationDuration,
        child: IconButton(
          iconSize: AppTheme.headerActionIconSize,
          tooltip: collapseLabel,
          isSelected: !widget.isCollapsed,
          icon: Icon(
            LottiIcons.expand,
            color: tokens.colors.text.mediumEmphasis,
          ),
          onPressed: widget.onToggleCollapse,
        ),
      ),
    );

    if (widget.isCollapsed) {
      // Collapsed preview: thumbnail/icon + date + duration, chevron trailing.
      // The whole preview row is a tap target (not just the small caret) so a
      // collapsed entry reliably expands wherever it's tapped.
      final collapsedLabel = [
        context.messages.journalEntryExpandLabel,
        if (entry != null)
          MaterialLocalizations.of(context).formatFullDate(entry.meta.dateFrom),
      ].join(', ');
      return Semantics(
        button: true,
        toggled: false,
        label: collapsedLabel,
        onTap: widget.onToggleCollapse,
        child: ExcludeSemantics(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onToggleCollapse,
            child: Row(
              children: [
                if (entry is JournalImage) _buildImageThumbnail(entry),
                if (entry is JournalVideo)
                  VideoThumbnail(entry, size: AppTheme.thumbnailSize),
                if (entry is JournalAudio) _buildAudioIcon(context),
                if (entry is JournalEntry) _buildTextIcon(context),
                SizedBox(width: tokens.spacing.step3),
                EntryDatetimeWidget(entryId: widget.entryId),
                if (entry is JournalAudio) _buildDurationLabel(context, entry),
                const Spacer(),
                chevron,
              ],
            ),
          ),
        ),
      );
    }

    // Expanded: date on left, the same fixed trailing rail as the default
    // header — favorite + overflow pinned right, the collapse chevron folded
    // into the inward type-specific slot so the star/overflow anchor stays at
    // the same x as every other card type.
    return _headerRow(
      context,
      _trailingActions(
        context,
        entry,
        id,
        notifier,
        tokens,
        collapseChevron: chevron,
      ),
    );
  }

  Widget _buildImageThumbnail(JournalImage image) {
    final file = File(getFullImagePath(image));
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.thumbnailBorderRadius),
      child: SizedBox(
        width: AppTheme.thumbnailSize,
        height: AppTheme.thumbnailSize,
        child: Image.file(
          file,
          fit: BoxFit.cover,
          cacheWidth:
              (AppTheme.thumbnailSize * AppTheme.thumbnailCacheMultiplier)
                  .toInt(),
          errorBuilder: (_, _, _) => const Icon(
            LottiIcons.image,
            size: AppTheme.previewIconSize,
          ),
        ),
      ),
    );
  }

  Widget _buildAudioIcon(BuildContext context) {
    return Icon(
      LottiIcons.mic,
      size: AppTheme.previewIconSize,
      color: context.colorScheme.onSurfaceVariant,
    );
  }

  Widget _buildTextIcon(BuildContext context) {
    return Icon(
      LottiIcons.description,
      size: AppTheme.previewIconSize,
      color: context.colorScheme.onSurfaceVariant,
    );
  }

  Widget _buildDurationLabel(BuildContext context, JournalAudio audio) {
    final label = formatElapsed(audio.data.duration);

    final tokens = context.designTokens;
    return Padding(
      padding: EdgeInsets.only(left: tokens.spacing.step3),
      child: Text(
        label,
        style: tokens.typography.styles.body.bodySmall.copyWith(
          color: tokens.colors.text.mediumEmphasis,
          fontFeatures: numericBadgeFontFeatures,
        ),
      ),
    );
  }
}
