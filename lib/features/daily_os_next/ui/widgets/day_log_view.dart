import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/daily_os_next/logic/day_log.dart';
import 'package:lotti/features/daily_os_next/state/actual_time_blocks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_log_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_map_shown_provider.dart';
import 'package:lotti/features/daily_os_next/ui/category_color.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_activity_view.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_flight.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_log_labels.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_map.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_section_header.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/components/dividers/design_system_divider.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/ui/widgets/journal_image_resolver.dart';
import 'package:lotti/features/speech/ui/widgets/audio_player.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart' show beamToNamed;
import 'package:lotti/utils/platform.dart';
import 'package:lotti/widgets/media/thumb_hash_backed_image.dart';
import 'package:lotti/widgets/transcript/folded_words.dart';
import 'package:material_ui/material_ui.dart';

/// All that was recorded on a day, in the order it happened, under a map that goes
/// where the entries on the screen were made, and the hours of the day.
///
/// An entry can be picked on the map and on the hours, and stepped to from the one
/// before. The list goes there, and stays in charge: scrolling it by hand lets go of
/// the pick, and of a map that was moved.
class DayLogView extends ConsumerStatefulWidget {
  const new({required this.date, this.header, super.key});

  final DateTime date;

  /// Scrolls in above the entries — the page's briefing on a phone.
  final Widget? header;

  @override
  ConsumerState<DayLogView> createState() => _DayLogViewState();
}

class _DayLogViewState extends ConsumerState<DayLogView> {
  final ScrollController _scroll = ScrollController();
  final GlobalKey _pinned = GlobalKey();

  /// The rows that are built, by entry.
  final Map<String, BuildContext> _rows = {};
  final ValueNotifier<DayMapFocus> _focus = ValueNotifier(
    const DayMapFocus(isWhole: true),
  );

  /// None chosen shows all of them.
  final Set<DayLogKind> _kinds = {};

  @override
  void didUpdateWidget(DayLogView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Neither is about another day.
    if (oldWidget.date != widget.date) _focus.value = _focus.value.put();
  }

  @override
  void dispose() {
    _scroll.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Those that are not filtered out.
  List<DayLogEntry> _shownOf(List<DayLogEntry> all) {
    final chosen = _kinds.intersection({for (final entry in all) entry.kind});
    return [
      for (final entry in all)
        if (chosen.isEmpty || chosen.contains(entry.kind)) entry,
    ];
  }

  void _pick(DayLogEntry entry) {
    final all = ref.read(dayLogProvider(widget.date)).value ?? const [];
    int placeOf(String? id) => all.indexWhere((it) => it.id == id);
    final isDown = placeOf(entry.id) > placeOf(_focus.value.current);
    setState(() => _focus.value = _focus.value.put(selected: entry.id));
    _scrollTo(entry.id, isDown: isDown);
  }

  void _letGo() {
    if (!_focus.value.isHeld && _focus.value.selected == null) return;
    setState(() => _focus.value = _focus.value.put());
  }

  /// The map was moved by hand.
  void _hold() {
    if (_focus.value.isHeld) return;
    _focus.value = _focus.value.put(
      selected: _focus.value.selected,
      isHeld: true,
    );
  }

  /// Brings the row of an entry to the top. Rows are only built as they scroll in, so
  /// one that is far away has to be gone to by screens first: [isDown], or back where
  /// the list ends without it.
  Future<void> _scrollTo(String id, {required bool isDown}) async {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : MotionDurations.medium2;
    var step = _scroll.position.viewportDimension * (isDown ? 1 : -1);
    var hasTurned = false;
    while (_rows[id] == null) {
      final position = _scroll.position;
      final next = (position.pixels + step).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      );
      if (next == position.pixels) {
        if (hasTurned) return;
        hasTurned = true;
        step = -step;
        continue;
      }
      position.jumpTo(next);
      await SchedulerBinding.instance.endOfFrame;
      if (!mounted || !_scroll.hasClients || _focus.value.selected != id) {
        return;
      }
    }
    // The first row of a part is built from afar, where the height of those before it
    // is a guess: once there it may have to go on.
    double before;
    do {
      final row = _rows[id];
      if (row == null || !row.mounted) return;
      before = _scroll.offset;
      await Scrollable.ensureVisible(
        row,
        duration: duration,
        curve: MotionCurves.standard,
      );
    } while (mounted &&
        _scroll.hasClients &&
        _focus.value.selected == id &&
        _scroll.offset != before);
  }

