import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:clock/clock.dart';
import 'package:flutter/gestures.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_timeline_block.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_timeline_fold_surface.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_timeline_folding.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_timeline_overlap.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/typography_helpers.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

export 'package:lotti/features/daily_os_next/ui/widgets/day_timeline_block.dart';

part 'day_timeline_widgets.dart';

/// Hour-by-hour timeline rendering of a [DraftPlan].
///
/// Layout:
/// - Left rail (50 px) with hour labels over a midnight-to-midnight day.
/// - Content column with hour grid lines, energy bands behind, blocks
///   positioned absolutely by `start` / `end` minutes, and a now-line
///   if the current time falls inside the window.
/// - Planned blocks gain a 1 px dashed outline so the plan reads as
///   provisional; recorded blocks render solid.
class DayTimeline extends StatefulWidget {
  const new({
    required this.draft,
    this.startHour = 0,
    this.endHour = 24,
    this.pxPerMinute = 1.0,
    this.actualBlocks,
    this.onRenameBlock,
    this.onEditBlock,
    this.onRescheduleBlock,
    this.clock,
    this.showGestureHint = true,
    this.onGesturesLearned,
    this.comparisonBreakpoint = kDesktopBreakpoint,
    this.isRedacted,
    this.toolbarLeading,
    this.toolbarTrailing,
    this.header,
    this.contentPadding = EdgeInsets.zero,
    super.key,
  }) : assert(pxPerMinute > 0, 'pxPerMinute must be positive');

  final DraftPlan draft;
  final int startHour;
  final int endHour;

  /// Vertical scale of the lanes. Strictly positive: the overlap layout
  /// converts the readable block height into minutes by dividing by it.
  final double pxPerMinute;

  /// Measured pane width at which the planned and actual lanes render side
  /// by side instead of as swipeable pages. Defaults to [kDesktopBreakpoint],
  /// which is tuned for a full content pane; a narrow embed (the docked
  /// day-view column) passes a smaller value so its widest setting still
  /// earns the two-lane comparison.
  final double comparisonBreakpoint;

  /// Whether the toolbar shows the one-shot "Swipe for actual · pinch to
  /// zoom" coaching line. Hosts pass false once the user has demonstrated
  /// the gestures (see [onGesturesLearned]); chrome should not keep
  /// explaining what the hands already know.
  final bool showGestureHint;

  /// Fired once per widget lifetime on the first lane page, pinch zoom,
  /// or lane-mode toggle — the host persists it and retires the hint.
  final VoidCallback? onGesturesLearned;

  /// Recorded work sessions projected from the real journal. Falls back
  /// to [DraftPlan.actualBlocks] for tests and mock fixtures.
  final List<TimeBlock>? actualBlocks;

  /// Inline rename for standalone planned blocks (handoff v2 item 3).
  /// Only the plan pane offers editing; tracked blocks already
  /// happened and stay read-only.
  final void Function(TimeBlock block, String title)? onRenameBlock;

  /// Opens the complete editor for an editable planned block. Imported
  /// calendar events and recorded sessions deliberately never receive it.
  final ValueChanged<TimeBlock>? onEditBlock;

  /// Persists a direct-manipulation move or resize. Returning false asks the
  /// timeline to roll its optimistic preview back to the prior bounds.
  final Future<bool> Function(
    TimeBlock block,
    DateTime start,
    DateTime end,
  )?
  onRescheduleBlock;

  /// Injected clock used by the now-line. Defaults to `DateTime.now`.
  /// Tests pass a fixed `DateTime` to render the line deterministically.
  final DateTime Function()? clock;

  /// Decides per block whether it is drawn **redacted**: a plain neutral
  /// slab at the right time and height, with no title, no category colour
  /// and no interaction. Lockdown uses it so the day still reads as a whole
  /// while blocks outside the locked category reveal nothing. `null` (the
  /// default) redacts nothing.
  final bool Function(TimeBlock block)? isRedacted;

