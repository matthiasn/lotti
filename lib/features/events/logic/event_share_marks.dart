import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/map/world_outline.dart';

/// A slide is as wide by its height as a phone held upright.
const Size eventSlideSize = Size(360, 640);

/// A page or a slide of a shared event: its marks, painted in order.
@immutable
class EventSummaryPage {
  const new({
    required this.size,
    required this.ground,
    required this.marks,
    this.seconds = 0,
    this.spare = 0,
    this.isLeftwards = false,
  });

  final Size size;
  final Color ground;
  final List<EventSummaryMark> marks;

  /// How long a slide is shown.
  final double seconds;

  /// How much wider than a slide its photo is: it moves past by that much, for
  /// all of it to be seen, and [isLeftwards] says from which side.
  final double spare;
  final bool isLeftwards;

  Iterable<PhotoMark> get photos => marks.whereType<PhotoMark>();
  Iterable<MapMark> get maps => marks.whereType<MapMark>();

  /// What moves of a slide, at its whole width. Without [spare] that is all of
  /// it, standing still.
  EventSummaryPage get back => spare == 0
      ? this
      : EventSummaryPage(
          size: Size(size.width + spare, size.height),
          ground: ground,
          marks: [
            for (final mark in marks)
              if (mark case PhotoMark(:final id, :final box))
                PhotoMark(id, _wider(box))
              else if (mark case ShadeMark(:final box, :final gradient))
                ShadeMark(_wider(box), gradient),
          ],
        );

  Rect _wider(Rect box) =>
      Rect.fromLTRB(box.left, box.top, box.right + spare, box.bottom);

  /// What stands still over it.
  EventSummaryPage? get front => spare == 0
      ? null
      : EventSummaryPage(
          size: size,
          ground: ground.withValues(alpha: 0),
          marks: [
            for (final mark in marks)
              if (mark is! PhotoMark && mark is! ShadeMark) mark,
          ],
        );
}

sealed class EventSummaryMark {
  const new();

  /// The same one further on by [by].
  EventSummaryMark moved(Offset by);
}

/// A photo that fills [box], cut where it has another shape.
class PhotoMark extends EventSummaryMark {
  const new(
    this.id,
    this.box, {
    this.radius = 0,
    this.alignment = Alignment.center,
  });

  final String id;
  final Rect box;
  final double radius;
  final Alignment alignment;

  @override
  PhotoMark moved(Offset by) =>
      PhotoMark(id, box.shift(by), radius: radius, alignment: alignment);
}

class WordsMark extends EventSummaryMark {
  const new(this.words, this.at);

  final TextPainter words;
  final Offset at;

  Rect get box => at & words.size;

  @override
  WordsMark moved(Offset by) => WordsMark(words, at + by);
}

/// Darkens what is under words.
class ShadeMark extends EventSummaryMark {
  const new(this.box, this.gradient);

  final Rect box;
  final Gradient gradient;

  @override
  ShadeMark moved(Offset by) => ShadeMark(box.shift(by), gradient);
}

/// The number of a stop in a circle, or those of several in one that is wider.
class NumberMark extends EventSummaryMark {
  const new(this.words, this.centre, this.color);

  final TextPainter words;
  final Offset centre;
  final Color color;

  static const Size least = Size.square(24);

  Rect get box => Rect.fromCenter(
    center: centre,
    width: math.max(least.width, words.width + least.width / 2),
    height: least.height,
  );

  @override
  NumberMark moved(Offset by) => NumberMark(words, centre + by, color);
}

/// The way from stop to stop on a map. The numbers on it are marks of their
/// own, over it.
class MapMark extends EventSummaryMark {
  const new({
    required this.box,
    required this.view,
    required this.trail,
    required this.brightness,
    this.radius = 0,
    this.taken = const [],
  });

  final Rect box;
  final MapView view;

  /// In the units of the page.
  final List<Offset> trail;
  final Brightness brightness;
  final double radius;

