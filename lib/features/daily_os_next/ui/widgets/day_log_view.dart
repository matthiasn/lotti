import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart'
    show RenderAbstractViewport, ScrollDirection;
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/daily_os_next/logic/day_log.dart';
import 'package:lotti/features/daily_os_next/state/actual_time_blocks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_log_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_map_precise_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_map_shown_provider.dart';
import 'package:lotti/features/daily_os_next/ui/category_color.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_activity_view.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_flight.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_log_labels.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_map.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_map_camera.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_section_header.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/edge_fade.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/components/dividers/design_system_divider.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/ui/widgets/video_thumbnail.dart';
import 'package:lotti/features/speech/ui/widgets/audio_player.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart' show beamToNamed;
import 'package:lotti/widgets/misc/map_gestures.dart';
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

  /// Has the keys once something was picked: earlier, later and back to the whole day.
  final FocusNode _keys = FocusNode();

  /// The rows that are built, by entry.
  final Map<String, BuildContext> _rows = {};
  final ValueNotifier<DayMapFocus> _focus = ValueNotifier(
    const DayMapFocus(isWhole: true),
  );

  /// Under the pointer on the map.
  final ValueNotifier<DayLogEntry?> _pointed = ValueNotifier(null);

  /// The whole day was asked for, wherever the list is.
  bool _isOverview = false;

  /// None chosen shows all of them.
  final Set<DayLogKind> _kinds = {};

  @override
  void didUpdateWidget(DayLogView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Neither is about another day.
    if (oldWidget.date != widget.date) {
      _isOverview = false;
      _focus.value = _focus.value.put();
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    _keys.dispose();
    _focus.dispose();
    _pointed.dispose();
    super.dispose();
  }

  /// Those not filtered out. All of the day decides which places are too rough.
  List<DayLogEntry> _shownOf(List<DayLogEntry> all) {
    final chosen = _kinds.intersection({for (final entry in all) entry.kind});
    return [
      for (final entry
          in ref.read(dayMapPreciseProvider) ? withoutRoughPlaces(all) : all)
        if (chosen.isEmpty || chosen.contains(entry.kind)) entry,
    ];
  }

  /// Of one that [isInList] where it can be seen, only the map goes to it.
  void _pick(DayLogEntry entry, {bool isInList = false}) {
    if (!_keys.hasFocus) _keys.requestFocus();
    final all = ref.read(dayLogProvider(widget.date)).value ?? const [];
    int placeOf(String? id) => all.indexWhere((it) => it.id == id);
    final isDown = placeOf(entry.id) > placeOf(_focus.value.current);
    _isOverview = false;
    setState(() => _focus.value = _focus.value.put(selected: entry.id));
    if (!isInList) _scrollTo(entry.id, isDown: isDown);
  }

  void _step(int by) {
    final entries = _shownOf(
      ref.read(dayLogProvider(widget.date)).value ?? const [],
    );
    final DayMapFocus(:here, :current) = _focus.value;
    final from = here ?? (_isOverview ? current : null);
    final at = entries.indexWhere((it) => it.id == from) + by;
    if (at >= 0 && at < entries.length) _pick(entries[at]);
  }

  void _letGo() {
    _isOverview = false;
    if (!_focus.value.isHeld && _focus.value.selected == null) return;
    setState(() => _focus.value = _focus.value.put());
  }

  /// The map was moved by hand.
  void _hold() {
    if (!_keys.hasFocus) _keys.requestFocus();
    if (_focus.value.isHeld) return;
    _focus.value = _focus.value.put(
      selected: _focus.value.selected,
      isHeld: true,
    );
  }

  /// Brings the row of an entry to the top, below where the list fades beside the map;
  /// one that can be seen there stays where it is. Rows are only built as they scroll in, so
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
    final isBeside = _pinned.currentContext == null;
    final above = isBeside ? context.designTokens.spacing.step6 : 0;
    double before;
    do {
      final row = _rows[id]?.findRenderObject();
      if (row == null || !row.attached) return;
      before = _scroll.offset;
      final viewport = RenderAbstractViewport.of(row);
      final atTop = viewport.getOffsetToReveal(row, 0).offset - above;
      final atBottom = viewport.getOffsetToReveal(row, 1).offset;
      if (isBeside && before >= atBottom && before <= atTop) return;
      final goal = atTop.clamp(
        _scroll.position.minScrollExtent,
        _scroll.position.maxScrollExtent,
      );
      if (duration == Duration.zero) {
        _scroll.jumpTo(goal);
      } else {
        await _scroll.animateTo(
          goal,
          duration: duration,
          curve: MotionCurves.standard,
        );
      }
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
    final spacing = context.designTokens.spacing;
    // Not where it fades.
    var top = _scroll.offset.clamp(0.0, spacing.step6);
    var slack = spacing.step3;
    var isWhole = _scroll.offset <= spacing.step5;
    // Only on a phone: over the list, once the briefing has gone up.
    if (_pinned.currentContext?.findRenderObject() case final RenderBox map) {
      final place = placeOf(map);
      top = place.bottom;
      isWhole = place.top > 0;
      slack = spacing.step5;
    }
    isWhole = isWhole || _isOverview;
    // An entry is current from where it is at this line on. That goes down with the
    // last of the list, which never gets to the top.
    final bottom = list.size.height;
    final ScrollPosition(:extentAfter, :maxScrollExtent) = _scroll.position;
    final last = math.min(bottom - top, maxScrollExtent);
    final line = extentAfter < last
        ? bottom - (bottom - top) * extentAfter / last
        : top;
    final inView = <String>{};
    final begun = <String>{};
    for (final MapEntry(key: id, value: row) in _rows.entries) {
      if (row.findRenderObject() case final RenderBox box when box.hasSize) {
        final place = placeOf(box);
        final shown =
            place.bottom.clamp(top, bottom) - place.top.clamp(top, bottom);
        // Half of it, or half of the screen for one that is taller.
        if (shown < 0.5 * math.min(place.height, bottom - top)) continue;
        inView.add(id);
        if (place.top > line - slack) {
          begun.add(id);
        }
      }
    }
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
    final current =
        selected ??
        seen.firstWhereOrNull(begun.contains) ??
        seen.lastOrNull ??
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

  /// On the map. The list stays where it is.
  void _showWholeDay() => setState(() {
    _isOverview = true;
    final DayMapFocus(:inView, :current) = _focus.value;
    _focus.value = DayMapFocus(
      inView: inView,
      isWhole: true,
      current: current,
    );
  });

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
    ref.watch(dayMapPreciseProvider); // Read in [_shownOf].
    final entries = _shownOf(all);
    final isShown = ref.watch(dayMapShownProvider).value;
    final hasPlaces = entries.any((it) => it.place != null);
    final hasMap = hasPlaces && (isShown ?? false);
    final hasSaved = entries.any((it) => it.savedPlace != null);
    final isHidden = hasPlaces && !(isShown ?? true);
    _lookSoon();
    return LayoutBuilder(
      builder: (context, constraints) {
        final isBeside = constraints.maxWidth >= kDayMapBesideMinWidth;
        // Where it is high enough the map has all there is to an entry on it, and the
        // list is an index of it.
        final hasCard =
            isBeside &&
            hasMap &&
            constraints.maxHeight >= 3 * tokens.spacing.step13;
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
                    pointed: _pointed,
                    isInPage: !isBeside,
                    hasCard: hasCard,
                  ),
                  Align(
                    alignment: AlignmentDirectional.topEnd,
                    child: ValueListenableBuilder(
                      valueListenable: _focus,
                      builder: (context, focus, _) =>
                          focus.here == null && !focus.isHeld
                          ? const SizedBox.shrink()
                          : MapPlateButton(
                              icon: LottiIcons.map,
                              label: context.messages.dailyOsNextMapWholeDay,
                              onPressed: _showWholeDay,
                            ),
                    ),
                  ),
                ],
              );
        final controls = ListenableBuilder(
          listenable: Listenable.merge([_focus, _pointed]),
          builder: (context, _) => DayFlightControls(
            entries: entries,
            current: _focus.value.here,
            // Where the whole day was asked for.
            last: _isOverview ? _focus.value.current : null,
            pointed: _pointed.value,
            onPick: _pick,
          ),
        );
        final filters = kinds.length > 1
            ? _filters(all, chosen, isBeside: isBeside)
            : null;
        // Beside the map they stay over the list.
        final isOver = isBeside && map != null;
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
              // What is left out is told for as long as it is.
              if (filters != null && !isOver && chosen.isEmpty)
                SliverToBoxAdapter(child: filters),
              if (map == null || !isBeside)
                PinnedHeaderSliver(
                  child: ColoredBox(
                    key: _pinned,
                    color: tokens.colors.background.level01,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (filters != null && chosen.isNotEmpty) filters,
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            tokens.spacing.step5,
                            tokens.spacing.step4,
                            tokens.spacing.step5,
                            tokens.spacing.step4,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Where the map was, wherever the list is.
                              if (isHidden)
                                const Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: ShowDayMapButton(),
                                ),
                              if (map != null)
                                SizedBox(
                                  height: constraints.maxHeight / 3,
                                  child: map,
                                ),
                              SizedBox(height: tokens.spacing.step2),
                              controls,
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ..._parts(
                entries,
                // Also where all that is shown is too rough for a map.
                tellsPlaces: hasSaved && (isShown ?? false) && !hasCard,
                hasCard: hasCard,
              ),
              SliverPadding(
                padding: EdgeInsets.only(bottom: tokens.spacing.step10),
              ),
            ],
          ),
        );
        return CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
                _step(-1),
            const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
                _step(1),
            const SingleActivator(LogicalKeyboardKey.escape): _showWholeDay,
          },
          child: Focus(
            focusNode: _keys,
            // It is all about this day. A field that is typed in keeps them.
            autofocus: true,
            child: !isBeside
                ? list
                : Padding(
                    padding: EdgeInsets.only(top: tokens.spacing.sectionGap),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (map == null)
                          Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.topStart,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: kDetailContentMaxWidth,
                                ),
                                child: list,
                              ),
                            ),
                          )
                        else ...[
                          SizedBox(
                            // It only leads to what is on the map.
                            width: (constraints.maxWidth / 3).clamp(
                              tokens.spacing.step13 +
                                  tokens.spacing.step12 +
                                  tokens.spacing.step7,
                              2 * tokens.spacing.step13 + tokens.spacing.step12,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (filters != null) ...[
                                  filters,
                                  SizedBox(height: tokens.spacing.step3),
                                ],
                                Expanded(
                                  child: ListenableBuilder(
                                    listenable: _scroll,
                                    builder: (context, child) => EdgeFade(
                                      // As far as it is scrolled.
                                      rampExtent: _scroll.hasClients
                                          ? _scroll.offset.clamp(
                                              0,
                                              tokens.spacing.step6,
                                            )
                                          : 0,
                                      minFraction: 0,
                                      child: child!,
                                    ),
                                    child: list,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: tokens.spacing.step5,
                                // Clear of where the page fades.
                                bottom: tokens.spacing.step7,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(child: map),
                                  SizedBox(height: tokens.spacing.step2),
                                  controls,
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
          ),
        );
      },
    );
  }

  Widget _filters(
    List<DayLogEntry> all,
    Set<DayLogKind> chosen, {
    required bool isBeside,
  }) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final chips = [
      for (final kind in DayLogKind.values)
        if (all.where((it) => it.kind == kind) case final ofKind
            when ofKind.isNotEmpty)
          if (switch (kind) {
                .recording => (messages.queryRecordings, null),
                .time => (
                  messages.dailyOsBriefingTimeLabel,
                  formatMinutesCompact(
                    ofKind
                        .fold(Duration.zero, (sum, it) => sum + it.tracked)
                        .inMinutes,
                  ),
                ),
                .photo => (messages.eventsPhotosSection, null),
                .video => (
                  messages.journalLinkedEntriesActivityFilterVideos,
                  null,
                ),
                .note => (messages.queryNotes, null),
              }
              case (final name, final length))
            Tooltip(
              message: isBeside ? name : '',
              child: DesignSystemChip(
                label: [
                  // Its icon says so where there is less room.
                  if (!isBeside) name,
                  length ?? '${ofKind.length}',
                ].join(' '),
                leadingIcon: dayLogIcon(kind),
                selected: chosen.contains(kind),
                onPressed: () => setState(
                  () => _kinds.remove(kind) || _kinds.add(kind),
                ),
              ),
            ),
    ];
    return Padding(
      // Beside the map level with it.
      padding: EdgeInsets.only(top: isBeside ? 0 : tokens.spacing.sectionGap),
      // In one line, for what is below it to begin on the first screen.
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: tokens.spacing.step5),
        child: Row(spacing: tokens.spacing.step3, children: chips),
      ),
    );
  }

  List<Widget> _parts(
    List<DayLogEntry> entries, {
    required bool tellsPlaces,
    required bool hasCard,
  }) {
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
                    canRemovePlace: tellsPlaces && entry.savedPlace != null,
                    during: during[entry.id],
                    isFirst: index == 0,
                    isLast: index == ofPart.length - 1,
                    saysNoPlace: tellsPlaces && entry.place == null,
                    focus: _focus,
                    onShow: hasCard ? () => _pick(entry, isInList: true) : null,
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
    required this.canRemovePlace,
    required this.focus,
    required this.onShow,
    required this.rows,
    super.key,
  });

  final DayLogEntry entry;

  /// The tracked time that ran then.
  final DayLogEntry? during;
  final bool isFirst;
  final bool isLast;
  final bool saysNoPlace;

  /// Here and not on the map, once it was picked there.
  final bool canRemovePlace;

  /// Of the entry that the map, the hours and the list are at.
  final ValueListenable<DayMapFocus> focus;

  /// Puts it on the map beside the list, which has the photo and the player then. The
  /// row only leads there.
  final VoidCallback? onShow;

  /// Where it is entered for as long as it is built.
  final Map<String, BuildContext> rows;

  @override
  State<_DayLogRow> createState() => _DayLogRowState();
}