  void _lookSoon() => SchedulerBinding.instance.addPostFrameCallback((_) {
    if (mounted) _look();
  });

  /// Finds out which entries are in view. The map shows the whole day until the
  /// list is on its way.
  void _look() {
    if (!_scroll.hasClients) return;
    // Not of the widget above it, which stretches the rows at the end of the list.
    final list =
        _scroll.position.context.notificationContext?.findRenderObject()
            as RenderBox?;
    if (list == null) return;
    Rect placeOf(RenderBox box) =>
        box.localToGlobal(Offset.zero, ancestor: list) & box.size;
    var top = 0.0;
    var isWhole = _scroll.offset <= context.designTokens.spacing.step5;
    // Only on a phone: over the list, once the briefing has gone up.
    if (_pinned.currentContext?.findRenderObject() case final RenderBox map) {
      final place = placeOf(map);
      top = place.bottom;
      isWhole = place.top > 0;
    }
    final inView = {
      for (final MapEntry(key: id, value: row) in _rows.entries)
        if (row.findRenderObject() case final RenderBox box when box.hasSize)
          if (placeOf(box) case final Rect place
              // Half of it, or half of the screen for one that is taller.
              when place.bottom.clamp(top, list.size.height) -
                      place.top.clamp(top, list.size.height) >=
                  0.5 *
                      (place.height < list.size.height - top
                          ? place.height
                          : list.size.height - top))
            id,
    };
    final entries = _shownOf(
      ref.read(dayLogProvider(widget.date)).value ?? const [],
    );
    bool isHere(String? id) => entries.any((it) => it.id == id);
    final before = _focus.value;
    final selected = isHere(before.selected) ? before.selected : null;
    final seen = [
      for (final entry in entries)
        if (inView.contains(entry.id)) entry.id,
    ];
    // The last ones never get to the top of the list.
    final isAtEnd =
        _scroll.position.extentAfter == 0 && _scroll.position.extentBefore > 0;
    final current =
        selected ??
        (isAtEnd ? seen.lastOrNull : seen.firstOrNull) ??
        (isHere(before.current) ? before.current : entries.firstOrNull?.id);
    if (isWhole != before.isWhole ||
        selected != before.selected ||
        current != before.current ||
        !setEquals(inView, before.inView)) {
      _focus.value = DayMapFocus(
        inView: inView,
        isWhole: isWhole,
        isHeld: before.isHeld,
        selected: selected,
        current: current,
      );
    }
  }

