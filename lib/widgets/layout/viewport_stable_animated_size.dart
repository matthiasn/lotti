import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show precisionErrorTolerance;
import 'package:flutter/rendering.dart';
import 'package:lotti/features/design_system/theme/motion_tokens.dart';
import 'package:lotti/utils/scroll_anchor.dart';
import 'package:material_ui/material_ui.dart';

/// The scroll controller of a detail page (a task, goal, person or event). It
/// preserves visible content while an armed off-screen region changes the
/// scrollable's extent.
///
/// The position consumes exact region deltas while applying new content
/// dimensions, where the viewport can repeat layout with the corrected offset
/// before it paints. If unrelated content below the held region shrinks far
/// enough to force a range clamp, the position temporarily retains that
/// trailing extent until the user scrolls back inside the real range. This
/// avoids both a one-frame displacement and a delayed jump when the hold ends.
///
/// Give it to a [CustomScrollView]. A [SingleChildScrollView] does not lay out
/// again for a corrected offset, so a fling there snaps back to its old one.
class ViewportStableScrollController extends ScrollController
    implements CooperativeScrollStabilizer {
  new({
    super.initialScrollOffset,
    super.keepScrollOffset,
    super.debugLabel,
  }) {
    addListener(_releaseOnUnexpectedOffsetChange);
  }

  bool _isExplicitlyHolding = false;
  bool _isAnimatedSizeHolding = false;

  /// Whether the current explicit hold also admits regions that are stabilized
  /// only while they are scrolled above the viewport. See [hold].
  bool _isOffscreenRegionHoldArmed = false;
  double _pendingExtentDelta = 0;
  double? _expectedOffset;
  Timer? _explicitReleaseTimer;
  Timer? _animatedSizeReleaseTimer;

  static const _tolerance = 1.0;

  bool get _isHolding => _isExplicitlyHolding || _isAnimatedSizeHolding;

  double? get _desiredHeldOffset {
    final expectedOffset = _expectedOffset;
    if (!_isHolding || expectedOffset == null) return null;
    return expectedOffset + _pendingExtentDelta;
  }

  /// Explicitly preserves reported-region content until [duration] elapses.
  ///
  /// This hold is independent of the shorter automatic holds owned by
  /// [ViewportStableAnimatedSize], so an unrelated animation ending cannot
  /// release a checklist suggestion batch early.
  ///
  /// [includeOffscreenRegions] additionally admits deltas from regions built as
  /// `ViewportStableSizeReporter(offscreenOnly: true)` — regions whose own
  /// height change must be compensated only while they are out of sight. The
  /// task page's checklist and linked-tasks bands are the case this exists
  /// for: a checklist item landing there pushes everything below it down,
  /// which matters only once the AI card above has scrolled out of view and
  /// the page is pinning the seam below the bands. While the card is visible
  /// the page pins the card's own bottom edge instead, and the band growing
  /// beneath it is the reflow the user is watching — new content appearing,
  /// only what lies under it moving.
  ///
  /// The caller owns that predicate rather than the region, because the caller
  /// must pick a matching post-frame [ScrollAnchor] in the same breath: the
  /// anchors either side of such a region cannot both be satisfied. Two
  /// mechanisms evaluating "is it off-screen?" independently would disagree
  /// over the padding between their reference points and then fight every
  /// frame.
  void hold(Duration duration, {bool includeOffscreenRegions = false}) {
    if (duration <= Duration.zero) return;
    _beginHold();
    _isExplicitlyHolding = true;
    _isOffscreenRegionHoldArmed = includeOffscreenRegions;
    _explicitReleaseTimer?.cancel();
    _explicitReleaseTimer = Timer(duration, _releaseExplicitHold);
  }

  void _holdAnimatedSize(Duration duration) {
    if (duration <= Duration.zero) return;
    _beginHold();
    _isAnimatedSizeHolding = true;
    _animatedSizeReleaseTimer?.cancel();
    _animatedSizeReleaseTimer = Timer(duration, _releaseAnimatedSizeHold);
  }

  void _beginHold() {
    _expectedOffset = positions.length == 1 ? offset : null;
  }

  @override
  bool ownsOffset(double offset) {
    final expectedOffset = _expectedOffset;
    return expectedOffset != null &&
        (offset - expectedOffset).abs() <= _tolerance;
  }

  @override
  void adoptCorrection(double target) {
    if (!_isHolding) return;
    _expectedOffset = target;
  }

  void _releaseOnUnexpectedOffsetChange() {
    if (positions.length != 1) return;
    final stablePosition = position;
    if (stablePosition is _ViewportStableScrollPosition) {
      stablePosition._releaseRetainedExtentIfWithinRealRange();
    }
    if (!_isHolding) return;
    final expectedOffset = _expectedOffset;
    if (expectedOffset == null) return;
    if ((offset - expectedOffset).abs() > _tolerance) {
      _releaseAllHolds();
    } else {
      _expectedOffset = offset;
    }
  }

  void _releaseExplicitHold() {
    _explicitReleaseTimer?.cancel();
    _explicitReleaseTimer = null;
    _isExplicitlyHolding = false;
    _isOffscreenRegionHoldArmed = false;
    _resetIfIdle();
  }

  void _releaseAnimatedSizeHold() {
    _animatedSizeReleaseTimer?.cancel();
    _animatedSizeReleaseTimer = null;
    _isAnimatedSizeHolding = false;
    _resetIfIdle();
  }

  void _releaseAllHolds() {
    _explicitReleaseTimer?.cancel();
    _explicitReleaseTimer = null;
    _animatedSizeReleaseTimer?.cancel();
    _animatedSizeReleaseTimer = null;
    _isExplicitlyHolding = false;
    _isAnimatedSizeHolding = false;
    _isOffscreenRegionHoldArmed = false;
    _resetIfIdle();
  }

  void _resetIfIdle() {
    if (_isHolding) return;
    _pendingExtentDelta = 0;
    _expectedOffset = null;
  }

  void _releaseAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _releaseAnimatedSizeHold();
    });
  }

  // No minimum on a delta: a height easing by less than a pixel a frame adds
  // up to a visible creep.
  void _reportExtentDelta(double delta) {
    if (!_isHolding || delta == 0) return;
    _queueExtentDelta(delta);
  }

  void _reportExplicitExtentDelta(double delta) {
    if (!_isExplicitlyHolding || delta == 0) return;
    _queueExtentDelta(delta);
  }

  /// Takes a height change nobody can see out of the offset, from inside the
  /// layout pass that made it.
  void _absorbUnseenExtentDelta(double delta) {
    if (delta == 0) return;
    _holdAnimatedSize(MotionDurations.short2);
    _queueExtentDelta(delta);
  }

  /// A delta from a region that is compensated only while it is off-screen;
  /// see [hold]'s `includeOffscreenRegions`.
  void _reportOffscreenRegionExtentDelta(double delta) {
    if (!_isOffscreenRegionHoldArmed) return;
    _reportExplicitExtentDelta(delta);
  }

  void _queueExtentDelta(double delta) {
    _pendingExtentDelta += delta;
    // The total scroll extent can remain unchanged when unrelated content
    // below shrinks in the same frame. Flag the position so
    // applyContentDimensions still invokes correctForNewDimensions, where the
    // region-specific delta is applied at the viewport boundary.
    if (positions.length == 1) position.correctBy(0);
  }

  double _takePendingExtentDelta() {
    final delta = _pendingExtentDelta;
    _pendingExtentDelta = 0;
    return delta;
  }

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) {
    return _ViewportStableScrollPosition(
      controller: this,
      physics: physics,
      context: context,
      initialPixels: initialScrollOffset,
      keepScrollOffset: keepScrollOffset,
      oldPosition: oldPosition,
      debugLabel: debugLabel,
    );
  }

  @override
  void dispose() {
    removeListener(_releaseOnUnexpectedOffsetChange);
    _releaseAllHolds();
    super.dispose();
  }
}

