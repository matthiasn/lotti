import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/photo_chrome_tokens.dart';
import 'package:lotti/features/events/logic/event_map_flight.dart';
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/logic/event_share_marks.dart';
import 'package:lotti/features/events/logic/photo_way.dart';
import 'package:lotti/features/events/logic/photo_window.dart';

/// Lays an [EventSummary] out as the slides of a video of 9 by 16: the cover,
/// the map, the report, and then each stop, a photo at a time.
List<EventSummaryPage> eventSummarySlides(
  EventSummary summary, {
  required String credit,
}) => _Slides(summary, credit)._all();

class _Slides {
  new(this.summary, this.credit);

  final EventSummary summary;
  final String credit;
  final _words = EventSummaryWords(dsTokensDark);

  static final Rect _whole = Offset.zero & eventSlideSize;

  /// A photo moves past by at most this many times the width of a slide. What is
  /// still wider is cut.
  static const _mostSpare = 2.2;

  /// By so much of its width a photo moves in a second, unless there are so many
  /// that nobody would watch to the end.
  static const _speed = 0.28;
  static const _photoSeconds = 50.0;
  static const double _least = 2.6;
  static const double _most = 5;

  late final double _longest =
      (_photoSeconds /
              math.max(1, summary.stops.expand((it) => it.photos).length))
          .clamp(_least, _most);

  /// More stops than this are not listed under the map.
  static const _mostNames = 10;

  DsTokens get _tokens => _words.tokens;
  DsSpacing get _spacing => _tokens.spacing;
  double get _width => eventSlideSize.width - 2 * _spacing.step6;

  /// Where the words end. Apps draw their own buttons over the edges.
  double get _bottom => eventSlideSize.height - _spacing.step11;

  /// The most the words over a photo cover of it.
  static const double _mostWords = 260;

  TextStyle _white(TextStyle style) =>
      style.copyWith(color: PhotoNeutralGlass.glyph);
  TextStyle get _heading => _white(_tokens.typography.styles.heading.heading2);
  TextStyle get _small => _white(_tokens.typography.styles.body.bodySmall);
  TextStyle get _body => _white(_tokens.typography.styles.body.bodyMedium);

  List<EventSummaryPage> _all() => [
    _cover(),
    if (summary.hasMap) _map(),
    if (summary.report case final report?) ..._report(report),
    for (final stop in summary.stops) ..._stop(stop),
  ];

  var _isLeftwards = true;

  /// A slide that is up long enough for its [photo] to move past and for
  /// [toRead] to be read.
  EventSummaryPage _slide(
    List<EventSummaryMark> marks, {
    EventSummaryPhoto? photo,
    String toRead = '',
    double least = _least,
    EventSlideFlight? flight,
  }) {
    final Size(:width, :height) = eventSlideSize;
    final spare = photo == null
        ? 0.0
        : _even((height * photo.aspect - width).clamp(0, width * _mostSpare));
    if (spare > 0) _isLeftwards = !_isLeftwards;
    final words = _word.allMatches(toRead).length;
    final wayIn = photo?.detail == null
        ? null
        : _wayInto(photo!, marks, spare: _isLeftwards ? spare : 0, of: spare);
    return EventSummaryPage(
      size: eventSlideSize,
      ground: TunnelSceneHues.space,
      spare: spare,
      isLeftwards: spare > 0 && _isLeftwards,
      flight: flight ?? wayIn,
      seconds:
          (wayIn?.seconds ?? 0) +
          [
            least,
            math.min(_longest, spare / width / _speed + 0.8),
            math.min(12, words / 3.5 + 1),
          ].reduce(math.max),
      marks: [...marks, ?_credit],
    );
  }

  late final WordsMark? _credit = summary.hasCredit
      ? WordsMark(
          _words(
            credit,
            _tokens.typography.styles.others.caption.copyWith(
              color: _tokens.colors.text.mediumEmphasis,
            ),
          ),
          Offset(_spacing.step6, _bottom + _spacing.step3),
        )
      : null;

