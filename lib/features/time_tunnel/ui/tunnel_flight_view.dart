import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flutter/semantics.dart';
import 'package:intl/intl.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_flight.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_rest.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_route.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_mini_map.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_post_actions.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_rail.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_rest_view.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_style.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_switch.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_trail.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Everything over the scene of a flight that is words or can be pressed: the
/// memory in focus with what lies around it, the month while flying, the rail
/// and the controls.
///
/// It lies in the scene's own gesture detector, so a drag can start on a card.
class TunnelFlightView extends StatefulWidget {
  const new({
    required this.scene,
    required this.motion,
    required this.onOpen,
    required this.onQuiet,
    required this.onStep,
    required this.onYear,
    required this.onPlaces,
    required this.onOptions,
    required this.onWiden,
    this.onMonths,
    this.onClose,
    this.narrowed,
    this.showsHours = false,
    this.chosenId,
    this.postAction,
    super.key,
  });

  final TunnelScene scene;
  final TunnelMotionController motion;
  final ValueChanged<TunnelPlacedMoment> onOpen;
  final ValueChanged<TunnelPlacedMoment> onQuiet;

  /// What the memory in focus can become. Null for all but a post.
  final TunnelPostAction? Function(TunnelMoment moment)? postAction;

  /// Goes to the next older memory for 1, to the next newer one for -1.
  final ValueChanged<int> onStep;
  final ValueChanged<int> onYear;

  /// Opens the list of years and of what to fly through.
  final VoidCallback onPlaces;
  final VoidCallback onOptions;

  /// Widens the tunnel by one step.
  final VoidCallback onWiden;

  /// Goes to the pages of the months.
  final VoidCallback? onMonths;
  final VoidCallback? onClose;
  final TunnelNarrowed? narrowed;
  final bool showsHours;

  /// The card the keyboard has picked.
  final String? chosenId;

  @override
  State<TunnelFlightView> createState() => _TunnelFlightViewState();
}

class _TunnelFlightViewState extends State<TunnelFlightView> {
  late Map<String, TunnelPlacedMoment> _byId = _placed();

  /// Null while no place is known, and then there is no map.
  late TunnelRoute? _route = _routed();
  double _mapAspect = 1;

  /// The memory in focus, and whether it is seen at rest.
  String? _focusId;
  bool _rests = false;

  /// The last memory that came up close, whose title shows on the way, and the
  /// month it is passed in.
  String? _passedId;
  (int, int) _month = (0, 0);

  Map<String, TunnelPlacedMoment> _placed() => {
    for (final placed in widget.scene.moments) placed.moment.id: placed,
  };

  TunnelRoute? _routed() => TunnelRoute.through(
    widget.scene.moments,
    widget.motion.track,
    aspect: _mapAspect,
  );

  @override
  void initState() {
    super.initState();
    _look();
    widget.motion.addListener(_follow);
  }

