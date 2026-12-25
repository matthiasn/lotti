import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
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
import 'package:lotti/features/time_tunnel/state/tunnel_calm_controller.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_plan_port.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_tick_controller.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_year_controller.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_cards.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_controls.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_day_panel.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_flight_sheets.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_flight_view.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_goal_picker.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_light_painter.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_moment_opening.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_placeholder.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_style.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_trail.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_year_labels.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/consts.dart';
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

  /// How much of the words on the photos shows. They leave while the
  /// travel is too fast to read by.
  late final AnimationController _words = AnimationController(
    vsync: this,
    value: 1,
    duration: MotionDurations.medium2,
  );

  /// How much of the controls and of the names on the light shows. They leave
  /// for the whole of a ride.
  late final AnimationController _controls = AnimationController(
    vsync: this,
    value: 1,
    duration: MotionDurations.medium4,
  );

  /// What stays for a ride, dimmed: the strip, and the pause.
  late final Animation<double> _riding = _controls.drive(
    Tween(begin: 0.35, end: 1),
  );

  /// The dark between two places: how the year is left, and how it is walked
  /// by a traveller who is not to be flown.
  late final AnimationController _veil = AnimationController(vsync: this);

  /// The oldest memory leaves slowly: it is the end of the ride.
  static final Duration _rideEndPace = MotionDurations.long2 * 2;

  /// While the end of a ride fades to dark: a touch still keeps the traveller
  /// there.
  bool _rideEnding = false;
  bool _reduceMotion = false;

  /// Whether a screen reader is on: nothing hides, and nothing flies.
  bool _spoken = false;
  final FocusNode _focus = FocusNode(debugLabel: 'timeTunnel');
  final TunnelStyle _style = TunnelStyle.fromTokens(dsTokensDark);
  TunnelScene? _scene;

  /// The mark of the memory that is open, as the year has it now.
  ({String id, ValueNotifier<TunnelMark> mark})? _opened;

  /// How much of the day in focus shows above the year strip.
  TunnelDayDetail _day = TunnelDayDetail.line;

  /// The card the left and right keys picked; Enter opens it.
  String? _chosenId;

  /// Whether the touch that is down ended a ride. Holding on to a memory that
  /// flies by is a wish to look at it, not to keep it quiet.
  bool _tookOver = false;
  TunnelLabels? _labels;
  Object? _labelsKey;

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
    ref
      ..listenManual(
        configFlagProvider(enableTimeTunnelFlightFlag),
        (_, next) {
          if (_isFlight == (next.value ?? _isFlight)) return;
          _isFlight = !_isFlight;
          if (_scene case final scene?) _showYear(scene.year);
        },
        fireImmediately: true,
      )
      ..listenManual(tunnelYearControllerProvider, (_, next) {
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
    ref.listenManual(
      tunnelCalmProvider,
      (_, calm) => _motion.calm = calm,
      fireImmediately: true,
    );
    // Only read when a card opens, or a memory passes: without a listener they
    // would not know yet.
    ref
      ..listenManual(tunnelPlannerProvider, (_, _) {})
      ..listenManual(tunnelTickProvider, (_, _) {});
    _motion
      ..addListener(_onMotion)
      ..onPass = _tick;
  }

  /// Whether travel goes from memory to memory.
  bool _isFlight = false;

  /// The scene stays up while a newer year loads or one fails; a new year
  /// replaces it in place and its depths ease over.
  void _showYear(TunnelYear year) {
    final scene = TunnelScene(
      year,
      freeMomentColor: _style.light,
      isFlight: _isFlight,
      isNarrowed: widget.view.filter != null,
    );
    setState(() => _scene = scene);
    _motion.setWeeks(
      year.weeks,
      moments: scene.moments,
      edges: scene.yearEdges,
      track: _isFlight ? TunnelTrack.through(scene.moments) : null,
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

  void _onMotion() {
    if (_rideEnding && !_motion.isRiding) {
      _rideEnding = false;
      // Taken over before it was dark: stay here.
      if (_veil.status == AnimationStatus.forward) {
        _veil.animateBack(0, duration: MotionDurations.medium2);
      }
    }
    _readAhead();
    // A ride has the screen to itself.
    if (_motion.isRiding) _showDay(TunnelDayDetail.line);
    final still = _spoken || !_motion.isFast;
    _show(_words, still);
    _show(_controls, still && !_motion.isRiding);
  }

  /// More than one hard flick covers.
  static const double _stepsAhead = 48;

  /// Half a year before the traveller gets to what has not been read, it is:
  /// the whole of the year they come to, as the strip shows it. Who goes from
  /// memory to memory has the next one read, however far back it is, and who
  /// flies has the next [_stepsAhead] steps.
  void _readAhead() {
    final scene = _scene;
    if (scene == null || !scene.year.hasOlder) return;
    if (_isFlight
        ? _motion.stepsAhead < _stepsAhead
        : _stepwise && _motion.nextStop == null) {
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
    if (!isMobile || _stepwise || _motion.calm) return;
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

  void _showDay(TunnelDayDetail detail) {
    if (_day != detail) setState(() => _day = detail);
  }

  void _show(AnimationController controller, bool visible) {
    if (controller.isForwardOrCompleted == visible) return;
    visible ? controller.forward() : controller.reverse();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _spoken = MediaQuery.maybeAccessibleNavigationOf(context) ?? false;
    // Neither of them is flown, and a ride under way ends with them.
    _motion.setReduceMotion(value: _stepwise);
    _onMotion();
  }

  @override
  void dispose() {
    _labels?.dispose();
    _focus.dispose();
    _motion.dispose();
    _words.dispose();
    _controls.dispose();
    _veil.dispose();
    _quiet.dispose();
    _hours.dispose();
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

  bool get _stepwise => _reduceMotion || _spoken;

  /// Flies on through this year, or once more from its last day when the oldest
  /// is reached.
  Future<void> _play() async {
    // A press while it still fades must not cut the fade short.
    if (_tookOver || _veil.isAnimating) return;
    if (_motion.isYearOver) await _toYearsLastDay();
    if (mounted) _motion.play(onEnd: _endRide);
  }

  void _endRide() {
    _rideEnding = true;
    _toYearsLastDay(pace: _rideEndPace);
  }

  Future<void> _toYearsLastDay({Duration pace = MotionDurations.medium2}) =>
      _throughDark(
        () => _motion.jumpToWeek(tunnelJustInside(_motion.year.near)),
        pace: pace,
      );

  /// Goes to [placed], or to now without one, through a moment of dark.
  Future<void> _stepTo(
    TunnelPlacedMoment? placed, {
    Duration pace = MotionDurations.medium2,
  }) => _throughDark(() async {
    _motion.jumpTo(placed);
    if (placed != null) await announceTunnelMoment(context, placed.moment);
  }, pace: pace);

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
    if (_tookOver || !placed.moment.canMark) return;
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
      onDay: _isFlight
          ? () => showTunnelDay(
              context,
              scene: _scene!,
              day: placed.moment.at.dayAtMidnight,
              onOpenMoment: _open,
              goTo: widget.goTo ?? (_) => null,
            )
          : null,
    );
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    if (_motion.isRiding) {
      // Any key takes over, and does no more than that.
      _motion.stopRide();
      return KeyEventResult.handled;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape && _day != TunnelDayDetail.line) {
      _showDay(TunnelDayDetail.line);
      return KeyEventResult.handled;
    }
    final opens =
        key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.space;
    // Enter and Space belong to a focused button; the travel keys do not.
    if (opens && !node.hasPrimaryFocus) return KeyEventResult.ignored;
    final older = key == LogicalKeyboardKey.arrowLeft;
    if (opens || older || key == LogicalKeyboardKey.arrowRight) {
      // Up and down travel and bring cards to the front. Left and right pick
      // among the cards drawn, so two at the same depth can both be reached;
      // Enter and Space open the pick, or the card in front.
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
          sway: _motion.sway,
        ),
      );
      // At rest the memory in focus has the only card.
      final resting = _motion.focused?.id;
      final drawn = [
        for (final placed in moments)
          if (placed.moment.id == resting ||
              resting == null && tunnelIsCard(layout[placed.moment.id]) ||
              tunnelIsOpenPoint(placed, layout[placed.moment.id]))
            placed,
      ];
      if (drawn.isEmpty) return KeyEventResult.ignored;
      final front = resting == null ? tunnelFrontCard(drawn, layout) : _focused;
      final picked = drawn.indexWhere((p) => p.moment.id == _chosenId);
      final at = picked >= 0
          ? picked
          : front == null
          ? 0
          : drawn.indexOf(front);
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
    final labels = _labelsFor(context, scene);
    final inset = MediaQuery.paddingOf(context);
    final edge = tokens.spacing.step5;
    // Between the date at the top and the strip.
    final fullHeight = math.max<double>(
      0,
      MediaQuery.sizeOf(context).height -
          inset.vertical -
          tokens.spacing.step12 -
          MediaQuery.textScalerOf(context).scale(tokens.spacing.step12),
    );
    return Focus(
      focusNode: _focus,
      autofocus: true,
      onKeyEvent: _onKey,
      child: Listener(
        onPointerSignal: _onPointerSignal,
        // Any touch takes over from a ride.
        onPointerDown: (_) {
          _tookOver = _motion.isRiding;
          _motion.stopRide();
        },
        // What the touch would still press hears of it after this, and is to
        // know that it only took over.
        onPointerUp: (_) => scheduleMicrotask(() => _tookOver = false),
        onPointerCancel: (_) => _tookOver = false,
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
                              labels: labels,
                              words: _isFlight
                                  ? kAlwaysDismissedAnimation
                                  : _controls,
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
                        words: _isFlight ? kAlwaysDismissedAnimation : _words,
                        chosenId: _chosenId,
                      ),
                    ),
                    if (_isFlight) Positioned.fill(child: _flight(scene)),
                  ],
                ),
              ),
            ),
            // The controls sit over soft dark gradients, which let drags
            // through to the scene.
            if (!_isFlight) ...[
              TunnelShade(
                top: true,
                height: inset.top + tokens.spacing.step12,
              ),
              TunnelShade(
                top: false,
                height: inset.bottom + tokens.spacing.step13,
              ),
            ],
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
            if (!_isFlight) ...[
              Positioned(
                top: inset.top + tokens.spacing.step3,
                left: tokens.spacing.step2,
                right: tokens.spacing.step2,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.onClose case final onClose?)
                      IconButton(
                        icon: const Icon(LottiIcons.close),
                        color: tokens.colors.text.mediumEmphasis,
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).closeButtonTooltip,
                        onPressed: onClose,
                      )
                    else
                      SizedBox(width: tokens.spacing.step3),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(top: tokens.spacing.step2),
                        child: TunnelReadout(
                          scene: scene,
                          motion: _motion,
                          controls: _controls,
                          onLight: switch (ref
                              .watch(tunnelGoalChoicesProvider)
                              .value) {
                            final goals? when goals.isNotEmpty =>
                              () => showTunnelGoalPicker(context, ref, goals),
                            _ => null,
                          },
                          onQuiet:
                              _quiet.value ||
                                  scene.year.moments.any((it) => it.isQuiet)
                              ? () => _quiet.value = !_quiet.value
                              : null,
                          showsQuiet: _quiet.value,
                        ),
                      ),
                    ),
                    if (_showMonths case final onMonths?)
                      _fading(
                        IconButton(
                          key: const ValueKey('timeTunnelMonths'),
                          icon: const Icon(LottiIcons.calendar),
                          color: tokens.colors.text.highEmphasis,
                          tooltip: context.messages.timeTunnelMonths,
                          onPressed: onMonths,
                        ),
                      ),
                  ],
                ),
              ),
              Positioned(
                left: edge,
                right: edge,
                bottom: inset.bottom + tokens.spacing.step3,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // The day takes the place of the controls while it is open.
                    if (_day == TunnelDayDetail.line)
                      _fading(
                        switch (_trailSteps()) {
                          [] => TunnelHint(motion: _motion),
                          final steps => Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: _trailOf(steps),
                          ),
                        },
                      ),
                    TunnelDayPanel(
                      // Kept while its neighbours come and go, so it can grow.
                      key: const ValueKey('timeTunnelDay'),
                      scene: scene,
                      motion: _motion,
                      detail: _day,
                      onDetail: _showDay,
                      fullHeight: fullHeight,
                      onOpenMoment: _open,
                      goTo: widget.goTo ?? (_) => null,
                      lineIn: (line) => Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: tokens.spacing.step3,
                        ),
                        child: TunnelActions(
                          motion: _motion,
                          stepwise: _stepwise,
                          onPlay: _play,
                          onNext: () => _stepTo(_motion.nextStop),
                          onHome: () => _stepTo(null),
                          onCalm: ref.read(tunnelCalmProvider.notifier).toggle,
                          legend: line,
                          playOpacity: _riding,
                          around: _fading,
                        ),
                      ),
                    ),
                    if (_day != TunnelDayDetail.line)
                      SizedBox(height: tokens.spacing.step4),
                    FadeTransition(
                      opacity: _riding,
                      child: TunnelYearStrip(
                        scene: scene,
                        motion: _motion,
                        style: _style,
                        labels: labels,
                        mayJump: () => !_tookOver,
                        month: widget.view.filter?.asMonth,
                      ),
                    ),
                    if (scene.year.lifeWeeks > tunnelWeekCount)
                      _fading(
                        TunnelYearLabels(
                          year: scene.year,
                          motion: _motion,
                          onYear: _goToYear,
                        ),
                      ),
                  ],
                ),
              ),
            ],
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
  Widget _trailOf(List<TunnelTrailStep> steps, {VoidCallback? onLeave}) {
    void then(VoidCallback go) {
      onLeave?.call();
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

  Widget _fading(Widget child) => TunnelFading(shown: _controls, child: child);
}
