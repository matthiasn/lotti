import 'package:flutter/semantics.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_projection.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';
import 'package:material_ui/material_ui.dart';

/// The face of a moment up close: a date or kind line, the title and one
/// cue line. A sheet of light paper in the dark, edged in the colour of the
/// current it hangs on.
///
/// Laid out at its width in design units; the card layer scales it with
/// distance, so the text stays crisp and upright.
class TunnelCard extends StatelessWidget {
  const new({
    required this.placed,
    required this.order,
    required this.whenLine,
    required this.onTap,
    this.chosen = false,
    super.key,
  });

  final TunnelPlacedMoment placed;

  /// Whether the keyboard has picked this card: it wears a ring.
  final bool chosen;

  /// Its place among the year's cards, newest first.
  final int order;

  /// The date of an event, or the kind and length of a finished project.
  final String whenLine;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Paper is the light theme's surface, whatever the app theme: the card
    // is the one lit thing you read.
    const paper = dsTokensLight;
    final moment = placed.moment;
    final styles = paper.typography.styles;
    final edge = moment.isSummary
        ? paper.spacing.step3 - paper.spacing.step1
        : paper.spacing.step2;
    final radius = Radius.circular(paper.radii.s);
    return Semantics(
      button: true,
      label: '${moment.title}, $whenLine',
      // Read in date order, wherever the cards float on screen.
      sortKey: OrdinalSortKey(order.toDouble()),
      selected: chosen,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: placed.cardWidth,
          // Over the card, so the ring moves no text.
          foregroundDecoration: chosen
              ? BoxDecoration(
                  border: Border.all(
                    color: paper.colors.interactive.enabled,
                    width: paper.spacing.step1,
                  ),
                  borderRadius: BorderRadius.all(radius),
                )
              : null,
          decoration: BoxDecoration(
            color: placed.color,
            borderRadius: BorderRadius.all(radius),
            boxShadow: [
              BoxShadow(
                color: placed.color.withValues(alpha: 0.5),
                blurRadius: 34,
              ),
              BoxShadow(
                color: TunnelSceneHues.space.withValues(alpha: 0.45),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          // The edge in the current's colour: on the left of an event, a
          // wider band across the top of a summary.
          padding: moment.isSummary
              ? EdgeInsets.only(top: edge)
              : EdgeInsets.only(left: edge),
          child: Container(
            decoration: BoxDecoration(
              color: paper.colors.background.level01,
              borderRadius: moment.isSummary
                  ? BorderRadius.vertical(bottom: radius)
                  : BorderRadius.horizontal(right: radius),
            ),
            padding: EdgeInsets.symmetric(
              horizontal: paper.spacing.step4,
              vertical: paper.spacing.step3,
            ),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      whenLine,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: styles.others.caption.copyWith(
                        color: paper.colors.text.mediumEmphasis,
                      ),
                    ),
                    SizedBox(height: paper.spacing.step1),
                    Text(
                      moment.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style:
                          (moment.isSummary
                                  ? styles.subtitle.subtitle1
                                  : styles.subtitle.subtitle2)
                              .copyWith(color: paper.colors.text.highEmphasis),
                    ),
                    if (moment.cue.isNotEmpty) ...[
                      SizedBox(height: paper.spacing.step1),
                      Text(
                        moment.cue,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: styles.others.caption.copyWith(
                          color: paper.colors.text.highEmphasis,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
                if (moment.mark == TunnelMark.mattered)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      width: paper.spacing.step3,
                      height: paper.spacing.step3,
                      decoration: BoxDecoration(
                        color: placed.color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: paper.colors.text.highEmphasis,
                          width: paper.spacing.step1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Every card of the year, each drawn where its moment floats right now.
///
/// A [Flow] moves and scales the cards from [motion] without rebuilding
/// them: only the cards in view are painted, nearest last, and only those
/// take taps. All of them stay in the semantics tree, newest first, so a
/// screen reader can walk the year.
class TunnelCardLayer extends StatelessWidget {
  const new({
    required this.scene,
    required this.motion,
    required this.whenLineFor,
    required this.onOpen,
    this.chosenId,
    super.key,
  });

  /// The moment the keyboard has picked, if any.
  final String? chosenId;

  final TunnelScene scene;
  final TunnelMotionController motion;
  final String Function(TunnelMoment moment) whenLineFor;
  final ValueChanged<TunnelPlacedMoment> onOpen;

  @override
  Widget build(BuildContext context) {
    return Flow(
      delegate: TunnelCardFlowDelegate(scene: scene, motion: motion),
      children: [
        for (final (order, placed) in scene.moments.indexed)
          TunnelCard(
            key: ValueKey(placed.moment.id),
            placed: placed,
            order: order,
            chosen: placed.moment.id == chosenId,
            whenLine: whenLineFor(placed.moment),
            onTap: () => onOpen(placed),
          ),
      ],
    );
  }
}

class TunnelCardFlowDelegate extends FlowDelegate {
  new({required this.scene, required this.motion}) : super(repaint: motion);

  final TunnelScene scene;
  final TunnelMotionController motion;

  @override
  Size getSize(BoxConstraints constraints) => constraints.biggest;

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) =>
      BoxConstraints.tightFor(width: scene.moments[i].cardWidth);

  @override
  void paintChildren(FlowPaintingContext context) {
    final depths = motion.depths;
    final projection = TunnelProjection(
      size: context.size,
      cameraZ: depths.zOf(motion.tau),
    );
    final visible =
        <
          ({
            int index,
            Offset centre,
            double scale,
            double opacity,
            double depth,
          })
        >[];
    for (var i = 0; i < scene.moments.length; i++) {
      final placement = tunnelCardPlacement(
        scene.moments[i],
        projection,
        depths,
      );
      if (placement == null) continue;
      visible.add((
        index: i,
        centre: placement.centre,
        scale: placement.scale,
        opacity: placement.opacity,
        depth: placement.depth,
      ));
    }
    // Far cards first, so the nearest lies on top and takes the tap.
    visible.sort((a, b) => b.depth.compareTo(a.depth));
    for (final card in visible) {
      final size = context.getChildSize(card.index)!;
      context.paintChild(
        card.index,
        opacity: card.opacity,
        transform: Matrix4.diagonal3Values(card.scale, card.scale, 1)
          ..setTranslationRaw(
            card.centre.dx - size.width * card.scale / 2,
            card.centre.dy - size.height * card.scale / 2,
            0,
          ),
      );
    }
  }

  @override
  bool shouldRepaint(TunnelCardFlowDelegate oldDelegate) =>
      oldDelegate.scene != scene || oldDelegate.motion != motion;

  @override
  bool shouldRelayout(TunnelCardFlowDelegate oldDelegate) =>
      oldDelegate.scene != scene;
}
