import 'dart:math' as math;

import 'package:lotti/features/design_system/components/layout/detail_split_view.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/relationships/ui/widgets/person_cover.dart';
import 'package:lotti/widgets/layout/viewport_stable_animated_size.dart';
import 'package:material_ui/material_ui.dart';

/// The cover as the top of a phone's page: under the status bar, as wide as
/// the screen, folding to a toolbar as the page scrolls.
class PersonCoverSliver extends StatefulWidget {
  const new({
    required this.controller,
    required this.hasPicture,
    required this.cover,
    super.key,
  });

  final ViewportStableScrollController controller;

  /// Whether the person has a picture, whether or not its file is here yet:
  /// the cover keeps one height while it arrives.
  final bool hasPicture;
  final PersonCoverBuilder cover;

  @override
  State<PersonCoverSliver> createState() => _PersonCoverSliverState();
}

class _PersonCoverSliverState extends State<PersonCoverSliver> {
  double _identityHeight = 0;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final folded = topPadding + kToolbarHeight;
    final rest = PersonCover.restHeight(
      context,
      hasPicture: widget.hasPicture,
      identityHeight: _identityHeight,
      topPadding: topPadding,
    );
    return ViewportStableSliver(
      controller: widget.controller,
      child: _pinned(
        min: folded,
        max: rest,
        builder: (height) => widget.cover(
          PersonCoverExtent(
            height: height,
            rest: rest,
            folded: folded,
            topPadding: topPadding,
            identityHeight: _identityHeight,
            onIdentityHeight: (height) {
              if (mounted) setState(() => _identityHeight = height);
            },
          ),
        ),
      ),
    );
  }
}

/// A wide person page: one cover across the top, and under it the person's
/// column and their timeline, each scrolling on its own.
///
/// Whichever column is scrolled folds the cover first and its own content
/// after; on the way up its content comes back first and the cover opens
/// when it is at its top. The other column rides along with the cover and
/// keeps its place in what it shows.
///
/// Both columns run the full height behind the cover, starting with
/// a header sliver, which stands in for it: a pinned header of the cover's own
/// extents, so what is brought into view stops under the bar rather than
/// behind it. They end with a filler sliver, which lets a short column
/// ride along as far as the cover folds.
class PersonCoverSplit extends StatefulWidget {
  const new({
    required this.detailsController,
    required this.hasPicture,
    required this.cover,
    required this.details,
    required this.timeline,
    super.key,
  });

  /// The controller of the person's column.
  final ViewportStableScrollController detailsController;
  final bool hasPicture;
  final PersonCoverBuilder cover;
  final Widget Function(Widget headerSliver, Widget fillerSliver) details;
  final Widget Function(
    ScrollController controller,
    Widget headerSliver,
    Widget fillerSliver,
  )
  timeline;

  @override
  State<PersonCoverSplit> createState() => _PersonCoverSplitState();
}

class _PersonCoverSplitState extends State<PersonCoverSplit> {
  final _timelineController = ScrollController();

  /// How much of the cover has been folded away.
  final _fold = ValueNotifier<double>(0);

  /// How far the cover can fold.
  double _range = 0;
  double _identityHeight = 0;

  /// The other column is being taken along; its own move folds nothing.
  bool _takingAlong = false;

  @override
  void dispose() {
    _timelineController.dispose();
    _fold.dispose();
    super.dispose();
  }

  /// Follows [column]'s own scrolling with the cover and [other].
  ///
  /// By the notification's delta, not by where the column was last seen: a
  /// layout that grows out of sight above the reader corrects the offset
  /// without a word, and is no movement of theirs.
  Widget _follow(Widget column, {required ScrollController other}) =>
      NotificationListener<ScrollUpdateNotification>(
        onNotification: (update) {
          if (update.depth == 0 && update.metrics.axis == Axis.vertical) {
            _moved(
              by: update.scrollDelta ?? 0,
              now: update.metrics.pixels,
              other: other,
            );
          }
          return false;
        },
        child: column,
      );