  /// Where something else is over the map, so that no name is put there.
  final List<Rect> taken;

  @override
  MapMark moved(Offset by) => MapMark(
    box: box.shift(by),
    view: view,
    trail: [for (final at in trail) at + by],
    brightness: brightness,
    radius: radius,
    taken: [for (final box in taken) box.shift(by)],
  );
}

/// Texts laid out for a page, each only once: the same ones are measured for
/// every arrangement that is tried.
class EventSummaryWords {
  new(this.tokens);

  final DsTokens tokens;
  final Map<(String, TextStyle, double, int?), TextPainter> _known = {};

  TextPainter call(
    String text,
    TextStyle style, {
    double width = double.infinity,
    int? maxLines,
  }) => _known.putIfAbsent(
    (text, style, width, maxLines),
    () => TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: maxLines,
      ellipsis: maxLines == null ? null : '…',
    )..layout(maxWidth: width),
  );

  static final RegExp _sentenceEnd = RegExp(r'[.!?…]\s|\n');

  /// [text] in as many parts as it takes for none to be higher than [height].
  /// Nothing of it is lost.
  List<String> parts(
    String text,
    TextStyle style, {
    required double width,
    required double height,
  }) {
    if (text.length < 2 || call(text, style, width: width).height <= height) {
      return [text];
    }
    final middle = text.length ~/ 2;
    // Rather after a sentence, if one ends about there.
    final sentence = _sentenceEnd
        .allMatches(text)
        .map((match) => match.end)
        .where((end) => (end - middle).abs() < middle / 2)
        .fold<int?>(
          null,
          (best, end) =>
              best == null || (end - middle).abs() < (best - middle).abs()
              ? end
              : best,
        );
    final space = text.lastIndexOf(RegExp(r'\s'), middle);
    var cut = sentence ?? (space > 0 ? space : middle);
    // Never through the middle of an emoji.
    if ((text.codeUnitAt(cut) & 0xFC00) == 0xDC00) cut--;
    if (cut == 0) return [text];
    return [
      for (final half in [text.substring(0, cut), text.substring(cut)])
        if (half.trim() case final words when words.isNotEmpty)
          ...parts(words, style, width: width, height: height),
    ];
  }
}

/// Closer up than this the streets are too coarse to look at.
const _closest = 8e6;

/// The map of the [placed] stops in a [box], with their numbers, and in the corner
/// at [credit] who it is from. The lowest [low] of it stay clear. With [hasNames]
/// the names of the stops are there instead of those of the streets.
List<EventSummaryMark> eventSummaryMap(
  List<EventSummaryStop> placed, {
  required Rect box,
  required EventSummaryWords words,
  required Brightness brightness,
  double radius = 0,
  double low = 0,
  Alignment credit = Alignment.bottomRight,
  EdgeInsets creditInset = EdgeInsets.zero,
  bool hasNames = false,
}) {
  final DsTokens(:colors, :spacing, :typography) = words.tokens;
  final spots = placesOnMap([
    for (final EventSummaryStop(:place!) in placed)
      (latitude: place.latitude, longitude: place.longitude),
  ]);
  final seen = [
    ...spots,
    for (final (before, spot) in spots.skip(1).indexed)
      topOfWay(spots[before], spot),
  ];
  final bounds = seen
      .map((at) => at & Size.zero)
      .reduce((a, b) => a.expandToInclude(b));
  final inset = NumberMark.least.width + spacing.step2;
  final scale = [
    _closest,
    (box.width - 2 * inset) / bounds.width,
    (box.height - low - 2 * inset) / bounds.height,
  ].reduce(math.min);
  final view = (
    centre: bounds.center.translate(0, low / 2 / scale),
    span: box.shortestSide / scale,
  );
  final trail = [
    for (final spot in spots) box.center + (spot - view.centre) * scale,
  ];
  // Several at one place share a mark: one over the other would hide it.
  final numbers = <Offset, List<int>>{};
  for (final (index, at) in trail.indexed) {
    (numbers[at] ??= []).add(placed[index].number!);
  }
  final caption = typography.styles.others.caption;
  final by = words(
    '© OpenStreetMap',
    caption.copyWith(color: colors.text.mediumEmphasis),
  );
  final creditBox = credit.inscribe(
    by.size,
    creditInset.deflateRect(box).deflate(spacing.step2),
  );
  final dots = [
    for (final MapEntry(key: at, value: some) in numbers.entries)
      NumberMark(
        words(some.join(', '), eventSummaryNumberStyle(words.tokens)),
        at,
        colors.interactive.enabled,
      ),
  ];
  final names = <WordsMark>[
    if (hasNames)
      ..._namesOnMap(placed, numbers, dots, trail, box, creditBox, words),
  ];
  return [
    MapMark(
      box: box,
      view: view,
      trail: trail,
      brightness: brightness,
      radius: radius,
      taken: [
        if (names.isNotEmpty) box,
        creditBox,
        if (low > 0)
          Rect.fromLTRB(box.left, box.bottom - low, box.right, box.bottom),
        for (final dot in dots) dot.box.inflate(spacing.step1),
      ],
    ),
    ...names,
    ...dots,
    WordsMark(by, creditBox.topLeft),
  ];
}