  /// Into the detail of a [photo] and out again, before its slide goes on as
  /// any other: what lies over the photo is gone while the detail is looked at.
  ///
  /// The slide moves past [of] units of the photo, and begins with [spare] of
  /// them on its left.
  EventSlideFlight _wayInto(
    EventSummaryPhoto photo,
    List<EventSummaryMark> marks, {
    required double spare,
    required double of,
  }) {
    final aspect = photo.wholeAspect;
    final full = marks.whereType<PhotoMark>().first;
    final seen = partInBox(
      photo.part,
      aspect: aspect,
      box: Size(eventSlideSize.width + of, eventSlideSize.height),
      alignment: full.alignment,
    );
    final unit = seen.width / (eventSlideSize.width + of);
    final way = PhotoWay(
      from: Rect.fromLTWH(
        seen.left + spare * unit,
        seen.top,
        eventSlideSize.width * unit,
        seen.height,
      ),
      to: photo.detail!,
      bounds: photo.part,
      aspect: aspect,
      box: eventSlideSize,
    );
    return (
      seconds: way.seconds,
      at: (time) {
        final over = 1 - way.closeness(time);
        return EventSummaryPage(
          size: eventSlideSize,
          ground: TunnelSceneHues.space,
          marks: [
            for (final mark in [...marks, ?_credit])
              switch (mark) {
                PhotoMark(:final id, :final box) => PhotoMark(
                  id,
                  box,
                  part: way.at(time),
                  isFlown: true,
                ),
                ShadeMark(:final box, :final gradient) => ShadeMark(
                  box,
                  gradient.scale(over),
                ),
                WordsMark(:final words, :final at) => WordsMark(
                  words,
                  at,
                  shown: over,
                ),
                _ => mark,
              },
          ],
        );
      },
    );
  }

  static final RegExp _word = RegExp(r'\S+');

  /// The encoder moves by two pixels at a time, of which there are three to a
  /// unit.
  static double _even(double units) => (units * 1.5).floor() / 1.5;

  PhotoMark _full(EventSummaryPhoto photo) => PhotoMark(
    photo.id,
    _whole,
    part: photo.part,
    alignment: photo.id == summary.cover?.id
        ? Alignment(summary.coverCropX * 2 - 1, 0)
        : Alignment.center,
  );

  /// Texts one under the other, that end at [_bottom].
  List<WordsMark> _stack(List<(String, TextStyle, double gap)> texts) {
    final laid = [
      for (final (text, style, gap) in texts)
        (_words(text, style, width: _width), gap),
    ];
    var top =
        _bottom - laid.fold<double>(0, (sum, it) => sum + it.$1.height + it.$2);
    return [
      for (final (words, gap) in laid)
        () {
          final mark = WordsMark(words, Offset(_spacing.step6, top + gap));
          top += gap + words.height;
          return mark;
        }(),
    ];
  }

  EventSummaryPage _cover() {
    // As much of a very long title as there is room for.
    final style = _white(_tokens.typography.styles.heading.heading1);
    final title = _words(summary.title, style, width: _width, maxLines: 6);
    final when = _words(summary.when, _small, width: _width, maxLines: 4);
    final said = _stack([
      if (summary.cover?.caption case final caption?)
        (caption, _small, _spacing.step3),
    ]);
    final whenTop =
        (said.isEmpty ? _bottom : said.single.box.top - _spacing.step3) -
        when.height;
    return _slide(
      [
        if (summary.cover case final cover?) _full(cover),
        ShadeMark(_whole, _overPhoto),
        WordsMark(
          title,
          Offset(_spacing.step6, whenTop - _spacing.step3 - title.height),
        ),
        WordsMark(when, Offset(_spacing.step6, whenTop)),
        ...said,
      ],
      photo: summary.cover,
      toRead: summary.cover?.caption ?? '',
      least: 3.4,
    );
  }

  EventSummaryPage _map() {
    final spots = eventSpots(summary.placed);
    final way = EventMapFlight(
      spots,
      whole: eventMapSight(spots, box: _whole, words: _words, low: _listed),
      closest: eventLeastSpan(_whole),
    );
    const settled = 0.4;
    return _slide(
      _mapMarks(),
      least: way.seconds + settled + 2.2,
      flight: (
        seconds: way.seconds + settled,
        // The names wait for the ground to stand: on the way they would jump
        // from place to place.
        at: (time) => _slide(
          _mapMarks(
            sight: way.at(time),
            names: ((time - way.seconds) / settled).clamp(0, 1),
          ),
        ),
      ),
    );
  }

  late final List<EventSummaryStop> _names = summary.placed.length > _mostNames
      ? const []
      : summary.placed;
  double get _row => NumberMark.least.height + _spacing.step2;

  /// How much of the map is under the list.
  double get _listed => eventSlideSize.height - _bottom + _names.length * _row;

