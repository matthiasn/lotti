import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/features/design_system/components/buttons/ds_segmented_toggle.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_projection.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_year_controller.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_cards.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_controls.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_light_painter.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_opened_card.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_style.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// The time tunnel: drift back through the last year. Projects, trips and
/// people flow past as currents of light, moments open into cards, and time
/// runs at the pace of memory.
///
/// A stack of three layers: a painter for everything made of light, real
/// widgets for the cards, and the controls on top. The scene is dark
/// whatever the app theme, and phone-shaped: on a wide window it stays an
/// upright column in the middle.
class TimeTunnelPage extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<TimeTunnelPage> createState() => _TimeTunnelPageState();
}

class _TimeTunnelPageState extends ConsumerState<TimeTunnelPage>
    with SingleTickerProviderStateMixin {
  late final TunnelMotionController _motion = TunnelMotionController(
    vsync: this,
  );
  final FocusNode _focus = FocusNode(debugLabel: 'timeTunnel');
  final TunnelStyle _style = TunnelStyle.fromTokens(dsTokensDark);
  TunnelScene? _scene;

  /// The card the left and right keys picked; Enter opens it.
  String? _chosenId;
  TunnelLabels? _labels;
  Object? _labelsKey;

  /// A window wider than this is pillarboxed to [_stageAspect].
  static const double _widestFullBleedAspect = 0.62;
  static const double _stageAspect = 9 / 18.5;

  @override
  void initState() {
    super.initState();
    ref.listenManual(tunnelYearControllerProvider, (_, next) {
      final year = next.value;
      if (year == null || identical(year, _scene?.year)) return;
      // The scene stays up while a newer year loads or one fails; a new
      // year replaces it in place and its depths ease over.
      setState(() {
        _scene = TunnelScene(year, freeMomentColor: _style.light);
      });
      _motion.setWeeks(year.weeks);
    }, fireImmediately: true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motion.setReduceMotion(
      value: MediaQuery.maybeDisableAnimationsOf(context) ?? false,
    );
  }

  @override
  void dispose() {
    _labels?.dispose();
    _focus.dispose();
    _motion.dispose();
    super.dispose();
  }

  TunnelLabels _labelsFor(BuildContext context, TunnelScene scene) {
    final locale = Localizations.localeOf(context).toString();
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final key = (scene, locale, scaler, direction);
    final current = _labels;
    if (current != null && key == _labelsKey) return current;
    final previous = current;
    // The old painters may still be read by this frame's painter.
    WidgetsBinding.instance.addPostFrameCallback((_) => previous?.dispose());
    _labelsKey = key;
    return _labels = TunnelLabels(
      scene: scene,
      style: _style,
      formatMonth: (month) => month.month == 1
          ? DateFormat.yMMM(locale).format(month)
          : DateFormat.MMM(locale).format(month),
      formatStripMonth: DateFormat.MMM(locale).format,
      textScaler: scaler,
      textDirection: direction,
    );
  }

  String _whenLine(BuildContext context, TunnelMoment moment) {
    final span = moment.span;
    if (!moment.isSummary || span == null) {
      return DateFormat.MMMd(
        Localizations.localeOf(context).toString(),
      ).format(moment.at);
    }
    final messages = context.messages;
    final trip = moment.summaryKind == TunnelCurrentKind.trip;
    final days = span.inDays < 1 ? 1 : span.inDays;
    if (days < 14) {
      return trip
          ? messages.timeTunnelSummaryTripDays(days)
          : messages.timeTunnelSummaryProjectDays(days);
    }
    final weeks = (days / 7).round();
    return trip
        ? messages.timeTunnelSummaryTripWeeks(weeks)
        : messages.timeTunnelSummaryProjectWeeks(weeks);
  }

  void _open(TunnelPlacedMoment placed) {
    final moment = placed.moment;
    final when = moment.isSummary
        ? _whenLine(context, moment)
        : DateFormat.yMMMMd(
            Localizations.localeOf(context).toString(),
          ).format(moment.at);
    final current = placed.current;
    showTunnelOpenedCard(
      context,
      placed: placed,
      kindLine: current == null || moment.isSummary
          ? when
          : '${current.name} · $when',
      onMark: (mark) => ref
          .read(tunnelYearControllerProvider.notifier)
          .setMark(moment.id, mark),
    );
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final opens =
        key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.space;
    final older = key == LogicalKeyboardKey.arrowLeft;
    if (opens || older || key == LogicalKeyboardKey.arrowRight) {
      // Up and down travel and bring cards to the front. Left and right pick
      // among the cards drawn, so two at the same depth can both be reached;
      // Enter and Space open the pick, or the card in front.
      final scene = _scene;
      final size = node.context?.size;
      if (scene == null || size == null) return KeyEventResult.ignored;
      final projection = TunnelProjection(
        size: size,
        cameraZ: _motion.cameraZ,
      );
      final drawn = tunnelDrawnCards(
        scene.moments,
        projection,
        _motion.depths,
      );
      if (drawn.isEmpty) return KeyEventResult.ignored;
      final picked = drawn.indexWhere((p) => p.moment.id == _chosenId);
      final at = picked >= 0
          ? picked
          : drawn.indexOf(
              tunnelFrontCard(drawn, projection, _motion.depths)!,
            );
      if (opens) {
        if (event is! KeyRepeatEvent) _open(drawn[at]);
      } else {
        // The first press shows where the pick is: on the card in front.
        // The cards run newest first.
        final next = picked < 0
            ? at
            : (at + (older ? 1 : -1)).clamp(0, drawn.length - 1);
        setState(() => _chosenId = drawn[next].moment.id);
      }
      return KeyEventResult.handled;
    }
    final steps = switch (key) {
      LogicalKeyboardKey.arrowUp => 1,
      LogicalKeyboardKey.arrowDown => -1,
      LogicalKeyboardKey.pageUp => 4,
      LogicalKeyboardKey.pageDown => -4,
      _ => 0,
    };
    if (steps == 0) return KeyEventResult.ignored;
    _motion.travel(steps * TunnelMotionController.depthPerKey);
    return KeyEventResult.handled;
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    _motion.travel(
      event.scrollDelta.dy * TunnelMotionController.depthPerScrollPixel,
    );
  }

  @override
  Widget build(BuildContext context) {
    final year = ref.watch(tunnelYearControllerProvider);
    final scene = _scene;
    return Theme(
      data: DesignSystemTheme.dark(),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          label: context.messages.timeTunnelTitle,
          child: Scaffold(
            backgroundColor: TunnelSceneHues.space,
            body: LayoutBuilder(
              builder: (context, constraints) {
                final wide =
                    constraints.maxWidth / constraints.maxHeight >
                    _widestFullBleedAspect;
                final stage = Builder(
                  builder: (context) => scene == null
                      ? _TunnelPlaceholder(failed: year.hasError)
                      : _stage(context, scene, fadeSides: wide),
                );
                return wide
                    ? Center(
                        child: AspectRatio(
                          aspectRatio: _stageAspect,
                          child: ClipRect(child: stage),
                        ),
                      )
                    : stage;
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _stage(
    BuildContext context,
    TunnelScene scene, {
    required bool fadeSides,
  }) {
    final tokens = context.designTokens;
    final labels = _labelsFor(context, scene);
    final inset = MediaQuery.paddingOf(context);
    final edge = tokens.spacing.step5;
    return Focus(
      focusNode: _focus,
      autofocus: true,
      onKeyEvent: _onKey,
      child: Listener(
        onPointerSignal: _onPointerSignal,
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onVerticalDragStart: (_) => _motion.dragStart(),
                onVerticalDragUpdate: (details) =>
                    _motion.dragBy(details.delta.dy),
                onVerticalDragEnd: (details) =>
                    _motion.dragEnd(details.velocity.pixelsPerSecond.dy),
                onVerticalDragCancel: () => _motion.dragEnd(0),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: ExcludeSemantics(
                          child: CustomPaint(
                            painter: TunnelLightPainter(
                              scene: scene,
                              motion: _motion,
                              style: _style,
                              labels: labels,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: TunnelCardLayer(
                        scene: scene,
                        motion: _motion,
                        whenLineFor: (moment) => _whenLine(context, moment),
                        onOpen: _open,
                        chosenId: _chosenId,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // As a column in a wide window, the light and the cards fade
            // out at the sides instead of ending on an edge.
            if (fadeSides)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          TunnelSceneHues.space,
                          TunnelSceneHues.space.withValues(alpha: 0),
                          TunnelSceneHues.space.withValues(alpha: 0),
                          TunnelSceneHues.space,
                        ],
                        stops: const [0, 0.14, 0.86, 1],
                      ),
                    ),
                  ),
                ),
              ),
            // The controls sit over soft dark gradients, which let drags
            // through to the scene.
            _shade(top: true, height: inset.top + tokens.spacing.step12),
            _shade(top: false, height: inset.bottom + tokens.spacing.step13),
            if (scene.isEmpty)
              Positioned.fill(
                child: IgnorePointer(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(tokens.spacing.step7),
                      child: Text(
                        context.messages.timeTunnelEmpty,
                        textAlign: TextAlign.center,
                        style: tokens.typography.styles.body.bodyMedium
                            .copyWith(
                              color: tokens.colors.text.mediumEmphasis,
                            ),
                      ),
                    ),
                  ),
                ),
              ),
            Positioned(
              top: inset.top + tokens.spacing.step3,
              left: tokens.spacing.step2,
              right: edge,
              // The switch sits beside the readout, and under it when the
              // text is too large for both to fit on one line.
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                runSpacing: tokens.spacing.step2,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconButton(
                        icon: const Icon(LottiIcons.close),
                        color: tokens.colors.text.mediumEmphasis,
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).closeButtonTooltip,
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      Flexible(
                        child: Padding(
                          padding: EdgeInsets.only(top: tokens.spacing.step2),
                          child: TunnelReadout(scene: scene, motion: _motion),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: EdgeInsets.only(
                      top: tokens.spacing.step2,
                      left: tokens.spacing.step3,
                    ),
                    // Scaled down sooner than cut off, at the largest text.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: ListenableBuilder(
                        listenable: _motion,
                        builder: (context, _) =>
                            DsSegmentedToggle<TunnelTimeMode>(
                              segments: [
                                DsSegment(
                                  TunnelTimeMode.memory,
                                  context.messages.timeTunnelModeMemory,
                                ),
                                DsSegment(
                                  TunnelTimeMode.calendar,
                                  context.messages.timeTunnelModeCalendar,
                                ),
                              ],
                              selected: _motion.mode,
                              onChanged: (mode) => _motion.mode = mode,
                            ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: inset.bottom + tokens.spacing.step12,
              child: Center(child: TunnelHint(motion: _motion)),
            ),
            Positioned(
              left: edge,
              right: edge,
              bottom: inset.bottom + tokens.spacing.step3,
              child: TunnelYearStrip(
                scene: scene,
                motion: _motion,
                style: _style,
                labels: labels,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _shade({required bool top, required double height}) => Positioned(
    top: top ? 0 : null,
    bottom: top ? null : 0,
    left: 0,
    right: 0,
    height: height,
    child: IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: top ? Alignment.topCenter : Alignment.bottomCenter,
            end: top ? Alignment.bottomCenter : Alignment.topCenter,
            colors: [
              TunnelSceneHues.space.withValues(alpha: 0.92),
              TunnelSceneHues.space.withValues(alpha: 0),
            ],
            stops: const [0.4, 1],
          ),
        ),
      ),
    ),
  );
}

/// What shows before the first year has loaded: open dark space, or one
/// quiet line when the year could not be read.
class _TunnelPlaceholder extends StatelessWidget {
  const new({required this.failed});

  final bool failed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Stack(
      children: [
        if (failed)
          Center(
            child: Padding(
              padding: EdgeInsets.all(tokens.spacing.step7),
              child: Text(
                context.messages.timeTunnelLoadError,
                textAlign: TextAlign.center,
                style: tokens.typography.styles.body.bodyMedium.copyWith(
                  color: tokens.colors.text.mediumEmphasis,
                ),
              ),
            ),
          ),
        SafeArea(
          child: Padding(
            padding: EdgeInsets.all(tokens.spacing.step2),
            child: IconButton(
              icon: const Icon(LottiIcons.close),
              color: tokens.colors.text.mediumEmphasis,
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
        ),
      ],
    );
  }
}