  void _moved({
    required double by,
    required double now,
    required ScrollController other,
  }) {
    if (_takingAlong) return;
    final fold = _fold.value;
    // A column springing back from a pull past its top scrolls down without
    // hiding anything: only the way past zero folds.
    final down = math.max<double>(0, math.min(by, now));
    final folded = (by > 0 ? fold + down : math.min(fold, now)).clamp(
      0.0,
      _range,
    );
    if (folded == fold) return;
    _fold.value = folded;
    if (!other.hasClients) return;
    _takingAlong = true;
    other.jumpTo(
      (other.offset + folded - fold).clamp(0, other.position.maxScrollExtent),
    );
    _takingAlong = false;
  }

  /// Takes the cover's new range before the columns are laid out with it. A
  /// folded cover stays folded, and both columns keep what they show under
  /// it.
  void _setRange(double range) {
    if (range == _range) return;
    final fold = _fold.value;
    final wasFolded = _range > 0 && fold >= _range;
    _range = range;
    final folded = wasFolded ? range : math.min(fold, range);
    if (folded == fold) return;
    _fold.value = folded;
    for (final controller in [widget.detailsController, _timelineController]) {
      if (controller.hasClients) controller.position.correctBy(folded - fold);
    }
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.designTokens.spacing;
    final top = MediaQuery.paddingOf(context).top + spacing.step5;
    const folded = kToolbarHeight;
    final rest = PersonCover.restHeight(
      context,
      hasPicture: widget.hasPicture,
      identityHeight: _identityHeight,
      framed: true,
    );
    _setRange(rest - folded);
    final headerSliver = _pinned(
      min: top + folded,
      max: top + rest,
      builder: (_) => const SizedBox.expand(),
    );
    final fillerSliver = SliverLayoutBuilder(
      builder: (context, constraints) => SliverToBoxAdapter(
        child: SizedBox(
          height: math.max(
            0,
            constraints.viewportMainAxisExtent +
                rest -
                folded -
                constraints.precedingScrollExtent,
          ),
        ),
      ),
    );
    return Stack(
      children: [
        Positioned.fill(
          child: DetailSplitView(
            details: _follow(
              widget.details(headerSliver, fillerSliver),
              other: _timelineController,
            ),
            timeline: _follow(
              widget.timeline(_timelineController, headerSliver, fillerSliver),
              other: widget.detailsController,
            ),
          ),
        ),
        ValueListenableBuilder<double>(
          valueListenable: _fold,
          builder: (context, fold, _) {
            final height = math.max(folded, rest - fold);
            return Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: top + height,
              child: Stack(
                children: [
                  // The page itself around the cover's corners, so nothing
                  // that has scrolled up shows beside it.
                  Positioned.fill(
                    child: IgnorePointer(
                      child: ColoredBox(
                        color: context.designTokens.colors.background.level01,
                      ),
                    ),
                  ),
                  Positioned(
                    top: top,
                    left: spacing.step5,
                    right: spacing.step5,
                    height: height,
                    child: widget.cover(
                      PersonCoverExtent(
                        height: height,
                        rest: rest,
                        folded: folded,
                        topPadding: 0,
                        identityHeight: _identityHeight,
                        onIdentityHeight: (height) {
                          if (mounted) {
                            setState(() => _identityHeight = height);
                          }
                        },
                        framed: true,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

Widget _pinned({
  required double min,
  required double max,
  required Widget Function(double height) builder,
}) => SliverPersistentHeader(
  pinned: true,
  delegate: _PinnedDelegate(min: min, max: max, builder: builder),
);

class _PinnedDelegate extends SliverPersistentHeaderDelegate {
  const new({required this.min, required this.max, required this.builder});

  final double min;
  final double max;
  final Widget Function(double height) builder;

  @override
  double get minExtent => min;

  @override
  double get maxExtent => max;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => builder(math.max(min, max - shrinkOffset));

  /// Always: [builder] is a fresh closure on every build of its host.
  @override
  bool shouldRebuild(_PinnedDelegate oldDelegate) => true;
}