  @override
  void didUpdateWidget(TunnelFlightView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scene != widget.scene) {
      _byId = _placed();
      _route = _routed();
    }
    _look();
  }

  @override
  void dispose() {
    widget.motion
      ..rest = null
      ..removeListener(_follow);
    super.dispose();
  }

  void _follow() {
    if (_look()) setState(() {});
  }

  /// Takes in where the flight is. Returns whether that shows.
  bool _look() {
    final motion = widget.motion;
    final before = (_focusId, _rests, _passedId, _month);
    final focused = motion.focused;
    _focusId = focused?.id;
    _rests = tunnelRestShown(motion.away) > 0.01;
    if (focused == null) {
      _passedId = null;
    } else if (motion.closenessOf(focused) > 0.5) {
      _passedId = focused.id;
    }
    final day = widget.scene.year.dayAt(motion.tau);
    _month = (day.year, day.month);
    return before != (_focusId, _rests, _passedId, _month);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => _build(context, constraints.biggest),
  );

  Widget _build(BuildContext context, Size size) {
    const tokens = dsTokensDark;
    final spacing = tokens.spacing;
    final TunnelFlightView(:scene, :motion) = widget;
    final inset = MediaQuery.paddingOf(context);
    final placed = _byId[_focusId];
    final isWide = size.width >= tunnelWideRest;
    final footer = spacing.step9 + spacing.step3 + tunnelRailHeight(context);
    final bottom = inset.bottom + spacing.step3;
    final gap = isWide ? spacing.step6 : spacing.step5;
    var free = Rect.fromLTRB(
      0,
      inset.top + spacing.step10 + spacing.step4,
      size.width,
      size.height - bottom - footer - spacing.step5,
    );
    final mapPlace = _route == null ? null : tunnelMapPlace(free, size);
    final aspect = (mapPlace?.size ?? tunnelMapStamp).aspectRatio;
    if (_mapAspect != aspect) {
      _mapAspect = aspect;
      _route = _routed();
    }
    if (mapPlace != null) {
      free = Rect.fromLTRB(
        free.left,
        free.top,
        isWide ? mapPlace.left : free.right,
        isWide ? free.bottom : mapPlace.top - gap,
      );
    }
    TunnelRestWords? words;
    TunnelRestLayout? layout;
    if (placed != null) {
      final rows = tunnelRowHeights(context);
      final said = words = TunnelRestWords(
        context,
        scene,
        placed,
        action: widget.postAction?.call(placed.moment),
      );
      layout = TunnelRestLayout(
        space: (
          free: free,
          edge: spacing.step6,
          gap: gap,
          between: spacing.step4,
          leastRow: rows.least,
          fullRow: rows.full,
        ),
        hasPhoto: placed.moment.photoPath != null,
        wordsHeight: (width) => said.heightAt(context, width),
      );
    }
    motion.rest = _slots(layout);
    TunnelMiniMap? mapOf(Size size) => switch (_route) {
      final route? => TunnelMiniMap(
        route: route,
        motion: motion,
        size: size,
      ),
      _ => null,
    };
    // Large text begins higher, so that the month and two lines have room.
    final line = tokens.typography.lineHeight;
    final wordsTop = math.min(
      tunnelFlightWordsTop(size),
      free.bottom -
          MediaQuery.textScalerOf(context).scale(
            line.heading1 + 2 * line.bodyMedium,
          ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      // Before the points of light, which lie below it.
      sortKey: const OrdinalSortKey(0),
      child: Stack(
        children: [
          // A photo that passes is as bright as it likes.
          TunnelShade(top: true, height: inset.top + spacing.step12),
          Positioned(
            left: 0,
            right: 0,
            top: wordsTop - spacing.step11,
            bottom: 0,
            child: const IgnorePointer(child: _Shade()),
          ),
          _away(
            context,
            Rect.fromLTRB(
              isWide ? spacing.step13 : spacing.step6,
              wordsTop,
              isWide ? spacing.step13 : spacing.step6,
              size.height - free.bottom,
            ),
          ),
          if (layout != null && _rests)
            Positioned.fill(
              // It goes and comes. Without a key what follows it would start
              // over then, and the map in the middle of its flight.
              key: const ValueKey('timeTunnelRest'),
              child: _Faded(
                motion: motion,
                shown: tunnelRestShown,
                child: _rest(context, placed!, words!, layout),
              ),
            ),
          if (mapPlace != null)
            Positioned.fromRect(rect: mapPlace, child: mapOf(mapPlace.size)!),
          Positioned(
            left: spacing.step5,
            right: spacing.step5,
            bottom: bottom,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _widestFooter),
                child: _Ordered(
                  order: _controlsFrom,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: spacing.step3,
                    children: [
                      _Controls(
                        scene: scene,
                        motion: motion,
                        year: _month.$1,
                        narrowed: widget.narrowed,
                        onStep: widget.onStep,
                        onYear: widget.onYear,
                        onPlaces: widget.onPlaces,
                        onWiden: widget.onWiden,
                      ),
                      TunnelRail(
                        scene: scene,
                        motion: motion,
                        showsHours: widget.showsHours,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: inset.top + spacing.step3,
            left: spacing.step2,
            right: spacing.step2,
            child: _Ordered(
              order: _controlsFrom + 1,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.onClose case final onClose?)
                    IconButton(
                      icon: const Icon(LottiIcons.close),
                      color: tokens.colors.text.highEmphasis,
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).closeButtonTooltip,
                      onPressed: onClose,
                    )
                  else
                    const SizedBox(width: kMinInteractiveDimension),
                  Expanded(
                    child: Center(
                      child: switch (widget.onMonths) {
                        null => null,
                        final onMonths => TunnelSwitch(
                          isMonths: false,
                          onSwitch: onMonths,
                        ),
                      },
                    ),
                  ),
                  if (mapPlace == null) ?mapOf(tunnelMapStamp),
                  IconButton(
                    key: const ValueKey('timeTunnelOptions'),
                    icon: const Icon(LottiIcons.tune),
                    color: tokens.colors.text.highEmphasis,
                    tooltip: context.messages.timeTunnelViewOptions,
                    onPressed: widget.onOptions,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static const double _widestFooter = 880;

  /// A screen reader finds the controls after all cards.
  static const double _controlsFrom = 100;

  /// Where the memory in focus comes to rest, so that the flight ends there.
  static TunnelRestSlots? _slots(TunnelRestLayout? layout) {
    if (layout == null) return null;
    final TunnelRestLayout(:card, :photo) = layout;
    final words = (
      centre: card.center,
      width: math.min(card.width, card.height),
    );
    if (photo == null) return (photo: words, words: words);
    final shape = tunnelPhotoCardSize.aspectRatio;
    return (
      photo: (
        centre: layout.isWide
            ? photo.center
            : Offset(photo.center.dx, photo.top + photo.width / shape / 2),
        // Beside the words it has no card below it to go on behind.
        width: layout.isWide
            ? math.min(photo.width, photo.height * shape)
            : photo.width,
      ),
      words: words,
    );
  }

  /// The month, and the title of the memory passing by.
  Widget _away(BuildContext context, Rect edges) {
    const tokens = dsTokensDark;
    final styles = tokens.typography.styles;
    final locale = Localizations.localeOf(context).toString();
    final (year, month) = _month;
    final isThisYear = year == widget.scene.year.now.year;
    final title = _byId[_passedId]?.moment.title;
    final color = tokens.colors.text.highEmphasis;
    return Positioned(
      left: edges.left,
      right: edges.right,
      top: edges.top,
      bottom: edges.bottom,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: _Faded(
            motion: widget.motion,
            // Without a memory to rest on there is nothing else that tells when.
            shown: widget.motion.track == null ? (_) => 1 : tunnelFlightShown,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: tokens.spacing.step2,
              children: [
                Text(
                  (isThisYear
                          ? DateFormat.MMMM(locale)
                          : DateFormat.yMMMM(locale))
                      .format(DateTime(year, month)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: styles.heading.heading1.copyWith(color: color),
                ),
                if (title != null)
                  Flexible(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: styles.body.bodyMedium.copyWith(
                        color: color,
                        fontWeight: tokens.typography.weight.semiBold,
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

  Widget _rest(
    BuildContext context,
    TunnelPlacedMoment placed,
    TunnelRestWords words,
    TunnelRestLayout layout,
  ) {
    final TunnelFlightView(:scene, :motion) = widget;
    final steps = motion.track!.steps;
    final at = motion.track!.nearestIndex(motion.step);
    final year = placed.moment.at.year;
    final times = tunnelWeekTimesOf(scene, placed);
    final firstEntry =
        widget.narrowed == null &&
            at == steps.length - 1 &&
            !scene.year.hasOlder
        ? scene.year.firstEntry
        : null;

    Widget spot(Rect rect, double order, Widget child) => Positioned.fromRect(
      rect: rect,
      child: _Ordered(order: order, child: child),
    );
    Widget? beside(Rect rect, int index, double order) {
      final it = index < 0 || index >= steps.length
          ? null
          : _byId[steps[index].id];
      if (it == null) return null;
      return spot(
        rect,
        order,
        TunnelNeighbourCard(
          placed: it,
          isBefore: index > at,
          showsYear: it.moment.at.year != year,
          height: rect.height,
          onTap: () => motion.flyTo(it.moment.id),
        ),
      );
    }

    return Stack(
      children: [
        spot(
          layout.card,
          0,
          TunnelRestCard(
            key: ValueKey(placed.moment.id),
            words: words,
            layout: layout,
            chosen: placed.moment.id == widget.chosenId,
            onOpen: () => widget.onOpen(placed),
            onQuiet: () => widget.onQuiet(placed),
          ),
        ),
        // In the order of their dates: the oldest first.
        if (firstEntry != null && layout.before.isNotEmpty)
          spot(
            layout.before.first.expandToInclude(layout.before.last),
            1,
            TunnelBeginsCard(
              // What was said first can be about a day before.
              day: [firstEntry, placed.moment.at].min,
              onHome: () => motion.flyTo(steps.first.id),
            ),
          )
        else
          for (final (i, rect) in layout.before.indexed)
            ?beside(rect, at + 1 + i, 10.0 - i),
        for (final (i, rect) in layout.after.indexed)
          ?beside(rect, at - 1 - i, 11.0 + i),
        if (layout.week case final rect? when scene.year.daySeconds.isNotEmpty)
          spot(rect, 20, TunnelWeekCard(times: times, height: rect.height)),
      ],
    );
  }
}

/// Its place in what a screen reader reads out.
class _Ordered extends StatelessWidget {
  const new({required this.order, required this.child});

  final double order;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    sortKey: OrdinalSortKey(order),
    child: child,
  );
}

/// Shows as much of [child] as [shown] says for how far the flight is under
/// way. What is mostly gone cannot be pressed.
class _Faded extends StatelessWidget {
  const new({required this.motion, required this.shown, required this.child});

  final TunnelMotionController motion;
  final double Function(double away) shown;
  final Widget child;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: motion,
    builder: (context, child) {
      final opacity = shown(motion.away);
      return IgnorePointer(
        ignoring: opacity < 0.5,
        child: Opacity(opacity: opacity, child: child),
      );
    },
    child: child,
  );
}

/// Dark below the month, so that words can be read over the moving light.
class _Shade extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [
          TunnelSceneHues.space.withValues(alpha: 0.96),
          TunnelSceneHues.space.withValues(alpha: 0.86),
          TunnelSceneHues.space.withValues(alpha: 0),
        ],
        stops: const [0, 0.75, 1],
      ),
    ),
  );
}

/// The way to the next older and newer memory, to the years beside this one,
/// and in the middle what is flown through.
class _Controls extends StatelessWidget {
  const new({
    required this.scene,
    required this.motion,
    required this.year,
    required this.narrowed,
    required this.onStep,
    required this.onYear,
    required this.onPlaces,
    required this.onWiden,
  });

  final TunnelScene scene;
  final TunnelMotionController motion;
  final int year;
  final TunnelNarrowed? narrowed;
  final ValueChanged<int> onStep;
  final ValueChanged<int> onYear;
  final VoidCallback onPlaces;
  final VoidCallback onWiden;

  @override
  Widget build(BuildContext context) {
    const tokens = dsTokensDark;
    final format = DateFormat.y(Localizations.localeOf(context).toString());
    String name(int year) => format.format(DateTime(year));
    final years = scene.year.lifeYears;
    final older = years.where((it) => it < year).firstOrNull;
    final newer = years.where((it) => it > year).lastOrNull;
    final quiet = tokens.typography.styles.body.bodySmall.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    Widget step(int count, IconData icon, String label) => ListenableBuilder(
      listenable: motion,
      builder: (context, _) {
        final track = motion.track;
        final at = track?.nearestIndex(motion.step) ?? 0;
        final canGo =
            track != null &&
            (count < 0
                ? at > 0
                : at < track.steps.length - 1 || scene.year.hasOlder);
        return IconButton(
          icon: Icon(icon),
          color: tokens.colors.text.highEmphasis,
          disabledColor: tokens.colors.text.lowEmphasis,
          tooltip: label,
          onPressed: canGo ? () => onStep(count) : null,
        );
      },
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final besideYear = math.max(
          kMinInteractiveDimension,
          MediaQuery.textScalerOf(context).scale(tokens.spacing.step10),
        );
        // The way to a year is also in the list, so it gives way to large text.
        final showsYears =
            narrowed == null &&
            years.length > 1 &&
            constraints.maxWidth >=
                4 * besideYear + 2 * kMinInteractiveDimension;
        Widget beside(int? year) => SizedBox(
          width: besideYear,
          height: kMinInteractiveDimension,
          child: year == null
              ? null
              : Semantics(
                  button: true,
                  label: context.messages.timeTunnelGoToYear(name(year)),
                  excludeSemantics: true,
                  onTap: () => onYear(year),
                  child: InkWell(
                    onTap: () => onYear(year),
                    borderRadius: BorderRadius.circular(tokens.radii.s),
                    child: Center(child: Text(name(year), style: quiet)),
                  ),
                ),
        );
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            step(
              1,
              LottiIcons.chevronLeft,
              context.messages.timeTunnelOlderMemory,
            ),
            if (showsYears) beside(older),
            Flexible(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: DesignSystemChip(
                      key: const ValueKey('timeTunnelPlaces'),
                      label: narrowed?.name ?? name(year),
                      semanticsLabel: context.messages.timeTunnelChooseSpan(
                        narrowed?.name ?? name(year),
                      ),
                      leadingIcon: narrowed?.icon,
                      trailing: ExcludeSemantics(
                        child: Icon(
                          LottiIcons.chevronUp,
                          size: IconSizes.xs,
                          color: tokens.colors.text.highEmphasis,
                        ),
                      ),
                      outlined: true,
                      size: DesignSystemChipSize.touch,
                      onPressed: onPlaces,
                    ),
                  ),
                  if (narrowed case final narrowed?)
                    IconButton(
                      key: const ValueKey('timeTunnelWiden'),
                      icon: const Icon(LottiIcons.close, size: IconSizes.m),
                      color: tokens.colors.text.highEmphasis,
                      tooltip: narrowed.widen,
                      onPressed: onWiden,
                    ),
                ],
              ),
            ),
            if (showsYears) beside(newer),
            step(
              -1,
              LottiIcons.chevronRight,
              context.messages.timeTunnelNewerMemory,
            ),
          ],
        );
      },
    );
  }
}
