import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/demo/ui/demo_entry_launcher.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_projection.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_start.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_track.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_years.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_plan_port.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_post_event_port.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_tick_controller.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_year_controller.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_cards.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_day_sheet.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_flight_sheets.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_flight_view.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_light_painter.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_moment_opening.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_placeholder.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_post_actions.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_style.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_trail.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/date_utils_extension.dart';
import 'package:lotti/utils/platform.dart';
import 'package:material_ui/material_ui.dart';

/// The time tunnel: drift back through the last year. Projects, trips and
/// people flow past as currents of light, moments open into cards, and time
/// runs at the pace of memory.
///
/// A stack of three layers: a painter for everything made of light, real
/// widgets for the cards, and the controls on top. The scene is dark
/// whatever the app theme and fills any window.
class TimeTunnelPage extends ConsumerStatefulWidget {
  const new({
    this.view = tunnelWholeYear,
    this.goTo,
    this.onClose,
    this.onShowAll,
    this.onFilter,
    this.onMonths,
    super.key,
  });

  /// What it is narrowed to, and with that where it opens.
  final TunnelView view;

  /// Leads to the originals. Without it their cards have no way there.
  final TunnelGoTo? goTo;

  /// Leaves the tunnel. Null where something else does, such as a sidebar.
  final VoidCallback? onClose;

  /// Takes the filter away.
  final VoidCallback? onShowAll;

  /// Narrows the year to someone or something else.
  final ValueChanged<TunnelFilter>? onFilter;

  /// Shows the page of a month, or of all months of a year.
  final ValueChanged<TunnelMonths>? onMonths;

  @override
  ConsumerState<TimeTunnelPage> createState() => _TimeTunnelPageState();
}