class _DayLogRowState extends State<_DayLogRow> {
  /// Whether the map and the hours are at it.
  late bool _isHere = widget.focus.value.here == widget.entry.id;

  /// Whether the pointer or the keyboard is on it.
  bool _isTouched = false;

  @override
  void initState() {
    super.initState();
    widget.rows[widget.entry.id] = context;
    widget.focus.addListener(_look);
  }

  void _look() {
    if (_isHere != (widget.focus.value.here == widget.entry.id)) {
      setState(() => _isHere = !_isHere);
    }
  }

  @override
  void dispose() {
    widget.focus.removeListener(_look);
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
    final onShow = widget.onShow;
    final task = entry.task;
    final kind = dayLogKind(context, entry.kind);
    void open() => beamToNamed('/journal/${entry.id}');
    final isIndex = onShow != null;
    final words = FoldedWords.wordsStyle(context);
    // In an index the words say more than what kind of entry it is, as its icon does.
    // Nor does it say again what task it was during.
    final isSameTask =
        entry.kind != .time &&
        task != null &&
        widget.during?.task?.meta.id == task.meta.id;
    final isNamedByWords =
        isIndex && (task == null || isSameTask) && entry.words.isNotEmpty;
    final small = tokens.typography.styles.others.caption.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    final title = Text(
      isNamedByWords ? entry.words : dayLogTitle(context, entry),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      // In an index only a task stands out, or what says least would.
      style: isNamedByWords
          ? words
          // Nor is what kind it is louder than what was said.
          : task == null
          ? words.copyWith(color: tokens.colors.text.mediumEmphasis)
          : tokens.typography.styles.subtitle.subtitle2.copyWith(
              color: tokens.colors.text.highEmphasis,
            ),
    );
    final time = _isHere
        ? tokens.colors.text.highEmphasis
        : tokens.colors.text.mediumEmphasis;
    final photo = switch (entry.entity) {
      final JournalImage image => image,
      _ => null,
    };
    final length = entry.kind == .time
        ? formatMinutesCompact(entry.tracked.inMinutes)
        : null;
    final body = isIndex
        ? [
            if (length != null) Text(length, style: small),
          ]
        : [
            if (length != null) Text(length, style: small),
            if (entry.entity case final JournalAudio audio)
              AudioPlayerWidget(audio),
            if (entry.words.isNotEmpty)
              FoldedWords(id: entry.id, words: entry.words),
            if (widget.saysNoPlace)
              Text(
                entry.isTooRough
                    ? messages.dailyOsNextMapRoughPosition
                    : messages.dailyOsNextMapNoPosition,
                style: small,
              ),
          ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.isFirst) const DesignSystemDivider(),
        Semantics(
          selected: _isHere,
          child: Material(
            type: _isHere ? MaterialType.canvas : MaterialType.transparency,
            color: tokens.colors.surface.selected,
            clipBehavior: Clip.antiAlias,
            // The corners of the card.
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(widget.isFirst ? tokens.radii.l : 0),
              bottom: Radius.circular(widget.isLast ? tokens.radii.l : 0),
            ),
            child: MouseRegion(
              onEnter: (_) => setState(() => _isTouched = true),
              onExit: (_) => setState(() => _isTouched = false),
              child: Stack(
                children: [
                  InkWell(
                    onTap: onShow ?? open,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DayRowScaffold(
                          isNarrow: isIndex,
                          time: formatClock(context, entry.at),
                          leading: Icon(
                            dayLogIcon(entry.kind),
                            semanticLabel: !isIndex && task == null
                                ? null
                                : kind,
                            size: tokens.typography.size.caption,
                            color: time,
                          ),
                          timeColor: time,
                          trailing: isIndex
                              ? null
                              : Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // For the menu, or the title would break anew.
                                    if (widget.canRemovePlace)
                                      SizedBox(width: tokens.spacing.step7),
                                    const DayRowTrailing(
                                      icon: LottiIcons.chevronRight,
                                    ),
                                  ],
                                ),
                          below: body.isEmpty
                              ? null
                              : Padding(
                                  padding: EdgeInsets.only(
                                    top: tokens.spacing.step2,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    spacing: tokens.spacing.step3,
                                    children: body,
                                  ),
                                ),
                          child: photo != null && isIndex
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  spacing: tokens.spacing.step3,
                                  children: [
                                    DayPhoto(
                                      photo,
                                      frame: (it) => ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                          tokens.radii.xs,
                                        ),
                                        child: SizedBox(
                                          width: tokens.spacing.step8,
                                          height: tokens.spacing.step8,
                                          child: it,
                                        ),
                                      ),
                                    ),
                                    Expanded(child: title),
                                  ],
                                )
                              : title,
                        ),
                        if (entry.entity case final JournalVideo video
                            when !isIndex)
                          Padding(
                            padding: EdgeInsets.only(
                              left: DayRowScaffold.inset(context),
                              right: DayRowScaffold.inset(context),
                              bottom: tokens.spacing.step4,
                            ),
                            child: LayoutBuilder(
                              builder: (_, constraints) => VideoThumbnail(
                                video,
                                size: constraints.maxWidth,
                                aspectRatio: 16 / 9,
                              ),
                            ),
                          ),
                        // As wide as the row, or it stood beside an empty column.
                        if (photo != null && !isIndex)
                          DayPhoto(
                            photo,
                            frame: (it) => Padding(
                              padding: EdgeInsets.only(
                                left: DayRowScaffold.inset(context),
                                right: DayRowScaffold.inset(context),
                                bottom: tokens.spacing.step4,
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  tokens.radii.m,
                                ),
                                child: AspectRatio(
                                  aspectRatio: 16 / 9,
                                  child: it,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (onShow != null)
                    PositionedDirectional(
                      top: 0,
                      bottom: 0,
                      end: 0,
                      child: Focus(
                        canRequestFocus: false,
                        skipTraversal: true,
                        onFocusChange: (has) =>
                            setState(() => _isTouched = has),
                        // Over the words, which would break anew for it. Without a
                        // pointer it is on the card.
                        child: IgnorePointer(
                          ignoring: !_isTouched,
                          child: Opacity(
                            opacity: _isTouched ? 1 : 0,
                            child: Center(
                              child: MapPlateButton(
                                icon: LottiIcons.openPage,
                                label: messages.dailyOsNextMapOpenEntry,
                                hasLabel: false,
                                onPressed: open,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  // Before the chevron, in the room that is kept for it.
                  if (widget.canRemovePlace && _isHere)
                    PositionedDirectional(
                      // Level with the first line.
                      top: body.isEmpty
                          ? 0
                          : tokens.spacing.step1 - tokens.spacing.step3,
                      end: tokens.spacing.step7,
                      child: DayLogPlaceMenu(entry: entry),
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
          ),
        ),
      ],
    );
  }
}
