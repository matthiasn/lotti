import 'dart:async';
import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/daily_os_next/logic/day_log.dart';
import 'package:lotti/features/daily_os_next/state/day_map_shown_provider.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_flight.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_log_labels.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_map_camera.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_map_places.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/context_menus/design_system_context_menu.dart';
import 'package:lotti/features/design_system/components/context_menus/design_system_context_menu_anchor.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/map/world_outline.dart';
import 'package:lotti/utils/platform.dart';
import 'package:lotti/widgets/map/map_ground.dart';
import 'package:lotti/widgets/map/map_tiles.dart';
import 'package:lotti/widgets/misc/map_gestures.dart';
import 'package:material_ui/material_ui.dart';

/// Where a day's [entries] were made, on a map with the way between them.
///
/// All of them are always on it. It goes to the places of the entries in [focus],
/// which are lit. Where none of them has a place it stays as it is. Without a focus it
/// shows the whole day, with none lit.
class DayMap extends ConsumerStatefulWidget {
  const new({
    required this.entries,
    this.focus = const AlwaysStoppedAnimation(null),
    this.onPick,
    this.onMove,
    this.pointed,
    this.isInPage = true,
    this.hasCard = false,
    super.key,
  });

  /// In the order they happened. Those without a place are not on the map.
  final List<DayLogEntry> entries;
  final ValueListenable<DayMapFocus?> focus;

  /// Called with the entry whose dot was tapped. Without it the dots are no buttons.
  final ValueChanged<DayLogEntry>? onPick;

  /// Called whenever the map is moved by hand, which has to come back as
  /// [DayMapFocus.isHeld]. Without it the map cannot be moved.
  final VoidCallback? onMove;

  /// Set to the entry whose dot or photo is under the pointer.
  final ValueNotifier<DayLogEntry?>? pointed;

  /// Whether it is in a page that scrolls, see `MapGestureLayer.isInPage`.
  final bool isInPage;

  /// Whether it goes from entry to entry, each with all there is to it on the map. If
  /// not it shows the places of all that is in view.
  final bool hasCard;

  @override
  ConsumerState<DayMap> createState() => _DayMapState();
}