class _ViewportStableScrollPosition extends ScrollPositionWithSingleContext {
  new({
    required this.controller,
    required super.physics,
    required super.context,
    required super.initialPixels,
    required super.keepScrollOffset,
    super.oldPosition,
    super.debugLabel,
  });

  final ViewportStableScrollController controller;
  double? _realMaxScrollExtent;
  double? _retainedMaxScrollExtent;

  @override
  bool applyContentDimensions(double minScrollExtent, double maxScrollExtent) {
    _realMaxScrollExtent = maxScrollExtent;
    final desiredHeldOffset = controller._desiredHeldOffset;
    if (desiredHeldOffset != null && desiredHeldOffset > maxScrollExtent) {
      _retainedMaxScrollExtent = math.max(
        _retainedMaxScrollExtent ?? maxScrollExtent,
        desiredHeldOffset,
      );
      controller
        .._expectedOffset = desiredHeldOffset
        .._takePendingExtentDelta();
      if ((pixels - desiredHeldOffset).abs() >
          ViewportStableScrollController._tolerance) {
        correctPixels(desiredHeldOffset);
      }
    } else if ((_retainedMaxScrollExtent ?? double.infinity) <=
        maxScrollExtent + ViewportStableScrollController._tolerance) {
      _retainedMaxScrollExtent = null;
    }

    return super.applyContentDimensions(
      minScrollExtent,
      math.max(maxScrollExtent, _retainedMaxScrollExtent ?? maxScrollExtent),
    );
  }

