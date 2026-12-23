import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/features/companion/state/companion_look_controller.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_calm_controller.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_year_controller.dart';
import 'package:lotti/features/time_tunnel/ui/space/year_space_cards.dart';
import 'package:lotti/features/time_tunnel/ui/space/year_space_view.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_controls.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_moment_opening.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_style.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// The last year as a 3D world, a sibling of the time tunnel: the same year,
/// the same way to travel and the same opened cards, drawn on the graphics
/// card with the companion riding along.
class YearInSpacePage extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<YearInSpacePage> createState() => _YearInSpacePageState();
}

class _YearInSpacePageState extends ConsumerState<YearInSpacePage>
    with TickerProviderStateMixin {
  late final TunnelMotionController _motion = TunnelMotionController(
    vsync: this,
  );
  final FocusNode _focus = FocusNode(debugLabel: 'yearInSpace');
  TunnelScene? _scene;

  /// The memories with a pane: what is drawn, and where travel can rest.
  List<TunnelPlacedMoment> _memories = const [];
  ({String id, ValueNotifier<TunnelMark> mark})? _opened;
  bool _stepwise = false;

  /// While dark, and where the year goes on once it is.
  bool _dark = false;
  TunnelPlacedMoment? _next;

  @override
  void initState() {
    super.initState();
    final light = TunnelStyle.fromTokens(dsTokensDark).light;
    ref
      ..listenManual(tunnelYearControllerProvider, (_, next) {
        if (next.value == null) return;
        // The last year only, also where the tunnel has read more of them.
        final year = ref.read(tunnelYearControllerProvider.notifier).lastYear;
        if (year == null) return;
        final scene = TunnelScene(year, freeMomentColor: light);
        final memories = yearSpaceMemories(
          scene.moments,
          TunnelDepths(tunnelWeekDepths(year.weeks, _motion.mode)),
        );
        _motion.setWeeks(year.weeks, moments: memories);
        setState(() {
          _scene = scene;
          _memories = memories;
        });
        if (_opened case (:final id, :final mark)) {
          for (final moment in year.moments) {
            if (moment.id == id) mark.value = moment.mark;
          }
        }
      }, fireImmediately: true)
      ..listenManual(
        tunnelCalmProvider,
        (_, calm) => _motion.calm = calm,
        fireImmediately: true,
      );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stepwise =
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ||
        (MediaQuery.maybeAccessibleNavigationOf(context) ?? false);
    _motion.setReduceMotion(value: _stepwise);
  }

  @override
  void dispose() {
    _focus.dispose();
    _motion.dispose();
    super.dispose();
  }

  void _open(TunnelPlacedMoment placed) {
    _motion.stop();
    final mark = ValueNotifier(placed.moment.mark);
    _opened = (id: placed.moment.id, mark: mark);
    openTunnelMoment(context, ref, placed, mark);
  }

  /// Goes to [placed], or home, through a moment of dark.
  void _cutTo(TunnelPlacedMoment? placed) {
    if (!mounted) return;
    setState(() {
      _dark = true;
      _next = placed;
    });
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final steps = switch (event.logicalKey) {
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
    final messages = context.messages;
    final scene = _scene;
    return Theme(
      data: DesignSystemTheme.dark(),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          label: messages.yearInSpaceTitle,
          child: Scaffold(
            backgroundColor: TunnelSceneHues.space,
            body: Stack(
              children: [
                if (scene != null)
                  Positioned.fill(child: _world(context, scene))
                else if (year.hasError)
                  _Line(messages.timeTunnelLoadError),
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedOpacity(
                      opacity: _dark ? 1 : 0,
                      duration: MotionDurations.medium2,
                      onEnd: () {
                        if (!_dark) return;
                        final next = _next;
                        _motion.jumpTo(next);
                        setState(() => _dark = false);
                        if (next == null) return;
                        announceTunnelMoment(context, next.moment);
                      },
                      child: const ColoredBox(color: TunnelSceneHues.space),
                    ),
                  ),
                ),
                if (scene?.isEmpty ?? false) _Line(messages.timeTunnelEmpty),
                _controls(context, scene),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _world(BuildContext context, TunnelScene scene) => Focus(
    focusNode: _focus,
    autofocus: true,
    onKeyEvent: _onKey,
    child: Listener(
      onPointerSignal: _onPointerSignal,
      // Any touch takes over from a ride.
      onPointerDown: (_) => _motion.stopRide(),
      child: _reading(
        YearSpaceView(
          scene: scene,
          memories: _memories,
          motion: _motion,
          look: ref.watch(companionLookRollProvider).draw('yearInSpace'),
          whenLineFor: (placed) => tunnelWhenLine(context, placed.moment),
          monthNameFor: DateFormat.MMMM(
            Localizations.localeOf(context).toString(),
          ).format,
          onOpen: _open,
          failed: _Line(context.messages.yearInSpaceUnavailable),
        ),
      ),
    ),
  );

  /// A screen reader finds one button in the world: the memory beside the
  /// traveller, which *Next memory* moves on.
  Widget _reading(Widget world) => ListenableBuilder(
    listenable: _motion,
    builder: (context, child) {
      final near = yearSpaceAtHand(_memories, _motion.depths, _motion.cameraZ);
      return Semantics(
        container: true,
        button: near != null,
        label: near == null ? null : tunnelMomentLabel(context, near.moment),
        onTap: near == null ? null : () => _open(near),
        child: child,
      );
    },
    child: world,
  );

  Widget _controls(BuildContext context, TunnelScene? scene) {
    // [context] is above the page's own dark theme.
    const tokens = dsTokensDark;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.step3),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  icon: const Icon(LottiIcons.close),
                  color: tokens.colors.text.mediumEmphasis,
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                if (scene != null)
                  Flexible(
                    child: IgnorePointer(
                      child: TunnelReadout(scene: scene, motion: _motion),
                    ),
                  ),
              ],
            ),
            const Spacer(),
            if (scene != null && !scene.isEmpty)
              ListenableBuilder(
                listenable: _motion,
                // A ride has the screen to itself.
                builder: (context, child) => Visibility(
                  visible: !_motion.isRiding,
                  maintainState: true,
                  maintainAnimation: true,
                  maintainSize: true,
                  child: child!,
                ),
                child: TunnelActions(
                  motion: _motion,
                  stepwise: _stepwise,
                  onPlay: () => _motion.play(onEnd: () => _cutTo(null)),
                  onNext: () => _cutTo(_motion.nextStop),
                  onHome: () => _cutTo(null),
                  onCalm: ref.read(tunnelCalmProvider.notifier).toggle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One quiet line where there is no world to show.
class _Line extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.step7),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: tokens.typography.styles.body.bodyMedium.copyWith(
            color: tokens.colors.text.mediumEmphasis,
          ),
        ),
      ),
    );
  }
}