class _DayMapState extends ConsumerState<DayMap>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  Duration _before = Duration.zero;
  final DayMapCamera _camera = DayMapCamera();
  Size _size = Size.zero;
  late List<DayMapStop> _stops = dayMapStops(widget.entries);

  /// Those of the theme it was last shown in.
  MapTiles? _tiles;

  /// At rest nothing else asks again for a tile that failed.
  late final Timer _again;

  /// For as long as it says how a finger more moves the map.
  Timer? _twoFingers;

  /// To choose among the entries of a spot.
  final MenuController _choice = MenuController();
  Set<String> _choices = const {};
  bool _isOnDot = false;

  /// The entries of each place.
  late Map<Offset, List<DayLogEntry>> _byPlace = _entriesByPlace();
  final DayMapArrangement _arrangement = DayMapArrangement();
  final ValueNotifier<DayMapStanding> _standing = ValueNotifier(
    (card: null, at: null, places: const {}),
  );

  Map<Offset, List<DayLogEntry>> _entriesByPlace() {
    final byId = {for (final entry in widget.entries) entry.id: entry};
    return groupBy(
      _stops,
      (stop) => stop.at,
    ).map((at, stops) => MapEntry(at, [for (final it in stops) byId[it.id]!]));
  }

  @override
  void initState() {
    super.initState();
    widget.focus.addListener(_go);
    _again = Timer.periodic(MapTiles.patience, (_) => _load());
  }

  @override
  void didUpdateWidget(DayMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focus != widget.focus) {
      oldWidget.focus.removeListener(_go);
      widget.focus.addListener(_go);
    }
    if (oldWidget.entries != widget.entries) {
      _stops = dayMapStops(widget.entries);
      _byPlace = _entriesByPlace();
      _go();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The tiles of the other theme.
    Theme.brightnessOf(context);
    _load();
  }

  @override
  void dispose() {
    widget.focus.removeListener(_go);
    _again.cancel();
    _twoFingers?.cancel();
    _tiles?.leave(this);
    _ticker.dispose();
    _camera.dispose();
    _standing.dispose();
    super.dispose();
  }

  void _resize(Size size) {
    if (size == _size) return;
    final isFirst = _size.isEmpty;
    _size = size;
    _aim();
    // Another shape is no way to go.
    if (isFirst || !_ticker.isActive) _camera.jump();
    _load();
  }

  void _aim() {
    final focus = widget.focus.value;
    final here = focus?.here;
    var goal = focus;
    if (here != null && widget.hasCard) {
      goal = DayMapFocus(isHeld: focus!.isHeld, selected: here);
    }
    // Not there once it was deleted, until the list has found the next.
    final at = widget.entries.indexWhere((it) => it.id == here);
    if (at >= 0 && !_hasPlace(here!, focus!)) {
      bool isPlaced(DayLogEntry it) => it.place != null;
      goal = DayMapFocus(
        // It was somewhere between these two.
        inView: {
          ?widget.entries.take(at).lastWhereOrNull(isPlaced)?.id,
          ?widget.entries.skip(at + 1).firstWhereOrNull(isPlaced)?.id,
        },
        isHeld: focus.isHeld,
        current: here,
      );
    }
    _camera.aim(
      _stops,
      goal,
      _size,
      lower: widget.hasCard
          ? (_isBelow(here) ? 0.5 - _cardRoom : _cardRoom - 0.5)
          // In the middle of what is free.
          : TapTargets.minimum / 2 / _size.height,
      aside: _asideOf(here),
      top: TapTargets.minimum,
      // Clear of its card at the foot.
      bottom: widget.hasCard && goal != focus && goal?.selected == null
          ? context.designTokens.spacing.step13
          : 0,
    );
  }

  /// Whether there is a place to go to for [here]: its own, or on a map that shows all
  /// that is in view one of those.
  bool _hasPlace(String here, DayMapFocus focus) => _stops.any(
    (it) =>
        it.id == here ||
        !widget.hasCard &&
            focus.selected == null &&
            focus.inView.contains(it.id),
  );

  /// Those with a place before and after [entry], which was made between them.
  ({DayLogEntry before, DayLogEntry after})? _around(DayLogEntry entry) {
    bool isPlaced(DayLogEntry it) => it.place != null;
    final at = widget.entries.indexOf(entry);
    final before = widget.entries.take(at).lastWhereOrNull(isPlaced);
    final after = widget.entries.skip(at + 1).firstWhereOrNull(isPlaced);
    return before == null || after == null
        ? null
        : (before: before, after: after);
  }

  /// Whether the card of an entry is to hang under its dot: it would hide the way over
  /// it, where all of that comes and goes above.
  bool _isBelow(String? id) {
    final ways = _waysOf(id);
    return ways.isNotEmpty && ways.every((it) => it.dy < 0);
  }

  /// The places before and after that of an entry, in the order of the day.
  List<Offset> _besideOf(Offset? at) => [
    for (final (i, stop) in _stops.indexed)
      if (i > 0 && (stop.at == at) != (_stops[i - 1].at == at))
        _stops[stop.at == at ? i - 1 : i].at,
  ];

  /// The ways to them.
  List<Offset> _waysOf(String? id) {
    final at = _stops.firstWhereOrNull((it) => it.id == id)?.at;
    return [for (final place in _besideOf(at)) place - at!];
  }

  /// How far off the middle the dot of an entry is, in widths of the map, for its card
  /// to be on the other side of the way that goes on from there.
  double _asideOf(String? id) {
    if (!widget.hasCard) return 0;
    final ways = _waysOf(id);
    if (_isBelow(id)) {
      // No card is in the way there: off to where the day did not go.
      return ways.every((it) => it.dx > 0)
          ? -0.2
          : ways.every((it) => it.dx < 0)
          ? 0.2
          : 0;
    }
    final up = ways.lastWhereOrNull((it) => it.dy < 0);
    if (up == null) return 0;
    final spacing = context.designTokens.spacing;
    final entry = widget.entries.firstWhereOrNull((it) => it.id == id);
    final most = (_cardWidth(entry) + spacing.step4) / _size.width - 0.5;
    return most.clamp(0, 0.2) * (up.dx < 0 ? -1 : 1);
  }

  /// The way goes on beside it.
  double _cardWidth(DayLogEntry? entry) {
    final spacing = context.designTokens.spacing;
    return math.min(
      _size.width * 0.63,
      entry?.kind == .photo
          ? 2 * spacing.step13
          : spacing.step13 + spacing.step12,
    );
  }

  /// How much of the height is on the side of the dot where its card is.
  static const double _cardRoom = 0.64;

  /// The entry it is at, as a card over its dot, and what was recorded at the other
  /// places.
  Widget _places(DayMapFocus? focus) {
    final spacing = context.designTokens.spacing;
    final here = focus?.here;
    final entry = widget.entries.firstWhereOrNull((it) => it.id == here);
    final at = widget.hasCard
        ? _stops.firstWhereOrNull((it) => it.id == here)?.at
        : null;
    final beside = _besideOf(at);
    final width = _cardWidth(entry);
    final photoSize = widget.hasCard
        ? Size(spacing.step12, spacing.step10)
        : Size(spacing.step11, spacing.step8);
    final places = {
      for (final place in _byPlace.keys)
        if (place != at) place,
    };
    return CustomMultiChildLayout(
      delegate: DayMapLayout(
        camera: _camera,
        places: places,
        trail: [for (final stop in _stops) stop.at],
        covered: _covered(),
        at: at,
        isBelow: _isBelow(here),
        most: Size(
          width,
          // Clear of the buttons at the top, or of the credit, and off the dot.
          math.min(
            _size.height * _cardRoom - spacing.step9 - spacing.step5,
            width,
          ),
        ),
        footRoom: Rect.fromLTRB(
          spacing.step3,
          TapTargets.minimum,
          // Clear of the buttons that zoom, and level with them.
          _size.width - TapTargets.minimum - spacing.step2,
          _size.height - spacing.step7,
        ),
        gap: spacing.step4,
        near: spacing.step3,
        standing: _standing,
        arrangement: _arrangement,
      ),
      children: [
        for (final place in places)
          for (final form in [
            // The one it is at is right below, where there is no card.
            if (DayMapPlace.photoOf(_byPlace[place]!) != null &&
                !_byPlace[place]!.contains(entry)) ...[
              // While a card is open that is what is looked at.
              if (at == null) DayMapForm.photo,
              DayMapForm.thumb,
            ],
            DayMapForm.stay,
            if (at != null && beside.contains(place)) DayMapForm.rim,
          ])
            LayoutId(
              key: ValueKey((place, form)),
              id: (place, form),
              child: DayMapPlace(
                entries: _byPlace[place]!,
                photoSize: switch (form) {
                  .photo => photoSize,
                  .thumb => Size(spacing.step10, spacing.step8),
                  _ => null,
                },
                // Which half of the day it was is told where it begins and ends.
                isShort:
                    !widget.hasCard &&
                    place != _stops.first.at &&
                    place != _stops.last.at,
                isNamed: widget.hasCard && at == null,
                isCurrent: _byPlace[place]!.contains(entry),
                // The card says so where there is one.
                position:
                    form == .stay &&
                        !widget.hasCard &&
                        _byPlace[place]!.length > 1 &&
                        _byPlace[place]!.contains(entry)
                    ? context.messages.conflictPosition(
                        _byPlace[place]!.indexOf(entry!) + 1,
                        _byPlace[place]!.length,
                      )
                    : null,
                towards: form == .rim ? place - at! : null,
                // It is told of all of them, so all are to choose from.
                onTap: () => _pickOf(
                  _byPlace[place]!,
                  _standing.value.places[place]!.room.center,
                ),
              ),
            ),
        if (widget.hasCard && entry != null && entry.place == null)
          LayoutId(
            key: ValueKey(here),
            id: DayMapLayout.foot,
            child: DayFlightEntry(entry: entry, between: _around(entry)),
          ),
        if (at != null)
          LayoutId(
            key: ValueKey(here),
            id: DayMapLayout.card,
            // Once it is there: on the way it would run under the buttons.
            child: ListenableBuilder(
              listenable: _camera,
              builder: (context, child) {
                final shown = _camera.rest;
                return IgnorePointer(
                  ignoring: shown < 0.5,
                  child: Opacity(opacity: shown, child: child),
                );
              },
              child: DayFlightEntry(
                entry: entry!,
                isBelow: _isBelow(here),
                others: _byPlace[at]!,
                onChoose: () => _choose(
                  _byPlace[at]!,
                  MapGround.toScreen(at, _size, _camera.view),
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _go() {
    if (_size.isEmpty) return;
    _aim();
    if (MediaQuery.disableAnimationsOf(context)) {
      _ticker.stop();
      _camera.jump();
      _load();
    } else if (!_ticker.isActive) {
      _before = Duration.zero;
      _ticker.start();
    }
  }

  void _tick(Duration elapsed) {
    final seconds = (elapsed - _before).inMicroseconds / 1e6;
    _before = elapsed;
    if (!_camera.follow(math.min(seconds, 0.05))) _ticker.stop();
    _load();
  }

  MapMove _hold(Offset spot) {
    final held = _camera.view;
    return (at, levels) {
      _ticker.stop();
      _camera.hold(held, spot, at, levels, _size);
      _load();
      widget.onMove?.call();
    };
  }

  /// Around the entry it is at while that can be seen.
  void _zoomBy(double levels) {
    final here = widget.focus.value?.here;
    final at = _stops.firstWhereOrNull((it) => it.id == here)?.at;
    final dot = at == null ? null : MapGround.toScreen(at, _size, _camera.view);
    final spot = dot != null && (Offset.zero & _size).contains(dot)
        ? dot
        : _size.center(Offset.zero);
    _hold(spot)(spot, levels);
  }

  /// The entries of the dot at [spot], and of those that touch it.
  List<DayLogEntry> _entriesAt(Offset spot) {
    for (final MapEntry(key: place, value: (:room, :hasPhoto))
        in _standing.value.places.entries) {
      if (!room.contains(spot)) continue;
      final entries = _byPlace[place]!;
      // Where there is a photo it is what was tapped. The rest is behind the dot.
      return hasPhoto ? [DayMapPlace.photoOf(entries)!] : entries;
    }
    Offset place(DayMapStop stop) =>
        MapGround.toScreen(stop.at, _size, _camera.view);
    final nearest = _stops.isEmpty
        ? null
        : place(
            minBy(_stops, (stop) => (place(stop) - spot).distanceSquared)!,
          );
    if (nearest == null || (nearest - spot).distance > TapTargets.minimum / 2) {
      // A time is lower than a finger.
      final beside = _standing.value.places.entries.firstWhereOrNull(
        (it) =>
            !it.value.hasPhoto &&
            (it.value.room.center.dy - spot.dy).abs() <
                TapTargets.minimum / 2 &&
            it.value.room.left < spot.dx &&
            it.value.room.right > spot.dx,
      );
      return beside == null ? const [] : _byPlace[beside.key]!;
    }
    final ids = {
      for (final stop in _stops)
        if ((place(stop) - nearest).distance <
            context.designTokens.spacing.step4)
          stop.id,
    };
    return [
      for (final entry in widget.entries)
        if (ids.contains(entry.id)) entry,
    ];
  }

  /// Asks which is meant where there are several.
  void _tap(Offset spot) {
    final found = _entriesAt(spot);
    if (found.isNotEmpty) _pickOf(found, spot);
  }

  void _pickOf(List<DayLogEntry> among, Offset spot) =>
      among.length == 1 ? widget.onPick!(among.single) : _choose(among, spot);

  void _choose(List<DayLogEntry> among, Offset spot) {
    setState(() => _choices = {for (final entry in among) entry.id});
    _choice.open(position: spot);
  }

  void _hover(Offset? spot) {
    final isOnMap =
        spot != null && !(_standing.value.card?.contains(spot) ?? false);
    final found = isOnMap ? _entriesAt(spot) : const <DayLogEntry>[];
    widget.pointed?.value = found.firstOrNull;
    final isOnDot = found.isNotEmpty;
    if (isOnDot != _isOnDot) setState(() => _isOnDot = isOnDot);
  }

  void _load() {
    if (_size.isEmpty || _stops.isEmpty) return;
    final tiles = ref.read(mapTilesProvider(Theme.brightnessOf(context)));
    if (_tiles != tiles) _tiles?.leave(this);
    _tiles = tiles;
    tiles.want({
      // Where it goes to first. On a long way it rushes through its scales, which
      // nobody looks at.
      for (final view in [_camera.target, if (_camera.pace < 2) _camera.view])
        if (mapLevel(view, _size) case final level?)
          for (final (:tile, turn: _) in mapTilesIn(view, _size, level)) tile,
    }, by: this);
  }

  /// Once: whoever knows it is not to read it again.
  void _sayTwoFingers() {
    if (_twoFingers != null) return;
    setState(() {
      _twoFingers = Timer(const Duration(seconds: 3), () => setState(() {}));
    });
  }

  bool get _hasZoomButtons => widget.onMove != null && isDesktop;

  /// What stands on the map, where a name could not be read.
  List<Rect> _covered() {
    final spacing = context.designTokens.spacing;
    final Size(:width, :height) = _size;
    final button = math.min(
      MediaQuery.textScalerOf(context).scale(spacing.step13),
      width / 2,
    );
    return [
      // The buttons in the corners at the top, with their words.
      Rect.fromLTRB(0, 0, button, TapTargets.minimum),
      // The one back to the whole day, where it is not that.
      if (widget.focus.value case final focus?
          when focus.here != null || focus.isHeld)
        Rect.fromLTRB(width - button, 0, width, TapTargets.minimum),
      // The credit for the map.
      Rect.fromLTRB(
        width - spacing.step11 - spacing.step5,
        height - spacing.step5,
        width,
        height,
      ),
      if (_hasZoomButtons)
        Rect.fromLTRB(
          width - TapTargets.minimum,
          height - spacing.step5 - 2 * TapTargets.minimum,
          width,
          height,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.brightnessOf(context);
    final colors = MapColors.of(brightness);
    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(context.designTokens.radii.l),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(context.designTokens.radii.l),
            border: Border.all(
              color: context.designTokens.colors.decorative.level02,
            ),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              _resize(constraints.biggest);
              final spacing = context.designTokens.spacing;
              final ground = MapGround(
                tiles: ref.watch(mapTilesProvider(brightness)),
                outline: ref.watch(worldOutlineProvider).value,
                textScaler: MediaQuery.textScalerOf(context),
                colors: colors,
              );
              final map = Stack(
                fit: StackFit.expand,
                children: [
                  ValueListenableBuilder(
                    // Which buttons there are goes by it.
                    valueListenable: widget.focus,
                    builder: (context, _, _) => CustomPaint(
                      painter: DayMapPainter(
                        stops: _stops,
                        camera: _camera,
                        covered: _covered(),
                        standing: _standing,
                        ground: ground,
                      ),
                    ),
                  ),
                  if (widget.onMove != null)
                    DesignSystemContextMenuAnchor(
                      controller: _choice,
                      fitContent: true,
                      outlined: true,
                      consumeOutsideTap: true,
                      items: [
                        for (final entry in widget.entries.where(
                          (it) => _choices.contains(it.id),
                        ))
                          DesignSystemContextMenuItem(
                            label:
                                '${formatClock(context, entry.at)} · '
                                '${dayLogGist(context, entry)}',
                            icon: dayLogIcon(entry.kind),
                            isSelected: entry.id == widget.focus.value?.here,
                            onTap: () => widget.onPick!(entry),
                          ),
                      ],
                      builder: (context, {required toggle, required isOpen}) =>
                          MapGestureLayer(
                            hold: _hold,
                            isInPage: widget.isInPage,
                            onTap: widget.onPick == null ? null : _tap,
                            onOneFinger: _sayTwoFingers,
                            cursor: _isOnDot
                                ? SystemMouseCursors.click
                                : SystemMouseCursors.grab,
                          ),
                    ),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: MapCredit(colors: colors),
                  ),
                  if (widget.onPick != null)
                    ValueListenableBuilder(
                      valueListenable: widget.focus,
                      builder: (context, focus, _) => _places(focus),
                    ),
                  if (_twoFingers?.isActive ?? false)
                    IgnorePointer(
                      child: Center(
                        child: Semantics(
                          liveRegion: true,
                          child: MapPlate(
                            child: Padding(
                              padding: EdgeInsets.all(spacing.step3),
                              child: Text(
                                context.messages.dailyOsNextMapTwoFingers,
                                style: context
                                    .designTokens
                                    .typography
                                    .styles
                                    .body
                                    .bodySmall
                                    .copyWith(
                                      color: context
                                          .designTokens
                                          .colors
                                          .text
                                          .highEmphasis,
                                    ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (_hasZoomButtons)
                    Positioned(
                      right: 0,
                      bottom: spacing.step5,
                      child: MapZoomButtons(onZoom: _zoomBy),
                    ),
                  Align(
                    alignment: AlignmentDirectional.topStart,
                    child: MapPlateButton(
                      icon: LottiIcons.hidden,
                      label: context.messages.journalHideMapHint,
                      onPressed: () =>
                          ref.read(dayMapShownProvider.notifier).toggle(),
                    ),
                  ),
                ],
              );
              return widget.onPick == null
                  ? map
                  : MouseRegion(
                      onHover: (event) => _hover(event.localPosition),
                      onExit: (_) => _hover(null),
                      child: map,
                    );
            },
          ),
        ),
      ),
    );
  }
}

/// Brings a hidden [DayMap] back.
class ShowDayMapButton extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => DesignSystemButton(
    label: context.messages.journalShowMapHint,
    leadingIcon: LottiIcons.map,
    onPressed: () => ref.read(dayMapShownProvider.notifier).toggle(),
    variant: DesignSystemButtonVariant.secondary,
    size: DesignSystemButtonSize.dense,
  );
}

class DayMapPainter extends CustomPainter {
  new({
    required this.stops,
    required this.camera,
    required this.ground,
    this.covered = const [],
    this.standing = const AlwaysStoppedAnimation(
      (card: null, at: null, places: {}),
    ),
  }) : super(repaint: Listenable.merge([camera, ground.tiles, standing]));

  final List<DayMapStop> stops;
  final DayMapCamera camera;
  final MapGround ground;

  /// Kept free of names.
  final List<Rect> covered;
  final ValueListenable<DayMapStanding> standing;

  @override
  void paint(Canvas canvas, Size size) {
    final view = camera.view;
    ground.paint(canvas, size, view);
    Offset toScreen(Offset at) => MapGround.toScreen(at, size, view);

    final trail = [for (final stop in stops) toScreen(stop.at)];
    final (:card, :at, :places) = standing.value;
    final over = [
      ...covered,
      ?card,
      for (final (:room, hasPhoto: _) in places.values) room,
    ];
    _paintStems(canvas, {
      for (final MapEntry(:key, :value) in places.entries)
        // Not to one at the rim, which stands on the way to it.
        if (toScreen(key) case final dot
            when (Offset.zero & size).contains(dot))
          dot: value.room,
    });
    canvas.save();
    // Of a dot that the edge of the card cuts nothing is left.
    if (card != null) {
      final cut = ground.colors.tokens.spacing.step3;
      for (final stop in {for (final stop in stops) stop.at}) {
        final dot = toScreen(stop);
        if (stop != at &&
            !places.containsKey(stop) &&
            card.inflate(cut).contains(dot) &&
            !card.deflate(cut).contains(dot)) {
          canvas.clipPath(
            Path()
              ..fillType = PathFillType.evenOdd
              ..addRect(Offset.zero & size)
              ..addOval(Rect.fromCircle(center: dot, radius: cut)),
          );
        }
      }
    }
    final taken = [
      ...over,
      ...ground.paintTrail(canvas, trail, strong: camera.isOnLeg),
      ..._paintWays(canvas, trail, Offset.zero & size, over),
      // No name runs through the legs that are looked at.
      for (final (before, to) in trail.skip(1).indexed)
        if (camera.isOnLeg(before))
          for (var i = 0; i <= 32; i++)
            Rect.fromCircle(
              center: onWayOf(trail[before], to, i / 32),
              radius: ground.colors.tokens.spacing.step2,
            ),
    ];
    canvas.restore();
    if (camera.traveller case final at?) {
      ground.paintHere(canvas, toScreen(at), 1);
    } else {
      for (final spot in {for (final stop in stops) stop.at}) {
        final light = camera.lightOf(spot);
        if (light > 0) ground.paintHere(canvas, toScreen(spot), light);
      }
    }
    if (card != null && at != null) {
      _paintPointer(canvas, card, toScreen(at));
    }
    ground.paintNames(
      canvas,
      size,
      view,
      taken: taken,
      // While the map still moves, other names would come and go.
      shown: camera.rest,
    );
  }

  /// From a dot to what was recorded there, where that stands further off.
  void _paintStems(Canvas canvas, Map<Offset, Rect> places) {
    final tokens = ground.colors.tokens;
    for (final MapEntry(key: dot, value: room) in places.entries) {
      final end = Offset(
        dot.dx.clamp(room.left, room.right),
        dot.dy.clamp(room.top, room.bottom),
      );
      if ((end - dot).distance < tokens.spacing.step5) continue;
      // Of the plate, as the pointer of a card, and not a street.
      for (final (color, width) in [
        (tokens.colors.background.level02, tokens.spacing.step2),
        (tokens.colors.text.mediumEmphasis, BorderWidths.hairline),
      ]) {
        canvas.drawLine(
          dot,
          end,
          Paint()
            ..color = color
            ..strokeWidth = width,
        );
      }
    }
  }

  /// Which way the day went: an arrowhead halfway to each next place, or in the middle
  /// of what can be seen of the way there. Returns where they are.
  List<Rect> _paintWays(
    Canvas canvas,
    List<Offset> trail,
    Rect map,
    List<Rect> over,
  ) {
    final tokens = ground.colors.tokens;
    final head = tokens.spacing.step2;
    final color = tokens.colors.interactive.enabled;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = tokens.spacing.step1;
    final heads = <Rect>[];
    Rect headAt(Offset at) => Rect.fromCircle(center: at, radius: 2 * head);
    const parts = 64;
    final ways = [
      for (final (before, to) in trail.skip(1).indexed)
        [
          for (var i = 0; i <= parts; i++)
            onWayOf(trail[before], to, i / parts),
        ],
    ];
    for (final (before, to) in trail.skip(1).indexed) {
      final from = trail[before];
      if ((to - from).distance < tokens.spacing.step8) continue;
      final way = ways[before];
      // On another way it could be that one's.
      bool isAlone(int i) => !ways.any(
        (it) => it != way && it.any((at) => (at - way[i]).distance < 2 * head),
      );
      bool isSeen(int i) {
        final own = headAt(way[i]);
        return map.expandToInclude(own) == map &&
            !over.any(own.overlaps) &&
            // Off the dots at its ends.
            (way[i] - from).distance > 4 * head &&
            (way[i] - to).distance > 4 * head;
      }

      final halfway =
          [32, 26, 38, 22, 42].firstWhereOrNull(
            (i) => isSeen(i) && isAlone(i),
          ) ??
          parts ~/ 2;
      var (first, last) = (halfway, halfway);
      if (!isSeen(first)) {
        (first, last) = (0, 0);
        int? begin;
        for (var i = 1; i < parts; i++) {
          if (!isSeen(i)) {
            begin = null;
          } else if (i - (begin ??= i) > last - first) {
            (first, last) = (begin, i);
          }
        }
        if (first == last) continue;
      }
      final i = (first + last) ~/ 2;
      final middle = way[i];
      heads.add(headAt(middle));
      canvas
        ..save()
        ..translate(middle.dx, middle.dy)
        ..rotate((way[i + 1] - way[i - 1]).direction)
        ..drawPath(
          Path()
            ..moveTo(-head, -head)
            ..lineTo(0, 0)
            ..lineTo(-head, head),
          paint
            ..color = camera.isOnLeg(before)
                ? color
                : color.withValues(alpha: MapGround.faintLeg),
        )
        ..restore();
    }
    return heads;
  }

  /// From the card to its dot.
  void _paintPointer(Canvas canvas, Rect card, Offset dot) {
    final tokens = ground.colors.tokens;
    final half = tokens.spacing.step3;
    final edge = tokens.colors.decorative.level02;
    final isBelow = card.top > dot.dy;
    final from = isBelow ? card.top : card.bottom;
    // As far as the rim of it.
    final rim = isBelow ? tokens.spacing.step2 : -tokens.spacing.step2;
    final pointer = Path()
      ..moveTo(dot.dx - half, from)
      ..lineTo(dot.dx, dot.dy + rim)
      ..lineTo(dot.dx + half, from);
    canvas
      ..drawPath(
        pointer,
        Paint()
          ..color = tokens.colors.background.level02.withValues(
            alpha: camera.rest,
          ),
      )
      ..drawPath(
        pointer,
        Paint()
          ..color = edge.withValues(alpha: edge.a * camera.rest)
          ..style = PaintingStyle.stroke
          ..strokeWidth = BorderWidths.hairline,
      );
  }

  @override
  bool shouldRepaint(DayMapPainter oldDelegate) =>
      oldDelegate.stops != stops ||
      !listEquals(oldDelegate.covered, covered) ||
      oldDelegate.ground.tiles != ground.tiles ||
      oldDelegate.ground.outline != ground.outline ||
      oldDelegate.ground.colors != ground.colors ||
      oldDelegate.ground.textScaler != ground.textScaler;
}
