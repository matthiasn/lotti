import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_flight.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_projection.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_photo.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// The face of a moment up close: a date or kind line, the title and one
/// cue line on dark glass, edged in the colour of the current it hangs on.
/// An event with a cover photo is the photo with its date: the title and the
/// summary follow on a tap.
///
/// Laid out at its width in design units; the card layer scales it with
/// distance, so the text stays crisp and upright.
class TunnelCard extends StatelessWidget {
  const new({
    required this.placed,
    required this.order,
    required this.whenLine,
    required this.onTap,
    required this.onQuiet,
    this.words = kAlwaysCompleteAnimation,
    this.loadPhoto = true,
    this.chosen = false,
    super.key,
  });

  final TunnelPlacedMoment placed;

  /// Whether the card is near enough for its photo to be worth decoding.
  final bool loadPhoto;

  /// Whether the keyboard has picked this card: it wears a ring.
  final bool chosen;

  /// Its place among the year's cards, newest first.
  final int order;

  /// The date of an event, or the kind and length of a finished project.
  final String whenLine;
  final VoidCallback onTap;

  /// Keeps the memory quiet, or lets it speak again. A screen reader does not
  /// offer it for one that cannot be marked.
  final VoidCallback onQuiet;

  /// How much of the words on a photo shows: none while travelling fast.
  final Animation<double> words;

  @override
  Widget build(BuildContext context) {
    // The scene is dark whatever the app theme, and so are its cards.
    const tokens = dsTokensDark;
    final moment = placed.moment;
    final photo = moment.photoPath;
    if (placed.isPoint) return _point(context, tokens);
    final radius = BorderRadius.circular(tokens.radii.m);
    final glass = Color.lerp(
      tokens.colors.background.level01,
      placed.color,
      moment.isSummary ? 0.2 : 0.1,
    )!;
    final face = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spacing.step4,
        vertical: tokens.spacing.step3,
      ),
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: tunnelCardTextScale,
        child: moment.checkIn == null
            ? _Words(
                moment: moment,
                whenLine: whenLine,
                color: placed.color,
                isWhole: photo == null,
              )
            : _Said(moment: moment, whenLine: whenLine, color: placed.color),
      ),
    );
    return Semantics(
      button: true,
      label: '${moment.title}, $whenLine',
      // Read in date order, wherever the cards float on screen.
      sortKey: OrdinalSortKey(order.toDouble()),
      selected: chosen,
      excludeSemantics: true,
      onTap: onTap,
      customSemanticsActions: moment.canMark
          ? {
              CustomSemanticsAction(
                label: context.messages.timeTunnelKeepQuiet,
              ): onQuiet,
            }
          : null,
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onQuiet,
        child: Container(
          width: placed.cardSize.width,
          height: photo == null ? null : placed.cardSize.height,
          clipBehavior: Clip.antiAlias,
          // Over the card, so neither edge nor ring moves any text.
          foregroundDecoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: chosen
                  ? tokens.colors.interactive.enabled
                  : placed.color.withValues(
                      // Words float; only what took place has an edge.
                      alpha: moment.checkIn == null ? 0.55 : 0,
                    ),
              width: chosen ? tokens.spacing.step1 : 1,
            ),
          ),
          decoration: BoxDecoration(
            color: glass.withValues(
              alpha: moment.checkIn == null ? 0.92 : 0.6,
            ),
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: placed.color.withValues(alpha: 0.28),
                blurRadius: 28,
              ),
            ],
          ),
          child: photo == null
              ? face
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    if (loadPhoto)
                      TunnelPhoto(
                        path: photo,
                        missing: Center(
                          child: Padding(
                            padding: EdgeInsets.all(tokens.spacing.step4),
                            child: Text(
                              moment.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: tokens.typography.styles.subtitle.subtitle2
                                  .copyWith(
                                    color: tokens.colors.text.highEmphasis,
                                  ),
                            ),
                          ),
                        ),
                      ),
                    FadeTransition(
                      opacity: words,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                TunnelSceneHues.space.withValues(alpha: 0),
                                TunnelSceneHues.space.withValues(alpha: 0.72),
                                TunnelSceneHues.space.withValues(alpha: 0.9),
                              ],
                              stops: const [0, 0.45, 1],
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.only(top: tokens.spacing.step5),
                            child: face,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  /// Nothing to see but the point of light the painter draws. A quiet memory
  /// says no more than that it is there; one without room for a card has its
  /// title for a screen reader.
  Widget _point(BuildContext context, DsTokens tokens) => Semantics(
    button: true,
    label:
        '${placed.moment.isHushed ? context.messages.timeTunnelQuietMemory : placed.moment.title}, '
        '$whenLine',
    sortKey: OrdinalSortKey(order.toDouble()),
    selected: chosen,
    excludeSemantics: true,
    onTap: onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: tunnelPointTarget,
        height: tunnelPointTarget,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: chosen
              ? Border.all(
                  color: tokens.colors.interactive.enabled,
                  width: tokens.spacing.step1,
                )
              : null,
        ),
      ),
    ),
  );
}