  /// Keeps a temporary trailing extent while held content would otherwise be
  /// clamped upward by a simultaneous shrink below it. The extent remains
  /// until the user naturally scrolls back inside the real range, avoiding a
  /// delayed jump when the timed hold ends.
  void _releaseRetainedExtentIfWithinRealRange() {
    final realMaxScrollExtent = _realMaxScrollExtent;
    if (_retainedMaxScrollExtent == null || realMaxScrollExtent == null) return;
    if (pixels >
        realMaxScrollExtent + ViewportStableScrollController._tolerance) {
      return;
    }
    _retainedMaxScrollExtent = null;
    correctBy(0);
    final root = context.storageContext.findRenderObject();
    RenderAbstractViewport? viewport;
    void findViewport(RenderObject child) {
      if (viewport != null) return;
      if (child is RenderAbstractViewport) {
        viewport = child;
        return;
      }
      child.visitChildren(findViewport);
    }

    if (root is RenderAbstractViewport) {
      viewport = root;
    } else {
      root?.visitChildren(findViewport);
    }
    viewport?.markNeedsLayout();
  }

  @override
  bool correctForNewDimensions(
    ScrollMetrics oldPosition,
    ScrollMetrics newPosition,
  ) {
    // A drag moves by the finger's delta and a fling is restarted from the
    // offset it finds after new dimensions, so both go on from a corrected
    // one. Any other activity runs to a fixed offset and would undo it.
    if (isScrollingNotifier.value &&
        activity is! DragScrollActivity &&
        activity is! BallisticScrollActivity) {
      controller._releaseAllHolds();
      return super.correctForNewDimensions(oldPosition, newPosition);
    }

    if (controller._isHolding) {
      final delta = controller._takePendingExtentDelta();
      if (delta.abs() > precisionErrorTolerance) {
        // Derive the correction from the last offset owned by the hold, not
        // [pixels]. When content below the reported region shrinks in the same
        // layout pass, Flutter may already have clamped [pixels] to the new max
        // extent before this hook runs. Applying [delta] to that clamped value
        // counts the reported shrink twice and visibly moves the held content.
        final heldOffset = controller._expectedOffset ?? pixels;
        final target = (heldOffset + delta).clamp(
          newPosition.minScrollExtent,
          newPosition.maxScrollExtent,
        );
        if ((target - pixels).abs() > precisionErrorTolerance) {
          controller._expectedOffset = target;
          correctPixels(target);
          return false;
        }
      }
    }

    return super.correctForNewDimensions(oldPosition, newPosition);
  }
}

/// Enables viewport-stable dynamic-size animation for descendants of the task
/// details scroll view.
class TaskScrollStabilityScope extends InheritedWidget {
  const new({
    required this.controller,
    required super.child,
    super.key,
  });

  final ScrollController controller;

  static ScrollController? maybeControllerOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<TaskScrollStabilityScope>()
        ?.controller;
  }

  @override
  bool updateShouldNotify(TaskScrollStabilityScope oldWidget) {
    return controller != oldWidget.controller;
  }
}