  /// Host-supplied controls at the start of the toolbar row, in the room the
  /// one-shot gesture hint would otherwise use (a host with its own controls
  /// there has no width left for a coaching line). The docked day-view
  /// column puts its date strip here so stepping through days and switching
  /// the lane format share one line of chrome.
  final Widget? toolbarLeading;

  /// Host-supplied controls at the end of the toolbar row, after the
  /// lane-mode toggle. The docked day-view column puts its hide button here.
  final Widget? toolbarTrailing;

  /// Shown above the day inside its scroll, toolbar and all, so it scrolls
  /// away with the timeline — a phone's day summary, which would otherwise
  /// hold a third of the screen.
  final Widget? header;

  /// The inset of the toolbar and the hour grid, but not of [header], which
  /// keeps its own.
  final EdgeInsets contentPadding;

  @override
  State<DayTimeline> createState() => _DayTimelineState();
}

class _DayTimelineState extends State<DayTimeline> {
  static const _minPxPerMinute = 0.55;
  static const _maxPxPerMinute = 3.2;
  // The next lane shows only its leading stripe (`_PagedLane` clips the
  // rest), so the page leaves it just that sliver and gives the lane in
  // view the width its titles need.
  static const _horizontalPeekFraction = 0.96;

  Timer? _timer;
  late DateTime _now;
  late double _pxPerMinute;
  late final PageController _pageController;
  late final ScrollController _timelineScrollController;
  final Map<int, Offset> _activePointers = <int, Offset>{};
  double? _pinchStartVerticalDistance;
  double? _pinchStartHorizontalDistance;
  late double _pinchStartPxPerMinute;
  double _timelineScrollOffset = 0;
  bool _timelineScrollRestoreScheduled = false;
  final Set<int> _expandedFoldRegionStarts = <int>{};
  _TimelineComparisonMode? _comparisonModeOverride;
  _TimelineComparisonMode _lastAutoComparisonMode =
      _TimelineComparisonMode.paged;

  /// Folding state from the most recent build, reused by [_centerOnNow]
  /// (which runs post-frame) instead of recomputing it from the blocks.
  TimelineFoldingState? _builtFoldingState;

  /// Holds [DayTimeline.header] and the toolbar when they scroll with the
  /// day; its height is where the hour grid starts in the scroll.
  final GlobalKey _leadKey = GlobalKey();

  double get _leadExtent =>
      (_leadKey.currentContext?.findRenderObject() as RenderBox?)
          ?.size
          .height ??
      0;

  /// Debounces [DayTimeline.onGesturesLearned] to one firing per lifetime.
  bool _gesturesLearnedFired = false;
  bool _arrangeMode = false;

  void _markGesturesLearned() {
    if (_gesturesLearnedFired) return;
    _gesturesLearnedFired = true;
    widget.onGesturesLearned?.call();
  }

  @override
  void initState() {
    super.initState();
    _pxPerMinute = widget.pxPerMinute;
    _initialLanePage = _recordedLaneFirst ? 1 : 0;
    _pageController = PageController(
      initialPage: _initialLanePage,
      viewportFraction: _horizontalPeekFraction,
    )..addListener(_onLanePageScroll);
    _timelineScrollController = ScrollController()
      ..addListener(_recordTimelineScrollOffset);
    _pinchStartPxPerMinute = _pxPerMinute;
    _now = (widget.clock ?? clock.now)();
    if (widget.clock == null) {
      // Re-render once per minute when using the ambient clock so the
      // now-line tracks time. Skipped under test (fixed clock param).
      _scheduleNextMinute();
    }
    // Open with the now-line framed in the upper half of the viewport so
    // "where am I in the day" needs no scrolling.
    WidgetsBinding.instance.addPostFrameCallback((_) => _centerOnNow());
  }