/// The most a card enlarges its words for the system text size: what a full
/// photo card still holds. In focus the whole card grows on top of that, and
/// the opened card follows the system size without a limit.
const double tunnelCardTextScale = 1.3;

/// The side of the space that takes a tap on a memory that is a point.
const double tunnelPointTarget = kMinInteractiveDimension;

class _Words extends StatelessWidget {
  const new({
    required this.moment,
    required this.whenLine,
    required this.color,
    required this.isWhole,
  });

  final TunnelMoment moment;
  final String whenLine;
  final Color color;

  /// Whether the title and the summary show too, and not only the date.
  final bool isWhole;

  @override
  Widget build(BuildContext context) {
    const tokens = dsTokensDark;
    final styles = tokens.typography.styles;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                whenLine,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: styles.others.caption.copyWith(
                  color: Color.lerp(
                    color,
                    tokens.colors.text.highEmphasis,
                    0.35,
                  ),
                ),
              ),
            ),
            if (moment.mark == TunnelMark.mattered)
              Container(
                width: tokens.spacing.step3,
                height: tokens.spacing.step3,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: tokens.colors.text.highEmphasis),
                ),
              ),
          ],
        ),
        if (isWhole) ...[
          SizedBox(height: tokens.spacing.step1),
          Text(
            moment.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style:
                (moment.isSummary
                        ? styles.subtitle.subtitle1
                        : styles.subtitle.subtitle2)
                    .copyWith(color: tokens.colors.text.highEmphasis),
          ),
          if (moment.cue.isNotEmpty) ...[
            SizedBox(height: tokens.spacing.step1),
            Text(
              moment.cue,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: styles.others.caption.copyWith(
                color: tokens.colors.text.mediumEmphasis,
              ),
            ),
          ],
        ],
      ],
    );
  }
}

/// The face of a check-in: what it is about, and the owner's best moment in
/// italics, or its short summary.
class _Said extends StatelessWidget {
  const new({
    required this.moment,
    required this.whenLine,
    required this.color,
  });

  final TunnelMoment moment;
  final String whenLine;
  final Color color;

  @override
  Widget build(BuildContext context) {
    const tokens = dsTokensDark;
    final styles = tokens.typography.styles;
    final quote = moment.checkIn?.quote;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          whenLine,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: styles.others.caption.copyWith(color: color),
        ),
        SizedBox(height: tokens.spacing.step1),
        Text(
          quote == null ? moment.title : '“$quote”',
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: styles.body.bodySmall.copyWith(
            color: tokens.colors.text.highEmphasis,
            fontStyle: quote == null ? null : FontStyle.italic,
          ),
        ),
      ],
    );
  }
}