/// Reports this region's height changes to the task-details scroll controller.
///
/// The reporter adds no animation of its own. A height change is consumed from
/// the viewport's layout cycle, before paint, in two cases:
///
/// * **The region is fully above the viewport** — always, with no hold armed.
///   Nobody can see it change, so whatever changed it (a rewritten summary, a
///   proposal landing, a synced title) must not move what is on screen. This
///   used to depend on the page arming a hold for each cause it knew about,
///   and every cause it did not know about yanked the page.
/// * **The page armed an explicit hold** — for regions still in view, where
///   only the page knows which edge the user is watching. This is intended
///   for regions such as checklists that already animate their inserted rows
///   but can receive several asynchronous mutations from one user action.
///
/// Outside [TaskScrollStabilityScope] this is a direct pass-through.
///
/// Nest these only deliberately: two reporters over the same subtree both
/// accumulate into the same pending delta, and so does a
/// [ViewportStableAnimatedSize] wrapped inside one. Each band gets exactly one.
class ViewportStableSizeReporter extends StatefulWidget {
  const new({
    required this.child,
    this.offscreenOnly = false,
    super.key,
  });

  final Widget child;

  /// While this region is in view, report its deltas only while the page armed
  /// its hold with [ViewportStableScrollController.hold]'s
  /// `includeOffscreenRegions` — i.e. only while the page has determined that
  /// the AI card above it is scrolled fully above the viewport.
  ///
  /// Regions the user can see must never be compensated this way: a checklist
  /// item landing in a *visible* checklist band is new content appearing, and
  /// correcting it would scroll the page under their pointer. The predicate
  /// lives with the page rather than here because the page must pick the
  /// matching anchor from the same answer — see
  /// [ViewportStableScrollController.hold].
  final bool offscreenOnly;

  @override
  State<ViewportStableSizeReporter> createState() =>
      _ViewportStableSizeReporterState();
}

class _ViewportStableSizeReporterState
    extends State<ViewportStableSizeReporter> {
  /// Whether the region was fully above the viewport when its pending relayout
  /// was requested. Measured before the layout, not after: compensated, the
  /// region's bottom edge stays where it was, so that is the edge to ask.
  bool _isAboveViewport = false;

  void _holdIfFullyAboveViewport(
    ViewportStableScrollController controller,
    RenderBox region,
  ) {
    final bottom = _bottomInViewport(region);
    _isAboveViewport = bottom != null && bottom <= 0;
    // Only has to outlive the frame this relayout lands in; a region that
    // keeps resizing (a row easing open) re-arms on every frame.
    if (_isAboveViewport) controller._holdAnimatedSize(MotionDurations.short2);
  }

  @override
  Widget build(BuildContext context) {
    final controller = TaskScrollStabilityScope.maybeControllerOf(context);
    if (controller is! ViewportStableScrollController) return widget.child;
    return _LayoutInvalidationReporter(
      onWillLayout: (region) => _holdIfFullyAboveViewport(controller, region),
      onHeightDelta: (delta) {
        if (_isAboveViewport) {
          controller._reportExtentDelta(delta);
        } else if (widget.offscreenOnly) {
          controller._reportOffscreenRegionExtentDelta(delta);
        } else {
          controller._reportExplicitExtentDelta(delta);
        }
      },
      child: widget.child,
    );
  }
}

/// The bottom edge of [renderObject] relative to the first line its viewport
/// shows, so a value at or below zero means the region is fully out of sight:
/// above the viewport, or behind a bar pinned to its top.
///
/// Measures only inside the viewport. During route reattachment, ancestors
/// above it (notably Cupertino's FractionalTranslation) may not have a size
/// yet, even though the retained region and viewport have both been laid out.
/// The same goes for a sliver the region has just been moved into.
double? _bottomInViewport(RenderObject? renderObject) {
  if (renderObject is! RenderBox ||
      !renderObject.attached ||
      !renderObject.hasSize) {
    return null;
  }
  final RenderObject? viewport = RenderAbstractViewport.maybeOf(renderObject);
  if (viewport is! RenderBox || !viewport.attached || !viewport.hasSize) {
    return null;
  }
  final firstVisibleLine = _firstVisibleLine(renderObject, viewport);
  if (firstVisibleLine == null) return null;
  return renderObject
          .localToGlobal(
            Offset(0, renderObject.size.height),
            ancestor: viewport,
          )
          .dy -
      firstVisibleLine;
}