  void _showWholeDay() {
    _letGo();
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(0);
    } else {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final log = ref.watch(dayLogProvider(widget.date));
    final all = log.value;
    if (all == null || all.isEmpty) {
      return Column(
        children: [
          ?widget.header,
          Expanded(
            child: all != null
                ? DayEmptyState(
                    icon: LottiIcons.map,
                    label: context.messages.dailyOsNextMapEmpty,
                  )
                : log.hasError
                ? DayLoadFailedState(
                    onRetry: () => ref.invalidate(dayLogProvider(widget.date)),
                  )
                : const Center(child: CircularProgressIndicator()),
          ),
        ],
      );
    }
    final tokens = context.designTokens;
    final kinds = {for (final entry in all) entry.kind};
    final chosen = _kinds.intersection(kinds);
    final entries = _shownOf(all);
    final isShown = ref.watch(dayMapShownProvider).value;
    final hasPlaces = entries.any((it) => it.place != null);
    final hasMap = hasPlaces && (isShown ?? false);
    final isHidden = hasPlaces && !(isShown ?? true);
    _lookSoon();
    return LayoutBuilder(
      builder: (context, constraints) {
        final isBeside = constraints.maxWidth >= kDayMapBesideMinWidth;
        // The map in the corner needs the height of a window, not of a phone on its
        // side.
        final hasCorner =
            isBeside && constraints.maxHeight >= 3 * tokens.spacing.step13;
        final map = !hasMap
            ? null
            : Stack(
                fit: StackFit.expand,
                children: [
                  DayMap(
                    entries: entries,
                    focus: _focus,
                    onPick: _pick,
                    onMove: _hold,
                    isInPage: !isBeside,
                    staysWide: hasCorner,
                  ),
                  PositionedDirectional(
                    top: 0,
                    end: tokens.spacing.step3,
                    child: ValueListenableBuilder(
                      valueListenable: _focus,
                      builder: (context, focus, _) =>
                          focus.isWhole &&
                              !focus.isHeld &&
                              focus.selected == null
                          ? const SizedBox.shrink()
                          : DesignSystemButton(
                              label: context.messages.dailyOsNextMapWholeDay,
                              onPressed: _showWholeDay,
                              variant: DesignSystemButtonVariant.secondary,
                              size: DesignSystemButtonSize.dense,
                              tapTargetSize: MaterialTapTargetSize.padded,
                            ),
                    ),
                  ),
                  if (!hasCorner) _picked(entries),
                ],
              );
        final controls = ValueListenableBuilder(
          valueListenable: _focus,
          builder: (context, focus, _) => DayFlightControls(
            entries: entries,
            current: focus.current,
            onPick: _pick,
          ),
        );
        final list = NotificationListener<Notification>(
          onNotification: (it) {
            // The rows are yet to move. Of a change of their heights, as when words
            // are unfolded, it is told once they have.
            if (it is ScrollUpdateNotification) _lookSoon();
            // Not by a pick, which scrolls it too.
            if (it is UserScrollNotification &&
                it.depth == 0 &&
                it.direction != ScrollDirection.idle) {
              _letGo();
            }
            if (it is ScrollMetricsNotification) _look();
            return false;
          },
          child: CustomScrollView(
            controller: _scroll,
            slivers: [
              if (widget.header case final header?)
                SliverToBoxAdapter(child: header),
              if (kinds.length > 1 || isHidden)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: tokens.spacing.step5,
                      top: tokens.spacing.sectionGap,
                      right: tokens.spacing.step5,
                    ),
                    child: _filters(all, chosen, isMapHidden: isHidden),
                  ),
                ),
              if (map == null || !isBeside)
                PinnedHeaderSliver(
                  child: ColoredBox(
                    key: _pinned,
                    color: tokens.colors.background.level01,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        tokens.spacing.step5,
                        tokens.spacing.step4,
                        tokens.spacing.step5,
                        tokens.spacing.step3,
                      ),
                      child: Column(
                        children: [
                          if (map != null)
                            SizedBox(
                              height: constraints.maxHeight / 3,
                              child: map,
                            ),
                          controls,
                        ],
                      ),
                    ),
                  ),
                ),
              ..._parts(entries, hasMap: hasMap),
              SliverPadding(
                padding: EdgeInsets.only(bottom: tokens.spacing.step10),
              ),
            ],
          ),
        );
        if (!isBeside) return list;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 3, child: list),
            if (map != null)
              Expanded(
                flex: 2,
                child: Padding(
                  padding: EdgeInsets.only(
                    top: tokens.spacing.sectionGap,
                    right: tokens.spacing.step5,
                    bottom: tokens.spacing.step5,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: map),
                      if (hasCorner) _corner(entries),
                      controls,
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  /// The day flight in the corner of the map: a small map that flies from entry to
  /// entry while the large one keeps the overview, and the entry it is at.
  Widget _corner(List<DayLogEntry> entries) {
    final tokens = context.designTokens;
    return Padding(
      padding: EdgeInsets.only(top: tokens.spacing.step3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: tokens.spacing.step4,
        children: [
          SizedBox.square(
            dimension: tokens.spacing.step12 + tokens.spacing.step5,
            child: DayMap.mini(entries: entries, focus: _focus),
          ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: _focus,
              builder: (context, focus, _) => switch (entries.firstWhereOrNull(
                (it) => it.id == focus.current,
              )) {
                final entry? => DayFlightEntry(entry: entry),
                null => const SizedBox.shrink(),
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Where there is no corner, the entry that was picked, over the foot of the map.
  Widget _picked(List<DayLogEntry> entries) {
    final tokens = context.designTokens;
    return ValueListenableBuilder(
      valueListenable: _focus,
      builder: (context, focus, _) => switch (entries.firstWhereOrNull(
        (it) => it.id == focus.selected,
      )) {
        final entry? => Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            // Clear of whom the map is from, and of the buttons that zoom it.
            padding: EdgeInsets.only(
              left: tokens.spacing.step3,
              right: isDesktop
                  ? TapTargets.minimum + 2 * tokens.spacing.step3
                  : tokens.spacing.step3,
              bottom: tokens.spacing.step6,
            ),
            child: Material(
              color: tokens.colors.background.level02,
              borderRadius: BorderRadius.circular(tokens.radii.s),
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: tokens.spacing.step4,
                ),
                child: DayFlightEntry(entry: entry, isInRow: true),
              ),
            ),
          ),
        ),
        null => const SizedBox.shrink(),
      },
    );
  }

  Widget _filters(
    List<DayLogEntry> all,
    Set<DayLogKind> chosen, {
    required bool isMapHidden,
  }) {
    final tokens = context.designTokens;
    final messages = context.messages;
    return Wrap(
      spacing: tokens.spacing.step3,
      runSpacing: tokens.spacing.step3,
      children: [
        for (final kind in DayLogKind.values)
          if (all.where((it) => it.kind == kind) case final ofKind
              when ofKind.isNotEmpty)
            DesignSystemChip(
              label: switch (kind) {
                .recording => '${messages.queryRecordings} ${ofKind.length}',
                .time =>
                  '${messages.dailyOsBriefingTimeLabel} '
                      '${formatMinutesCompact(ofKind.fold(Duration.zero, (sum, it) => sum + it.tracked).inMinutes)}',
                .photo => '${messages.eventsPhotosSection} ${ofKind.length}',
                .note => '${messages.queryNotes} ${ofKind.length}',
              },
              leadingIcon: dayLogIcon(kind),
              selected: chosen.contains(kind),
              onPressed: () => setState(
                () => _kinds.remove(kind) || _kinds.add(kind),
              ),
            ),
        if (isMapHidden) const ShowDayMapButton(),
      ],
    );
  }

  List<Widget> _parts(List<DayLogEntry> entries, {required bool hasMap}) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final during = trackedDuring(entries);
    return [
      for (final part in DayPart.values)
        if (entries.where((it) => it.part == part).toList() case final ofPart
            when ofPart.isNotEmpty) ...[
          SliverPadding(
            key: ValueKey('$part'),
            padding: EdgeInsets.only(
              left: tokens.spacing.step5,
              top: tokens.spacing.sectionGap,
              right: tokens.spacing.step5,
            ),
            sliver: SliverToBoxAdapter(
              child: DaySectionHeader(
                label: switch (part) {
                  .morning => messages.dailyOsNextMapMorning,
                  .afternoon => messages.dailyOsNextMapAfternoon,
                  .evening => messages.dailyOsNextMapEvening,
                },
              ),
            ),
          ),
          SliverPadding(
            // Or a part that appears before it would take over its rows.
            key: ValueKey(part),
            padding: EdgeInsets.symmetric(horizontal: tokens.spacing.step5),
            // The card of the other tabs, but built as it scrolls in: a day can
            // hold dozens of recordings, each with a player.
            sliver: DecoratedSliver(
              decoration: BoxDecoration(
                color: tokens.colors.background.level02,
                borderRadius: BorderRadius.circular(tokens.radii.l),
              ),
              sliver: SliverList.builder(
                itemCount: ofPart.length,
                findChildIndexCallback: (key) {
                  final index = ofPart.indexWhere(
                    (it) => ValueKey(it.id) == key,
                  );
                  return index < 0 ? null : index;
                },
                itemBuilder: (context, index) {
                  final entry = ofPart[index];
                  return _DayLogRow(
                    key: ValueKey(entry.id),
                    entry: entry,
                    during: during[entry.id],
                    isFirst: index == 0,
                    isLast: index == ofPart.length - 1,
                    saysNoPlace: hasMap && entry.place == null,
                    isPicked: _focus.value.selected == entry.id,
                    rows: _rows,
                  );
                },
              ),
            ),
          ),
        ],
    ];
  }
}

class _DayLogRow extends StatefulWidget {
  const new({
    required this.entry,
    required this.during,
    required this.isFirst,
    required this.isLast,
    required this.saysNoPlace,
    required this.isPicked,
    required this.rows,
    super.key,
  });

  final DayLogEntry entry;

  /// The tracked time that ran then.
  final DayLogEntry? during;
  final bool isFirst;
  final bool isLast;
  final bool saysNoPlace;

  /// On the map, on the hours or by a step.
  final bool isPicked;

  /// Where it is entered for as long as it is built.
  final Map<String, BuildContext> rows;

  @override
  State<_DayLogRow> createState() => _DayLogRowState();
}

class _DayLogRowState extends State<_DayLogRow> {
  @override
  void initState() {
    super.initState();
    widget.rows[widget.entry.id] = context;
  }

  @override
  void dispose() {
    if (widget.rows[widget.entry.id] == context) {
      widget.rows.remove(widget.entry.id);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final entry = widget.entry;
    final task = entry.task;
    final kind = dayLogKind(context, entry.kind);
    final body = [
      if (entry.entity case final JournalImage image) _Photo(image),
      if (entry.entity case final JournalAudio audio) AudioPlayerWidget(audio),
      if (entry.words.isNotEmpty) FoldedWords(id: entry.id, words: entry.words),
      if (widget.saysNoPlace)
        Text(
          messages.dailyOsNextMapNoPosition,
          style: tokens.typography.styles.others.caption.copyWith(
            color: tokens.colors.text.lowEmphasis,
          ),
        ),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.isFirst) const DesignSystemDivider(),
        Material(
          type: widget.isPicked
              ? MaterialType.canvas
              : MaterialType.transparency,
          color: tokens.colors.surface.selected,
          clipBehavior: Clip.antiAlias,
          // The corners of the card.
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(widget.isFirst ? tokens.radii.l : 0),
            bottom: Radius.circular(widget.isLast ? tokens.radii.l : 0),
          ),
          child: Stack(
            children: [
              InkWell(
                onTap: () => beamToNamed(
                  entry.kind == .time && task != null
                      ? '/tasks/${task.meta.id}'
                      : '/journal/${entry.id}',
                ),
                child: DayRowScaffold(
                  time: formatClock(context, entry.at),
                  leading: Icon(
                    dayLogIcon(entry.kind),
                    semanticLabel: task == null ? null : kind,
                    size: tokens.typography.size.caption,
                    color: tokens.colors.text.lowEmphasis,
                  ),
                  trailing: DayRowTrailing(
                    figure: entry.kind == .time
                        ? formatMinutesCompact(entry.tracked.inMinutes)
                        : null,
                    icon: LottiIcons.chevronRight,
                  ),
                  below: body.isEmpty
                      ? null
                      : Padding(
                          padding: EdgeInsets.only(top: tokens.spacing.step2),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: tokens.spacing.step3,
                            children: body,
                          ),
                        ),
                  child: Text(
                    dayLogTitle(context, entry),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.typography.styles.subtitle.subtitle2.copyWith(
                      color: tokens.colors.text.highEmphasis,
                    ),
                  ),
                ),
              ),
              // The tracked time runs along all that was recorded during it.
              if (widget.during case final during?)
                PositionedDirectional(
                  start: 0,
                  top: 0,
                  bottom: 0,
                  width: tokens.spacing.step1,
                  child: ColoredBox(
                    color: switch (during.categoryId) {
                      final id? => categoryColorFromHex(
                        cachedCategoryById(id)?.color ?? '',
                      ),
                      null => tokens.colors.text.lowEmphasis,
                    },
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The photo as wide as the row's words, no taller than a phone shows at once.
class _Photo extends StatelessWidget {
  const new(this.image);

  final JournalImage image;

  @override
  Widget build(BuildContext context) => JournalImageFileResolver(
    image: image,
    builder: (context, resolved) {
      if (resolved.hasNothingToShow) return const SizedBox.shrink();
      return ClipRRect(
        borderRadius: BorderRadius.circular(context.designTokens.radii.m),
        child: AspectRatio(
          aspectRatio: 4 / 3,
          child: LayoutBuilder(
            builder: (context, constraints) => ThumbHashBackedImage(
              key: ValueKey(resolved.path),
              thumbHash: resolved.thumbHash,
              image: resolved.fileExists
                  ? cappedFileImage(
                      resolved.path,
                      size: constraints.maxWidth,
                      devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
                    )
                  : null,
            ),
          ),
        ),
      );
    },
  );
}