/// Every card of the year, each drawn where its moment floats right now.
///
/// A [Flow] moves and scales the cards from [motion] without rebuilding
/// them: only the cards in view are painted, nearest last, and only those
/// take taps. Those of the years in sight are there, and stay in the semantics
/// tree, newest first, so a screen reader can walk them.
class TunnelCardLayer extends StatefulWidget {
  const new({
    required this.scene,
    required this.motion,
    required this.whenLineFor,
    required this.onOpen,
    required this.onQuiet,
    this.words = kAlwaysCompleteAnimation,
    this.chosenId,
    super.key,
  });

  /// The moment the keyboard has picked, if any.
  final String? chosenId;

  final TunnelScene scene;
  final TunnelMotionController motion;
  final String Function(TunnelMoment moment) whenLineFor;
  final ValueChanged<TunnelPlacedMoment> onOpen;
  final ValueChanged<TunnelPlacedMoment> onQuiet;

  /// How much of the words on the photos shows.
  final Animation<double> words;

  @override
  State<TunnelCardLayer> createState() => _TunnelCardLayerState();
}

class _TunnelCardLayerState extends State<TunnelCardLayer> {
  /// The memories that have a card here, as indexes into the scene's.
  late (int, int) _here;
  late List<TunnelPlacedMoment> _moments;

  /// The memories of the years in sight.
  (int, int) _around() {
    final moments = widget.scene.moments;
    final edges = widget.scene.yearEdges;
    final tau = widget.motion.tau;
    final (from, to) = widget.motion.inSight(moments);
    // The year the traveller is in, also where nothing of it is in sight.
    final near = from == to ? tau : math.min(tau, moments[from].tau);
    final far = from == to ? tau : math.max(tau, moments[to - 1].tau);
    return (
      tunnelMomentsBefore(moments, edges.lastWhere((it) => it <= near)),
      tunnelMomentsBefore(
        moments,
        edges.firstWhere((it) => it > far, orElse: () => double.infinity),
      ),
    );
  }

  void _lookAround() {
    _here = _around();
    _moments = widget.scene.moments.sublist(_here.$1, _here.$2);
  }

  /// Another year comes in sight long before one of its cards does.
  void _follow() {
    final (from, to) = _around();
    if (from >= _here.$1 && to <= _here.$2) return;
    setState(_lookAround);
  }

  @override
  void initState() {
    super.initState();
    _lookAround();
    widget.motion.addListener(_follow);
  }

  @override
  void didUpdateWidget(TunnelCardLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.motion != widget.motion) {
      oldWidget.motion.removeListener(_follow);
      widget.motion.addListener(_follow);
    }
    if (oldWidget.scene != widget.scene || oldWidget.motion != widget.motion) {
      _lookAround();
    }
  }

  @override
  void dispose() {
    widget.motion.removeListener(_follow);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TunnelCardLayer(
      :motion,
      :chosenId,
      :whenLineFor,
      :onOpen,
      :onQuiet,
      :words,
    ) = widget;
    return Flow(
      delegate: TunnelCardFlowDelegate(moments: _moments, motion: motion),
      children: [
        for (final (index, placed) in _moments.indexed)
          _NearCard(
            key: ValueKey(placed.moment.id),
            placed: placed,
            motion: motion,
            builder: (near) {
              final card = TunnelCard(
                placed: placed,
                order: _here.$1 + index,
                loadPhoto: near,
                chosen: placed.moment.id == chosenId,
                whenLine: whenLineFor(placed.moment),
                onTap: () => onOpen(placed),
                onQuiet: () => onQuiet(placed),
                words: words,
              );
              // What a flight stops at is read out where it comes to rest.
              return motion.track?[placed.moment.id] == null
                  ? card
                  : ExcludeSemantics(child: card);
            },
          ),
      ],
    );
  }
}

/// Rebuilds its card only when it comes near enough to need its photo, or
/// has gone far enough to let it go: a year of photos is never in memory at
/// once.
class _NearCard extends StatefulWidget {
  const new({
    required this.placed,
    required this.motion,
    required this.builder,
    super.key,
  });

  final TunnelPlacedMoment placed;
  final TunnelMotionController motion;
  final Widget Function(bool near) builder;