  List<EventSummaryMark> _mapMarks({EventMapSight? sight, double names = 1}) {
    final top = eventSlideSize.height - _listed;
    final reached = sight?.reached ?? double.infinity;
    final map = eventSummaryMap(
      summary.placed,
      box: _whole,
      words: _words,
      brightness: Brightness.dark,
      low: _listed,
      credit: Alignment.topRight,
      creditInset: EdgeInsets.only(
        top: _spacing.step10,
        right: _spacing.step6,
      ),
      sight: sight,
      names: names,
      isFlown: true,
    );
    return [
      map.first,
      ShadeMark(
        _whole,
        _shade([
          (math.max(0, top / eventSlideSize.height - 0.12), 0),
          (math.min(1, top / eventSlideSize.height + 0.04), 0.92),
        ], TunnelSceneHues.space),
      ),
      ...map.skip(1),
      for (final (index, stop) in _names.indexed) ...[
        NumberMark(
          _words(
            '${stop.number}',
            eventSummaryNumberStyle(_tokens),
          ),
          Offset(
            _spacing.step6 + NumberMark.least.width / 2,
            top + index * _row + NumberMark.least.height / 2,
          ),
          _tokens.colors.interactive.enabled,
        ),
        _beside(
          stop.name ?? stop.time,
          top + index * _row,
          isReached: index <= reached + 0.1,
        ),
      ],
    ];
  }

  WordsMark _beside(String name, double top, {required bool isReached}) {
    final indent = NumberMark.least.width + _spacing.step3;
    final words = _words(
      name,
      isReached
          ? _small
          : _small.copyWith(color: _tokens.colors.text.mediumEmphasis),
      width: _width - indent,
      maxLines: 1,
    );
    return WordsMark(
      words,
      Offset(
        _spacing.step6 + indent,
        top + (NumberMark.least.height - words.height) / 2,
      ),
    );
  }

  /// A dark one, over the photo it is given.
  List<EventSummaryMark> _dimmed(EventSummaryPhoto? photo) => [
    if (photo != null) ...[
      _full(photo),
      ShadeMark(
        _whole,
        _shade([(0, 0.72), (1, 0.72)], TunnelSceneHues.space),
      ),
    ],
  ];

  Iterable<EventSummaryPage> _report(String report) {
    final style = _white(
      _tokens.typography.styles.heading.heading3,
    ).copyWith(fontWeight: _tokens.typography.weight.regular);
    final behind = summary.stops.reversed
        .expand((it) => it.photos.reversed)
        .firstOrNull;
    return _words
        .parts(
          report,
          style,
          width: _width,
          height: _bottom - _spacing.step11,
        )
        .map(
          (part) => _slide([
            ..._dimmed(behind),
            ..._stack([(part, style, 0)]),
          ], toRead: part),
        );
  }

  Iterable<EventSummaryPage> _stop(EventSummaryStop stop) sync* {
    final photos = [
      for (final photo in stop.photos)
        if (photo.id != summary.cover?.id) photo,
    ];
    final texts = stop.texts.isEmpty
        ? const <String>[]
        : _words.parts(
            stop.texts.join('\n\n'),
            _body,
            width: _width,
            height: _mostWords,
          );
    for (var i = 0; i < math.max(photos.length, texts.length); i++) {
      final photo = i < photos.length ? photos[i] : null;
      final time = photo == null || photo.time.isEmpty ? stop.time : photo.time;
      final text = i < texts.length ? texts[i] : null;
      yield _slide(
        [
          if (photo != null) ...[
            _full(photo),
            ShadeMark(_whole, _overPhoto),
          ] else
            ..._dimmed(photos.lastOrNull ?? summary.cover),
          ..._stack([
            (stop.name ?? time, _heading, 0),
            if (stop.name != null) (time, _small, 0),
            if (text != null) (text, _body, _spacing.step3),
            if (photo?.caption case final caption?)
              (caption, _small, _spacing.step3),
          ]),
        ],
        photo: photo,
        toRead: '${text ?? ''} ${photo?.caption ?? ''}',
      );
    }
  }

  static final Gradient _overPhoto = _shade(const [
    (0, 0.28),
    (0.26, 0),
    (0.46, 0),
    (0.82, 0.82),
  ], PhotoScrim.color);

  static Gradient _shade(List<(double, double)> steps, Color color) =>
      LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: [for (final (stop, _) in steps) stop],
        colors: [
          for (final (_, alpha) in steps) color.withValues(alpha: alpha),
        ],
      );
}