class _TimeTunnelPageState extends ConsumerState<TimeTunnelPage>
    with TickerProviderStateMixin {
  late final TunnelMotionController _motion = TunnelMotionController(
    vsync: this,
  );

  /// The dark between two places: how the year is left, and how it is walked
  /// by a traveller who is not to be flown.
  late final AnimationController _veil = AnimationController(vsync: this);

  bool _reduceMotion = false;

  /// Whether a screen reader is on: nothing hides, and nothing flies.
  bool _spoken = false;
  final FocusNode _focus = FocusNode(debugLabel: 'timeTunnel');
  final TunnelStyle _style = TunnelStyle.fromTokens(dsTokensDark);
  TunnelScene? _scene;

  /// The mark of the memory that is open, as the year has it now.
  ({String id, ValueNotifier<TunnelMark> mark})? _opened;

  /// The card the left and right keys picked; Enter opens it.
  String? _chosenId;

  @override
  void initState() {
    super.initState();
    final years = ref.read(tunnelYearControllerProvider.notifier);
    void open() => years
      ..narrow(widget.view.filter)
      ..showQuiet(value: false);
    // Years that another tunnel still shows cannot change while this is built.
    if (ref.read(tunnelYearControllerProvider).hasValue) {
      _arrives = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        open();
        _arrive();
      });
    } else {
      open();
    }
    ref.listenManual(tunnelYearControllerProvider, (_, next) {
      final year = next.value;
      if (year == null || identical(year, _scene?.year)) return;
      _showYear(year);
      if (_arrives) {
        _arrives = false;
        _arrive();
      }
      if (_opened case (:final id, :final mark)) {
        for (final moment in year.moments) {
          if (moment.id == id) mark.value = moment.mark;
        }
      }
    }, fireImmediately: true);
    // Only read when a card opens, or a memory passes: without a listener they
    // would not know yet.
    ref
      ..listenManual(tunnelPlannerProvider, (_, _) {})
      // The card in focus offers it, so it follows a change.
      ..listenManual(tunnelPostEventsProvider, (_, _) => setState(() {}))
      ..listenManual(tunnelTickProvider, (_, _) {});
    _motion
      ..addListener(_readAhead)
      ..onPass = _tick;
  }

  /// The scene stays up while a newer year loads or one fails; a new year
  /// replaces it in place and its depths ease over.
  void _showYear(TunnelYear year) {
    final scene = TunnelScene(
      year,
      freeMomentColor: _style.light,
      isFlight: true,
      isNarrowed: widget.view.filter != null,
    );
    setState(() => _scene = scene);
    _motion.setWeeks(
      year.weeks,
      moments: scene.moments,
      edges: scene.yearEdges,
      track: TunnelTrack.through(scene.moments),
    );
  }

  /// Whether the view asked for is still to be gone to, once its year is there.
  bool _arrives = true;

  /// Goes to where the view starts: the event it is around, the last day of
  /// its month, the last week something came of a project or a category, and now
  /// for a person and for the whole of it.
  ///
  /// Further back than what has been read, it is dark until it is there.
  Future<void> _arrive() async {
    final view = widget.view;
    var weeks = tunnelStartOf(_scene!, view);
    if (weeks == null && _scene!.year.hasOlder) {
      _veil.value = 1;
      final controller = ref.read(tunnelYearControllerProvider.notifier);
      while (weeks == null && _scene!.year.hasOlder) {
        await controller.reach(_scene!.year.weeks.length + 1);
        // Gone, or asked to go elsewhere meanwhile.
        if (!mounted || widget.view != view) return;
        weeks = tunnelStartOf(_scene!, view);
      }
    }
    _motion.jumpToWeek(weeks ?? 0);
    if (_veil.value > 0 && !_veil.isAnimating) {
      await _veil.animateBack(0, duration: MotionDurations.medium4);
    }
  }

  /// What the year was narrowed to, one after the other, up to what it is
  /// narrowed to now. Back at an earlier one, the way to it is what is left.
  late List<TunnelFilter> _trail = [?widget.view.filter];

  /// Whether all of one week shows beside what the year is narrowed to.
  bool _withWeek = false;

  /// Whether the year is narrowed to a month, which holds its weeks whole.
  bool get _isMonth => widget.view.filter?.asMonth != null;

  void _showWeek(bool shows) {
    setState(() => _withWeek = shows);
    ref
        .read(tunnelYearControllerProvider.notifier)
        .narrow(
          widget.view.filter,
          alsoWeek: shows ? _motion.tau.floor() : null,
        );
  }

  /// What was asked for on this page, by a name on a card or on the trail.
  TunnelFilter? _asked;

  void _narrowTo(TunnelFilter filter) {
    _asked = filter;
    widget.onFilter?.call(filter);
  }

  @override
  void didUpdateWidget(TimeTunnelPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final view = widget.view;
    if (oldWidget.view == view) return;
    _withWeek = false;
    _trail = switch (view.filter) {
      null => [],
      final filter => [..._trail.takeWhile((it) => it != filter), filter],
    };
    // Narrowed or widened from here, the traveller stays at the same date. A
    // view asked for elsewhere is a place to go to.
    _arrives = view.filter != null && view.filter != _asked;
    _asked = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(tunnelYearControllerProvider.notifier).narrow(view.filter);
      if (_arrives && _scene != null) {
        _arrives = false;
        _arrive();
      } else if (_veil.value == 1 && !_veil.isAnimating) {
        // It was dark on the way to a view that is not asked for any more.
        _veil.animateBack(0, duration: MotionDurations.medium4);
      }
    });
  }

  /// More than one hard flick covers.
  static const double _stepsAhead = 48;

  /// The next [_stepsAhead] steps are read, however far back they are. Half a
  /// year before the traveller gets to a year, the whole of it is, as the rail
  /// shows it.
  void _readAhead() {
    final scene = _scene;
    if (scene == null || !scene.year.hasOlder) return;
    if (_motion.stepsAhead < _stepsAhead) {
      ref
          .read(tunnelYearControllerProvider.notifier)
          .reach(scene.weekCount + 1)
          .ignore();
    }
    final edge = scene.yearEdges.firstWhere(
      (edge) => edge > _motion.tau + tunnelWeekCount / 2,
      orElse: () => scene.yearEdges.last,
    );
    if (edge > scene.weekCount) {
      ref.read(tunnelYearControllerProvider.notifier).reach(edge).ignore();
    }
  }

  /// Goes to the last day of the calendar [year], or to now in this one. A
  /// flight goes there as one, once that has been read.
  Future<void> _goToYear(int year) async {
    final view = widget.view;
    if (_motion.flyToWeek(
      tunnelYearStart(_scene!.year, _scene!.yearEdges, year),
    )) {
      return;
    }
    return _throughDark(() async {
      final edges = _scene!.yearEdges;
      final weeks = tunnelYearStart(_scene!.year, edges, year);
      final edge = edges.firstWhere(
        (edge) => edge > weeks,
        orElse: () => edges.last,
      );
      await ref.read(tunnelYearControllerProvider.notifier).reach(edge);
      // Unless something else was asked for meanwhile.
      if (mounted && widget.view == view) _motion.jumpToWeek(weeks);
    });
  }

  /// Whether the memories that are kept quiet show, and whether the tracked
  /// time of each week stands on the rail, on this visit.
  late final ValueNotifier<bool> _quiet = ValueNotifier(false)
    ..addListener(() {
      setState(() {});
      ref
          .read(tunnelYearControllerProvider.notifier)
          .showQuiet(value: _quiet.value);
    });
  late final ValueNotifier<bool> _hours = ValueNotifier(false)
    ..addListener(() => setState(() {}));

  /// A light tick for each memory that comes up close on the way.
  void _tick(TunnelStep passed) {
    if (!isMobile || _stepwise) return;
    if (ref.read(tunnelTickProvider)) HapticFeedback.selectionClick().ignore();
  }

  /// Flies [count] memories back, or toward now where it is negative.
  void _step(int count) {
    _motion.press(count);
    if (_spoken) _announceFocus();
  }

  TunnelPlacedMoment? get _focused => switch (_motion.focused?.id) {
    final id? => _scene?.moments.where((it) => it.moment.id == id).firstOrNull,
    null => null,
  };

  void _announceFocus() {
    if (_focused case final placed?) {
      announceTunnelMoment(context, placed.moment).ignore();
    }
  }

  Future<void> _showPlaces() {
    final scene = _scene!;
    final steps = _trailSteps();
    return showTunnelPlaces(
      context,
      year: scene.year,
      inView: scene.year.dayAt(_motion.tau).year,
      onYear: _goToYear,
      about: _focused?.moment.about ?? const [],
      filter: _withWeek ? null : widget.view.filter,
      onFilter: widget.onFilter == null ? null : _narrowTo,
      onAll: _showAll,
      onWeek: steps.isEmpty || _withWeek || _isMonth
          ? null
          : () => _showWeek(true),
      trail: steps.isEmpty ? null : (close) => _trailOf(steps, onLeave: close),
    );
  }

  void _showAll() => widget.onShowAll?.call();

  /// The page of the month it is narrowed to, or the year the traveller is in.
  VoidCallback? get _showMonths => switch (widget.onMonths) {
    null => null,
    final show => () => show(switch (widget.view.filter?.asMonth) {
      final month? => (year: month.year, month: month.month),
      null => (year: _scene!.year.dayAt(_motion.tau).year, month: null),
    }),
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _spoken = MediaQuery.maybeAccessibleNavigationOf(context) ?? false;
    // With either of them each step is taken at once.
    _motion.setReduceMotion(value: _stepwise);
    _readAhead();
  }

  @override
  void dispose() {
    _focus.dispose();
    _motion.dispose();
    _veil.dispose();
    _quiet.dispose();
    _hours.dispose();
    super.dispose();
  }

  bool get _stepwise => _reduceMotion || _spoken;

  Future<void> _throughDark(
    FutureOr<void> Function() go, {
    Duration pace = MotionDurations.medium2,
  }) async {
    if (_veil.isAnimating || _veil.value > 0) return;
    await _veil.animateTo(1, duration: pace);
    if (!mounted) return;
    await go();
    if (!mounted) return;
    await _veil.animateBack(0, duration: pace);
  }

  /// Keeps a memory quiet from its card, with a way back. The card is gone at
  /// once, so it says where it went.
  Future<void> _keepQuiet(TunnelPlacedMoment placed) async {
    if (!placed.moment.canMark) return;
    final controller = ref.read(tunnelYearControllerProvider.notifier);
    final saves = ref.read(tunnelSavesProvider);
    final before = placed.moment.mark;
    final saved = await controller.setMark(placed.moment.id, TunnelMark.quiet);
    if (!saved || !mounted) return;
    context.showToast(
      tone: DesignSystemToastTone.success,
      title: context.messages.timeTunnelQuieted,
      replaceCurrent: true,
      action: ToastAction(
        label: context.messages.designSystemUndoLabel,
        // The toast can outlive the screen, and the undo with it.
        onPressed: () => mounted
            ? controller.setMark(placed.moment.id, before)
            : saves.mark(placed.moment.id, before),
      ),
    );
  }

  void _open(TunnelPlacedMoment placed) {
    _motion.stop();
    final mark = ValueNotifier(placed.moment.mark);
    _opened = (id: placed.moment.id, mark: mark);
    openTunnelMoment(
      context,
      ref,
      placed,
      mark,
      goTo: widget.goTo ?? (_) => null,
      filter: widget.view.filter,
      onFilter: widget.onFilter == null ? null : _narrowTo,
      onEvent: _motion.flyTo,
      onDay: () => showTunnelDay(
        context,
        scene: _scene!,
        day: placed.moment.at.dayAtMidnight,
        onOpenMoment: _open,
        goTo: widget.goTo ?? (_) => null,
      ),
    );
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final opens =
        key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.space;
    // Enter and Space belong to a focused button; the travel keys do not.
    if (opens && !node.hasPrimaryFocus) return KeyEventResult.ignored;
    final older = key == LogicalKeyboardKey.arrowLeft;
    if (opens || older || key == LogicalKeyboardKey.arrowRight) {
      // Up and down travel. Left and right pick among the memory in focus and
      // the points of light that can be opened, so two at the same depth can
      // both be reached; Enter and Space open the pick, or the one in focus.
      final scene = _scene;
      final size = node.context?.size;
      if (scene == null || size == null) return KeyEventResult.ignored;
      final (from, to) = _motion.inSight(scene.moments);
      final moments = scene.moments.sublist(from, to);
      final layout = _motion.layoutOf(
        moments,
        TunnelProjection(
          size: size,
          cameraZ: _motion.cameraZ,
        ),
      );
      final resting = _motion.focused?.id;
      final drawn = [
        for (final placed in moments)
          if (placed.moment.id == resting ||
              tunnelIsOpenPoint(placed, layout[placed.moment.id]))
            placed,
      ];
      if (drawn.isEmpty) return KeyEventResult.ignored;
      final picked = drawn.indexWhere((p) => p.moment.id == _chosenId);
      final at = picked >= 0
          ? picked
          : math.max(0, drawn.indexWhere((p) => p.moment.id == resting));
      if (opens) {
        if (event is! KeyRepeatEvent) _open(drawn[at]);
      } else {
        // The first press shows where the pick is. They run newest first.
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
    _step(steps);
    return KeyEventResult.handled;
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    // The list of an open day takes the wheel first.
    GestureBinding.instance.pointerSignalResolver.register(
      event,
      (_) => _motion.scrollBy(event.scrollDelta.dy),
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
            body: Builder(
              builder: (context) => scene == null
                  ? TunnelPlaceholder(
                      failed: year.hasError,
                      onClose: widget.onClose,
                    )
                  : _stage(context, scene),
            ),
          ),
        ),
      ),
    );
  }

  Widget _stage(BuildContext context, TunnelScene scene) {
    final tokens = context.designTokens;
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
                onVerticalDragStart: (details) => _motion.dragStart(
                  isTrackpad: details.kind == PointerDeviceKind.trackpad,
                ),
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
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: TunnelCardLayer(
                        scene: scene,
                        motion: _motion,
                        whenLineFor: (moment) =>
                            tunnelWhenLine(context, moment),
                        onOpen: _open,
                        onQuiet: _keepQuiet,
                        chosenId: _chosenId,
                      ),
                    ),
                    Positioned.fill(child: _flight(scene)),
                  ],
                ),
              ),
            ),
            if (scene.isEmpty)
              Positioned.fill(
                // In the upper half, clear of the month's name.
                child: Align(
                  alignment: const Alignment(0, -0.4),
                  child: Padding(
                    padding: EdgeInsets.all(tokens.spacing.step7),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: tokens.spacing.step5,
                      children: [
                        IgnorePointer(
                          child: Text(
                            context.messages.timeTunnelEmpty,
                            textAlign: TextAlign.center,
                            style: tokens.typography.styles.body.bodyMedium
                                .copyWith(
                                  color: tokens.colors.text.mediumEmphasis,
                                ),
                          ),
                        ),
                        const DemoTryButton(),
                      ],
                    ),
                  ),
                ),
              ),
            Positioned.fill(
              child: IgnorePointer(
                child: FadeTransition(
                  opacity: _veil,
                  child: const ColoredBox(color: TunnelSceneHues.space),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// What lies over the scene of a flight.
  Widget _flight(TunnelScene scene) {
    final steps = _trailSteps();
    return TunnelFlightView(
      scene: scene,
      motion: _motion,
      onOpen: _open,
      onQuiet: _keepQuiet,
      postAction: (moment) => tunnelPostActions(
        context,
        ref,
        moment,
        onDone: _motion.flyTo,
      ).firstOrNull,
      onStep: _step,
      onYear: _goToYear,
      onPlaces: _showPlaces,
      onOptions: () =>
          showTunnelViewOptions(context, quiet: _quiet, hours: _hours),
      onWiden: _withWeek || _isMonth ? _showAll : () => _showWeek(true),
      onMonths: _showMonths,
      onClose: widget.onClose,
      narrowed: steps.isEmpty
          ? null
          : tunnelNarrowed(context, steps.last, withWeek: _withWeek),
      showsHours: _hours.value,
      chosenId: _chosenId,
    );
  }

  /// What the year is narrowed to and how it came to that. Empty where it is
  /// not, or not to something known.
  List<TunnelTrailStep> _trailSteps() {
    final controller = ref.read(tunnelYearControllerProvider.notifier);
    final steps = [
      for (final filter in _trail)
        if (filter.asMonth case final month?)
          (filter: filter, name: tunnelMonthName(context, month))
        else if (controller.nameOf(filter) case final name?)
          (filter: filter, name: name),
    ];
    return steps.lastOrNull?.filter == widget.view.filter ? steps : const [];
  }

  /// Names those [steps], and widens the year again. [onLeave] runs before it
  /// does.
  Widget _trailOf(
    List<TunnelTrailStep> steps, {
    required VoidCallback onLeave,
  }) {
    void then(VoidCallback go) {
      onLeave();
      go();
    }

    return TunnelTrail(
      steps: steps,
      withWeek: _withWeek,
      onStep: (filter) => then(
        () =>
            filter == widget.view.filter ? _showWeek(false) : _narrowTo(filter),
      ),
      onAll: () => then(_showAll),
      onWeek: () => then(_isMonth ? _showAll : () => _showWeek(true)),
    );
  }
}