  @override
  State<_NearCard> createState() => _NearCardState();
}

class _NearCardState extends State<_NearCard> {
  late bool _near = _isNear();

  bool _isNear() {
    if (widget.placed.moment.photoPath == null) return false;
    final motion = widget.motion;
    if (motion.track case final track?) {
      final at = track[widget.placed.moment.id];
      if (at == null) return false;
      final ahead = (at.step - motion.step) * motion.heading;
      // Half a second before its card appears.
      final early = 1 + math.min(6, motion.pace / 2);
      return ahead > -tunnelFlightAhead && ahead < tunnelFlightAhead + early;
    }
    final r = widget.placed.depthIn(motion.depths) - motion.cameraZ;
    // Further ahead the faster it goes, so a photo is there in time.
    final early = math.min(tunnelFarDepth / 2, motion.speed);
    final back = motion.heading > 0;
    return r > -tunnelEyeDistance - (back ? 0 : early) &&
        r < tunnelFarDepth / 2 + (back ? early : 0);
  }

  void _check() {
    final near = _isNear();
    if (near != _near) setState(() => _near = near);
  }

  @override
  void initState() {
    super.initState();
    widget.motion.addListener(_check);
  }

  @override
  void didUpdateWidget(_NearCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.motion != widget.motion) {
      oldWidget.motion.removeListener(_check);
      widget.motion.addListener(_check);
    }
    _near = _isNear();
  }

  @override
  void dispose() {
    widget.motion.removeListener(_check);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_near);
}

class TunnelCardFlowDelegate extends FlowDelegate {
  new({required this.moments, required this.motion}) : super(repaint: motion);

  /// One for each child, newest first.
  final List<TunnelPlacedMoment> moments;
  final TunnelMotionController motion;

  @override
  Size getSize(BoxConstraints constraints) => constraints.biggest;

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) =>
      BoxConstraints.tightFor(
        width: moments[i].isPoint
            ? tunnelPointTarget
            : moments[i].cardSize.width,
      );

  @override
  void paintChildren(FlowPaintingContext context) {
    final (from, to) = motion.inSight(moments);
    final inSight = moments.sublist(from, to);
    final layout = motion.layoutOf(
      inSight,
      TunnelProjection(
        size: context.size,
        cameraZ: motion.cameraZ,
        sway: motion.sway,
      ),
    );
    for (final (i, placed) in inSight.indexed) {
      final index = from + i;
      final at = layout[placed.moment.id];
      if (!tunnelIsOpenPoint(placed, at)) continue;
      final size = context.getChildSize(index)!;
      final corner = at!.centre - size.center(Offset.zero);
      context.paintChild(
        index,
        transform: Matrix4.translationValues(corner.dx, corner.dy, 0),
      );
    }
    final visible =
        [
          for (final (i, placed) in inSight.indexed)
            if (layout[placed.moment.id] case final at? when tunnelIsCard(at))
              (index: from + i, at: at),
          // Far cards first, so the nearest lies on top and takes the tap. On a
          // track they come in the order of their dates.
        ]..sort(
          (a, b) => motion.track == null
              ? b.at.depth.compareTo(a.at.depth)
              : b.index.compareTo(a.index),
        );
    for (final (:index, :at) in visible) {
      final size = context.getChildSize(index)!;
      context.paintChild(
        index,
        opacity: at.opacity,
        transform: Matrix4.diagonal3Values(at.scale, at.scale, 1)
          ..setTranslationRaw(
            at.centre.dx - size.width * at.scale / 2,
            at.centre.dy - size.height * at.scale / 2,
            0,
          ),
      );
    }
  }

  @override
  bool shouldRepaint(TunnelCardFlowDelegate oldDelegate) =>
      oldDelegate.moments != moments || oldDelegate.motion != motion;

  @override
  bool shouldRelayout(TunnelCardFlowDelegate oldDelegate) =>
      oldDelegate.moments != moments;
}