  @override
  void didUpdateWidget(covariant DayTimeline oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pxPerMinute != widget.pxPerMinute) {
      _pxPerMinute = widget.pxPerMinute;
    }
    _reselectLaneIfPlanPresenceChanged();
  }

  /// With nothing planned the planned lane is empty by construction, so a
  /// phone opens on the recorded lane — where tracked time and events are —
  /// rather than on a blank page with the real content one swipe away.
  bool get _recordedLaneFirst => widget.draft.blocks.isEmpty;

  /// The lane the pager opened on — or was last re-pointed at, see
  /// [_reselectLaneIfPlanPresenceChanged]; the swipe is learned by travelling
  /// away from it, not by where it started.
  late int _initialLanePage;

  /// Follows the natural first lane when "nothing planned" flips under a
  /// live widget. The docked day-view column hands this timeline
  /// `DraftPlan.emptyForDay` while the plan provider is still loading, so
  /// the pager opened on the recorded lane; once the real plan resolves the
  /// state is kept, and without this the planned day would stay on the
  /// Actual lane under a coaching line pointing the wrong way. The jump is
  /// programmatic and lands on the new baseline, so it never reads as the
  /// user's swipe.
  void _reselectLaneIfPlanPresenceChanged() {
    final lane = _recordedLaneFirst ? 1 : 0;
    if (lane == _initialLanePage) return;
    _initialLanePage = lane;
    if (_pageController.hasClients) _pageController.jumpToPage(lane);
  }

  void _onLanePageScroll() {
    final page = _pageController.hasClients ? _pageController.page : null;
    // Half a page of travel = the swipe gesture has been demonstrated.
    if (page != null && (page - _initialLanePage).abs() > 0.5) {
      _markGesturesLearned();
    }
  }

  void _scheduleNextMinute() {
    final now = clock.now();
    final delay = Duration(
      seconds: 60 - now.second,
      milliseconds: -now.millisecond,
    );
    _timer = Timer(delay, () {
      if (!mounted) return;
      setState(() => _now = clock.now());
      _scheduleNextMinute();
    });
  }

  /// Scrolls the timeline so the now-line sits ~45% down the viewport.
  /// No-op when now is outside the day's window or nothing scrolls.
  ///
  /// Runs post-frame, so [_builtFoldingState] from the build that just
  /// laid out the scrollable is the geometry the viewport actually shows.
  void _centerOnNow() {
    if (!mounted || !_timelineScrollController.hasClients) return;
    final foldingState = _builtFoldingState;
    if (foldingState == null) return;
    final position = _timelineScrollController.position;
    if (position.maxScrollExtent <= 0) return;
    final dayDate = widget.draft.dayDate;
    final windowStart = DateTime(
      dayDate.year,
      dayDate.month,
      dayDate.day,
      widget.startHour,
    );
    final windowEnd = windowStart.add(
      Duration(hours: widget.endHour - widget.startHour),
    );
    if (!_now.isAfter(windowStart) ||
        !_now.isBefore(windowEnd) ||
        !_isSameDay(_now, dayDate)) {
      return;
    }
    final nowTop = foldingState.positionForDate(
      _now,
      windowStart: windowStart,
      pxPerMinute: _pxPerMinute,
    );
    final target = (_leadExtent + nowTop - position.viewportDimension * 0.45)
        .clamp(
          0.0,
          position.maxScrollExtent,
        );
    _timelineScrollController.jumpTo(target);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController
      ..removeListener(_onLanePageScroll)
      ..dispose();
    _timelineScrollController
      ..removeListener(_recordTimelineScrollOffset)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final hours = widget.endHour - widget.startHour;
    final actualBlocks = widget.actualBlocks ?? widget.draft.actualBlocks;
    final foldingState = TimelineFoldingState.fromBlocks(
      blocks: [...widget.draft.blocks, ...actualBlocks],
      dayDate: widget.draft.dayDate,
      startHour: widget.startHour,
      endHour: widget.endHour,
      expandedRegionStarts: _arrangeMode
          ? {
              for (var hour = widget.startHour; hour < widget.endHour; hour++)
                hour,
            }
          : _expandedFoldRegionStarts,
      collapsedHourHeight: tokens.spacing.step3,
    );
    _builtFoldingState = foldingState;
    final totalHeight = foldingState.totalHeight(_pxPerMinute);

    final windowStart = DateTime(
      widget.draft.dayDate.year,
      widget.draft.dayDate.month,
      widget.draft.dayDate.day,
      widget.startHour,
    );
    final windowEnd = windowStart.add(Duration(hours: hours));
    final nowInWindow =
        _now.isAfter(windowStart) &&
        _now.isBefore(windowEnd) &&
        _isSameDay(_now, widget.draft.dayDate);
    // The toolbar names the lanes — over them side by side, with its
    // Plan | Actual switch when paged — unless a host takes its leading slot;
    // only then does each lane carry its own name.
    final lanesNamedAbove = widget.toolbarLeading == null;
    final paneLabelHeight =
        tokens.typography.lineHeight.overline + tokens.spacing.step2;
    final timelineTopInset = paneLabelHeight + tokens.spacing.step3;
    // The scroll content is exactly what a pane lays out — its label, the
    // folded hour grid and the pane's own vertical inset — plus `step10`
    // below the last hour, the room the agenda leaves too, so the last fold
    // pill can scroll clear of the host's fade at the footer. Spelled in the
    // pane's terms rather than as one larger token so it keeps fitting when
    // a spacing token changes.
    final timelineContentHeight =
        paneLabelHeight +
        totalHeight +
        tokens.spacing.step5 +
        tokens.spacing.step10;
    // Hour labels and the now-chip live on the rail. The labels end `step6`
    // inside it, and the rail is as wide as puts that edge on the rows' time
    // column — the row inset plus the column — so the page's times stand on
    // one vertical on every tab. It never narrows below `step11` at the text
    // scale, the room the now-chip needs.
    final timeRailWidth = math.max(
      MediaQuery.textScalerOf(context).scale(tokens.spacing.step11),
      DayRowScaffold.inset(context) +
          DayRowScaffold.timeColumnWidth(context) +
          tokens.spacing.step6,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final comparisonMode = _comparisonModeForWidth(
          constraints.maxWidth - widget.contentPadding.horizontal,
        );
        final toolbarHeight = tokens.spacing.step9 + tokens.spacing.step3;
        final canArrange = widget.onRescheduleBlock != null;
        final showToolbar = constraints.maxHeight >= toolbarHeight;
        final header = widget.header;
        final toolbar = showToolbar
            ? Padding(
                padding: widget.contentPadding,
                child: _TimelineToolbar(
                  leading: widget.toolbarLeading,
                  trailing: widget.toolbarTrailing,
                  mode: comparisonMode,
                  arrangeMode: _arrangeMode,
                  timeRailWidth: timeRailWidth,
                  onToggleMode: _toggleComparisonMode,
                  onToggleArrange: canArrange ? _toggleArrangeMode : null,
                  lanes: comparisonMode == _TimelineComparisonMode.paged
                      ? _pageController
                      : null,
                ),
              )
            : null;
        return Column(
          children: [
            if (header == null) ?toolbar,
            Expanded(
              child: Listener(
                onPointerDown: _handlePointerDown,
                onPointerMove: _handlePointerMove,
                onPointerUp: _handlePointerEnd,
                onPointerCancel: _handlePointerEnd,
                onPointerPanZoomStart: _handlePointerPanZoomStart,
                onPointerPanZoomUpdate: _handlePointerPanZoomUpdate,
                onPointerPanZoomEnd: _handlePointerPanZoomEnd,
                child: SingleChildScrollView(
                  key: const Key('daily_os_timeline_scroll'),
                  controller: _timelineScrollController,
                  child: _scrollContent(
                    header,
                    toolbar,
                    Padding(
                      padding: widget.contentPadding,
                      child: SizedBox(
                        height: timelineContentHeight,
                        child: Stack(
                          children: [
                            Positioned(
                              left: timeRailWidth,
                              top: timelineTopInset,
                              right: tokens.spacing.step3,
                              height: totalHeight,
                              child: _GridLines(
                                foldingState: foldingState,
                                pxPerMinute: _pxPerMinute,
                              ),
                            ),
                            Positioned.fill(
                              left: timeRailWidth,
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: tokens.spacing.step3,
                                ),
                                child:
                                    comparisonMode ==
                                        _TimelineComparisonMode.both
                                    ? Row(
                                        children: [
                                          Expanded(
                                            child: _TimelinePane(
                                              isRedacted: widget.isRedacted,
                                              label: lanesNamedAbove
                                                  ? null
                                                  : context
                                                        .messages
                                                        .dailyOsNextTimelinePlanned,
                                              blocks: widget.draft.blocks,
                                              bands: widget.draft.bands,
                                              paneKey: const Key(
                                                'daily_os_timeline_plan_pane',
                                              ),
                                              foldingState: foldingState,
                                              labelHeight: paneLabelHeight,
                                              totalHeight: totalHeight,
                                              windowStart: windowStart,
                                              pxPerMinute: _pxPerMinute,
                                              now: nowInWindow ? _now : null,
                                              currentTime: _now,
                                              showBands: true,
                                              tracked: false,
                                              onRenameBlock:
                                                  widget.onRenameBlock,
                                              onEditBlock: widget.onEditBlock,
                                              arrangeMode: _arrangeMode,
                                              onRescheduleBlock:
                                                  widget.onRescheduleBlock,
                                            ),
                                          ),
                                          SizedBox(width: tokens.spacing.step3),
                                          Expanded(
                                            child: _TimelinePane(
                                              isRedacted: widget.isRedacted,
                                              label: lanesNamedAbove
                                                  ? null
                                                  : context
                                                        .messages
                                                        .dailyOsNextTimelineActual,
                                              blocks: actualBlocks,
                                              bands: const [],
                                              paneKey: const Key(
                                                'daily_os_timeline_actual_pane',
                                              ),
                                              foldingState: foldingState,
                                              labelHeight: paneLabelHeight,
                                              totalHeight: totalHeight,
                                              windowStart: windowStart,
                                              pxPerMinute: _pxPerMinute,
                                              now: nowInWindow ? _now : null,
                                              currentTime: _now,
                                              showBands: false,
                                              tracked: true,
                                              onRenameBlock: null,
                                              onEditBlock: null,
                                              arrangeMode: false,
                                              onRescheduleBlock: null,
                                            ),
                                          ),
                                        ],
                                      )
                                    : PageView(
                                        controller: _pageController,
                                        padEnds: false,
                                        children: [
                                          _PagedLane(
                                            controller: _pageController,
                                            index: 0,
                                            // The lane's blocks keep their own step3 edge inset;
                                            // no further gutter before the peek.
                                            child: _TimelinePane(
                                              isRedacted: widget.isRedacted,
                                              label: lanesNamedAbove
                                                  ? null
                                                  : context
                                                        .messages
                                                        .dailyOsNextTimelinePlanned,
                                              blocks: widget.draft.blocks,
                                              bands: widget.draft.bands,
                                              paneKey: const Key(
                                                'daily_os_timeline_plan_pane',
                                              ),
                                              foldingState: foldingState,
                                              labelHeight: paneLabelHeight,
                                              totalHeight: totalHeight,
                                              windowStart: windowStart,
                                              pxPerMinute: _pxPerMinute,
                                              now: nowInWindow ? _now : null,
                                              currentTime: _now,
                                              showBands: true,
                                              tracked: false,
                                              onRenameBlock:
                                                  widget.onRenameBlock,
                                              onEditBlock: widget.onEditBlock,
                                              arrangeMode: _arrangeMode,
                                              onRescheduleBlock:
                                                  widget.onRescheduleBlock,
                                            ),
                                          ),
                                          _PagedLane(
                                            controller: _pageController,
                                            index: 1,
                                            // The lane's blocks keep their own step3 edge inset;
                                            // no further gutter before the peek.
                                            child: _TimelinePane(
                                              isRedacted: widget.isRedacted,
                                              label: lanesNamedAbove
                                                  ? null
                                                  : context
                                                        .messages
                                                        .dailyOsNextTimelineActual,
                                              blocks: actualBlocks,
                                              bands: const [],
                                              paneKey: const Key(
                                                'daily_os_timeline_actual_pane',
                                              ),
                                              foldingState: foldingState,
                                              labelHeight: paneLabelHeight,
                                              totalHeight: totalHeight,
                                              windowStart: windowStart,
                                              pxPerMinute: _pxPerMinute,
                                              now: nowInWindow ? _now : null,
                                              currentTime: _now,
                                              showBands: false,
                                              tracked: true,
                                              onRenameBlock: null,
                                              onEditBlock: null,
                                              arrangeMode: false,
                                              onRescheduleBlock: null,
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                            Positioned(
                              left: timeRailWidth,
                              top: timelineTopInset,
                              right: tokens.spacing.step3,
                              height: totalHeight,
                              child: FoldRegionLayer(
                                foldingState: foldingState,
                                pxPerMinute: _pxPerMinute,
                                onToggleFoldRegion: _toggleFoldRegion,
                              ),
                            ),
                            Positioned(
                              left: 0,
                              top: 0,
                              bottom: 0,
                              width: timeRailWidth,
                              child: _SharedHourRail(
                                foldingState: foldingState,
                                pxPerMinute: _pxPerMinute,
                                now: nowInWindow ? _now : null,
                                windowStart: windowStart,
                                topInset: timelineTopInset,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// The scroll's content: the hour [grid] alone, or — under a
  /// [DayTimeline.header] — the header and the [toolbar] above it, so both
  /// scroll away with the day.
  Widget _scrollContent(Widget? header, Widget? toolbar, Widget grid) =>
      // One shape with or without a header: the grid keeps its place in the
      // tree when the header comes or goes (a window crossing the desktop
      // breakpoint), so its lane pager is never mounted twice.
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (header != null)
            KeyedSubtree(
              key: _leadKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [header, ?toolbar],
              ),
            ),
          KeyedSubtree(key: const ValueKey('timeline_grid'), child: grid),
        ],
      );

  void _toggleComparisonMode() {
    // Discovering the lane toggle teaches the same fact as the swipe.
    _markGesturesLearned();
    final comparisonMode = _effectiveComparisonMode;
    setState(() {
      _comparisonModeOverride = comparisonMode == _TimelineComparisonMode.paged
          ? _TimelineComparisonMode.both
          : _TimelineComparisonMode.paged;
    });
  }

  void _toggleArrangeMode() {
    final enabling = !_arrangeMode;
    setState(() => _arrangeMode = enabling);
    if (enabling &&
        _effectiveComparisonMode == _TimelineComparisonMode.paged &&
        _pageController.hasClients) {
      _pageController.jumpToPage(0);
    }
  }

  void _toggleFoldRegion(int startHour) {
    setState(() {
      if (!_expandedFoldRegionStarts.remove(startHour)) {
        _expandedFoldRegionStarts.add(startHour);
      }
    });
    _scheduleTimelineScrollRestore();
  }

  void _handlePointerDown(PointerDownEvent event) {
    _activePointers[event.pointer] = event.localPosition;
    if (_activePointers.length == 2) {
      final distances = _pointerDistances();
      _pinchStartVerticalDistance = distances.$1;
      _pinchStartHorizontalDistance = distances.$2;
      _pinchStartPxPerMinute = _pxPerMinute;
    }
  }

  void _handlePointerMove(PointerMoveEvent event) {
    if (!_activePointers.containsKey(event.pointer)) return;
    _activePointers[event.pointer] = event.localPosition;
    if (_activePointers.length != 2) return;

    final startVertical = _pinchStartVerticalDistance;
    final startHorizontal = _pinchStartHorizontalDistance;
    if (startVertical == null || startHorizontal == null) return;

    final distances = _pointerDistances();
    final verticalScale = startVertical <= 0
        ? 1.0
        : distances.$1 / startVertical;
    final horizontalScale = startHorizontal <= 0
        ? 1.0
        : distances.$2 / startHorizontal;

    final horizontalDelta = (horizontalScale - 1).abs();
    final verticalDelta = (verticalScale - 1).abs();
    if (horizontalDelta > 0.16 && horizontalDelta > verticalDelta * 1.35) {
      final comparisonMode = _effectiveComparisonMode;
      final nextMode = horizontalScale < 0.82
          ? _TimelineComparisonMode.both
          : horizontalScale > 1.08
          ? _TimelineComparisonMode.paged
          : comparisonMode;
      if (nextMode != comparisonMode) {
        setState(() => _comparisonModeOverride = nextMode);
      }
      return;
    }

    if (verticalDelta < 0.02) return;
    _applyScaleFromStart(verticalScale);
  }

  void _handlePointerPanZoomStart(PointerPanZoomStartEvent event) {
    _pinchStartPxPerMinute = _pxPerMinute;
  }

  void _handlePointerPanZoomUpdate(PointerPanZoomUpdateEvent event) {
    final scale = event.scale;
    if (!scale.isFinite || (scale - 1).abs() < 0.01) return;
    _applyScaleFromStart(scale);
  }

  void _handlePointerPanZoomEnd(PointerPanZoomEndEvent event) {
    _pinchStartPxPerMinute = _pxPerMinute;
  }

  void _applyScaleFromStart(double scale) {
    final currentPxPerMinute = _pxPerMinute;
    final next = (_pinchStartPxPerMinute * scale).clamp(
      _minPxPerMinute,
      _maxPxPerMinute,
    );
    if ((next - currentPxPerMinute).abs() >= 0.01) {
      _markGesturesLearned();
      // Scale gestures arrive through the Listener that wraps the timeline's
      // scroll view, and it only receives pointers that hit that scroll view
      // — so the controller is attached whenever a pinch reaches here.
      final currentOffset = _timelineScrollController.position.pixels;
      final scrollScale = next / currentPxPerMinute;
      // Only the hour grid scales; a header scrolled with it keeps its height.
      final lead = math.min(currentOffset, _leadExtent);
      setState(() {
        _pxPerMinute = next;
        _timelineScrollOffset = lead + (currentOffset - lead) * scrollScale;
      });
      _scheduleTimelineScrollRestore();
    }
  }

  void _handlePointerEnd(PointerEvent event) {
    _activePointers.remove(event.pointer);
    if (_activePointers.length < 2) {
      _pinchStartVerticalDistance = null;
      _pinchStartHorizontalDistance = null;
      _pinchStartPxPerMinute = _pxPerMinute;
    }
  }

  (double, double) _pointerDistances() {
    final values = _activePointers.values.toList(growable: false);
    if (values.length < 2) return (0, 0);
    return (
      (values[0].dy - values[1].dy).abs(),
      (values[0].dx - values[1].dx).abs(),
    );
  }

  _TimelineComparisonMode _comparisonModeForWidth(double width) {
    _lastAutoComparisonMode = width >= widget.comparisonBreakpoint
        ? _TimelineComparisonMode.both
        : _TimelineComparisonMode.paged;
    return _effectiveComparisonMode;
  }

  _TimelineComparisonMode get _effectiveComparisonMode =>
      _comparisonModeOverride ?? _lastAutoComparisonMode;

  void _recordTimelineScrollOffset() {
    if (!_timelineScrollController.hasClients) return;
    _timelineScrollOffset = _timelineScrollController.position.pixels;
  }

  void _scheduleTimelineScrollRestore() {
    if (_timelineScrollRestoreScheduled) return;
    _timelineScrollRestoreScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _timelineScrollRestoreScheduled = false;
      if (!mounted || !_timelineScrollController.hasClients) return;
      final position = _timelineScrollController.position;
      final offset = _timelineScrollOffset.clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      );
      if ((position.pixels - offset).abs() >= 0.5) {
        _timelineScrollController.jumpTo(offset);
      }
    });
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