/// How far down [viewport] the content [region] stands in is covered by bars
/// pinned above it, or null while its sliver has not been laid out.
double? _firstVisibleLine(RenderObject region, RenderBox viewport) {
  var ancestor = region.parent;
  while (ancestor != null && ancestor != viewport) {
    if (ancestor is RenderSliver) {
      if (ancestor.geometry == null) return null;
      final top = MatrixUtils.transformPoint(
        ancestor.getTransformTo(viewport),
        Offset.zero,
      ).dy;
      return math.max(0, top + ancestor.constraints.overlap);
    }
    ancestor = ancestor.parent;
  }
  return 0;
}

/// Smoothly follows child height changes while keeping later visible content
/// stationary when this entire region is already above the viewport.
///
/// Under reduced motion the height is not animated; the region is still
/// reported and held.
///
/// Outside [TaskScrollStabilityScope] this is a pass-through, which keeps the
/// behavior deliberately scoped to task details.
class ViewportStableAnimatedSize extends StatefulWidget {
  const new({
    required this.child,
    this.duration = MotionDurations.medium2,
    this.curve = MotionCurves.emphasizedDecelerate,
    super.key,
  });

  final Widget child;
  final Duration duration;
  final Curve curve;

  @override
  State<ViewportStableAnimatedSize> createState() =>
      _ViewportStableAnimatedSizeState();
}

class _ViewportStableAnimatedSizeState
    extends State<ViewportStableAnimatedSize> {
  ScrollController? _controller;
  bool _shouldReportHeightDelta = false;

  /// Holds the child's state across the two shapes this builds — with the
  /// size animation and, under reduced motion, without.
  final GlobalKey _childKey = GlobalKey();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextController = TaskScrollStabilityScope.maybeControllerOf(context);
    if (identical(nextController, _controller)) return;
    _controller = nextController;
  }

  @override
  void didUpdateWidget(ViewportStableAnimatedSize oldWidget) {
    super.didUpdateWidget(oldWidget);
    _holdIfFullyAboveViewport();
  }

  void _holdIfFullyAboveViewport() {
    _shouldReportHeightDelta = false;
    final bottom = _bottomInViewport(context.findRenderObject());
    if (bottom == null) return;
    final controller = _controller;
    if (bottom <= 0 && controller is ViewportStableScrollController) {
      _shouldReportHeightDelta = true;
      controller._holdAnimatedSize(widget.duration + MotionDurations.short2);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null) return widget.child;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final child = KeyedSubtree(key: _childKey, child: widget.child);
    return _LayoutInvalidationReporter(
      onWillLayout: (_) => _holdIfFullyAboveViewport(),
      onHeightDelta: (delta) {
        final controller = _controller;
        if (_shouldReportHeightDelta &&
            controller is ViewportStableScrollController) {
          controller._reportExtentDelta(delta);
        }
      },
      // Under reduced motion the region takes its new height at once. Not
      // an AnimatedSize of no length: that one finishes inside its own
      // layout and dirties itself there, which the framework rejects. The
      // hold is released by its timer.
      child: reduceMotion
          ? child
          : AnimatedSize(
              alignment: Alignment.topCenter,
              duration: widget.duration,
              curve: widget.curve,
              onEnd: () {
                final controller = _controller;
                if (controller is ViewportStableScrollController) {
                  controller._releaseAfterFrame();
                }
              },
              child: child,
            ),
    );
  }
}

class _LayoutInvalidationReporter extends SingleChildRenderObjectWidget {
  const new({
    required this.onWillLayout,
    required this.onHeightDelta,
    required super.child,
  });

  /// Called with the region's own render box before it is laid out again.
  /// The box is handed over rather than looked up through an element: a
  /// relayout can be requested while the element is inactive (a band being
  /// reparented), where the lookup asserts.
  final ValueChanged<RenderBox> onWillLayout;
  final ValueChanged<double> onHeightDelta;

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderLayoutInvalidationReporter(
      onWillLayout: onWillLayout,
      onHeightDelta: onHeightDelta,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderLayoutInvalidationReporter renderObject,
  ) {
    renderObject
      ..onWillLayout = onWillLayout
      ..onHeightDelta = onHeightDelta;
  }
}