/// What the stops at the [dots] are called, each on the side of its dot where
/// the way does not run through it.
Iterable<WordsMark> _namesOnMap(
  List<EventSummaryStop> placed,
  Map<Offset, List<int>> numbers,
  List<NumberMark> dots,
  List<Offset> trail,
  Rect box,
  Rect creditBox,
  EventSummaryWords words,
) sync* {
  final DsTokens(:colors, :spacing, :typography) = words.tokens;
  final way = [
    for (final (before, at) in trail.skip(1).indexed)
      for (var i = 0; i <= 40; i++) onWayOf(trail[before], at, i / 40),
  ];
  final taken = [creditBox, for (final dot in dots) dot.box];
  for (final dot in dots) {
    final called = [
      for (final EventSummaryStop(:number, :name) in placed)
        if (numbers[dot.centre]!.contains(number)) ?name,
    ].join(', ');
    if (called.isEmpty) continue;
    final name = words(
      called,
      typography.styles.body.bodySmall.copyWith(
        color: colors.text.highEmphasis,
        fontWeight: typography.weight.semiBold,
        // Off the streets.
        shadows: [
          for (var i = 0; i < 4; i++)
            Shadow(
              color: colors.background.level01,
              blurRadius: spacing.step2,
            ),
        ],
      ),
      width: box.width / 3,
      maxLines: 1,
    );
    final far = (dot.box.size + Offset(name.width, name.height)) / 2;
    WordsMark? best;
    var least = 1 << 30;
    for (final (x, y) in const [
      (1, 0),
      (-1, 0),
      (0, 1),
      (0, -1),
      (1, 1),
      (-1, 1),
      (1, -1),
      (-1, -1),
    ]) {
      final mark = WordsMark(
        name,
        dot.centre +
            Offset(
              x * (far.width + (y == 0 ? spacing.step2 : -spacing.step3)),
              y * far.height,
            ) -
            name.size.center(Offset.zero),
      );
      if (box.expandToInclude(mark.box) != box ||
          taken.any(mark.box.overlaps)) {
        continue;
      }
      final crossed = way.where(mark.box.inflate(1).contains).length;
      if (crossed < least) {
        least = crossed;
        best = mark;
      }
    }
    if (best == null) continue;
    taken.add(best.box);
    yield best;
  }
}

TextStyle eventSummaryNumberStyle(DsTokens tokens) =>
    tokens.typography.styles.others.caption.copyWith(
      color: tokens.colors.text.onInteractiveAlert,
      fontWeight: tokens.typography.weight.bold,
      letterSpacing: 0,
    );