class _RenderLayoutInvalidationReporter extends RenderProxyBox {
  new({
    required this.onWillLayout,
    required this.onHeightDelta,
  });

  ValueChanged<RenderBox> onWillLayout;
  ValueChanged<double> onHeightDelta;
  bool _hasLaidOut = false;
  double? _previousHeight;

  @override
  void markNeedsLayout() {
    if (_hasLaidOut) onWillLayout(this);
    super.markNeedsLayout();
  }

  @override
  void performLayout() {
    final previousHeight = _previousHeight;
    super.performLayout();
    final currentHeight = size.height;
    _previousHeight = currentHeight;
    _hasLaidOut = true;
    if (previousHeight != null) onHeightDelta(currentHeight - previousHeight);
  }
}

/// A [Column] of a scroll view that keeps what the reader sees in place while
/// anything above it in the column grows, shrinks, appears or leaves.
///
/// Each layout holds the first child the viewport shows where it was. With
/// every child out of sight above, it holds what follows the column. A child
/// in view that changes height reflows what is under it, as in any column.
///
/// Children are followed by their render objects, so key the ones that come
/// and go, and those after them. A child that sizes itself inside a
/// [ViewportStableSizeReporter] would be counted twice.
class ViewportStableColumn extends Column {
  const new({
    required this.controller,
    super.crossAxisAlignment,
    super.children,
    super.key,
  });

  final ViewportStableScrollController controller;

  @override
  RenderFlex createRenderObject(BuildContext context) =>
      _RenderViewportStableColumn(
        controller: controller,
        crossAxisAlignment: crossAxisAlignment,
        textDirection: getEffectiveTextDirection(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderFlex renderObject,
  ) {
    super.updateRenderObject(context, renderObject);
    (renderObject as _RenderViewportStableColumn).controller = controller;
  }
}

class _RenderViewportStableColumn extends RenderFlex {
  new({
    required this.controller,
    required super.crossAxisAlignment,
    required super.textDirection,
  }) : super(direction: Axis.vertical);

  ViewportStableScrollController controller;

  /// Where the last layout put each child.
  Map<RenderBox, ({double top, double bottom})> _laidOut = {};

  @override
  void performLayout() {
    final before = _laidOut;
    // Asked before this layout, of what is on screen now.
    final bottom = _bottomInViewport(this);
    final firstVisible = bottom == null ? null : size.height - bottom;
    final heightBefore = hasSize ? size.height : 0.0;

    super.performLayout();

    double topOf(RenderBox child) =>
        (child.parentData! as FlexParentData).offset.dy;
    final children = getChildrenAsList();
    _laidOut = {
      for (final child in children)
        child: (top: topOf(child), bottom: topOf(child) + child.size.height),
    };
    if (firstVisible == null) return;
    if (heightBefore <= firstVisible) {
      controller._absorbUnseenExtentDelta(size.height - heightBefore);
      return;
    }
    for (final child in children) {
      final was = before[child];
      if (was == null || was.bottom <= firstVisible) continue;
      controller._absorbUnseenExtentDelta(topOf(child) - was.top);
      return;
    }
  }
}

/// Keeps what follows [child] in place when the sliver changes its extent
/// while it is scrolled away, or folded to the bar it leaves pinned.
class ViewportStableSliver extends SingleChildRenderObjectWidget {
  const new({
    required this.controller,
    required Widget super.child,
    super.key,
  });

  final ViewportStableScrollController controller;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderViewportStableSliver(controller);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) => (renderObject as _RenderViewportStableSliver).controller = controller;
}

class _RenderViewportStableSliver extends RenderProxySliver {
  new(this.controller);

  ViewportStableScrollController controller;

  @override
  void performLayout() {
    final before = geometry;
    super.performLayout();
    final after = geometry;
    if (before == null || after == null) return;
    final folded = before.scrollExtent - before.maxScrollObstructionExtent;
    if (constraints.scrollOffset < folded) return;
    controller._absorbUnseenExtentDelta(
      after.scrollExtent - before.scrollExtent,
    );
  }
}
