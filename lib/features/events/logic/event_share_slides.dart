import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/photo_chrome_tokens.dart';
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/logic/event_share_marks.dart';

/// Lays an [EventSummary] out as slides of 9 by 16: the cover, the map, the
/// report, and then each stop.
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

  EventSummaryPage _slide(List<EventSummaryMark> marks) => EventSummaryPage(
    size: eventSlideSize,
    ground: TunnelSceneHues.space,
    marks: [
      ...marks,
      if (summary.hasCredit)
        WordsMark(
          _words(
            credit,
            _tokens.typography.styles.others.caption.copyWith(
              color: _tokens.colors.text.mediumEmphasis,
            ),
          ),
          Offset(_spacing.step6, _bottom + _spacing.step3),
        ),
    ],
  );

  PhotoMark _full(EventSummaryPhoto photo) => PhotoMark(
    photo.id,
    _whole,
    alignment: photo.id == summary.cover?.id
        ? Alignment(summary.coverCropX * 2 - 1, 0)
        : Alignment.center,
  );

  /// Texts one under the other, that end at [_bottom].
  List<EventSummaryMark> _stack(List<(String, TextStyle, double gap)> texts) {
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
    final whenTop = _bottom - when.height;
    return _slide([
      if (summary.cover case final cover?) _full(cover),
      ShadeMark(_whole, _overPhoto),
      WordsMark(
        title,
        Offset(_spacing.step6, whenTop - _spacing.step3 - title.height),
      ),
      WordsMark(when, Offset(_spacing.step6, whenTop)),
    ]);
  }

  EventSummaryPage _map() {
    final placed = summary.placed;
    final row = NumberMark.least.height + _spacing.step2;
    final names = placed.length > _mostNames
        ? const <EventSummaryStop>[]
        : placed;
    final top = _bottom - names.length * row;
    return _slide([
      ...eventSummaryMap(
        placed,
        box: _whole,
        words: _words,
        brightness: Brightness.dark,
        low: eventSlideSize.height - top,
        credit: Alignment.topRight,
        creditInset: EdgeInsets.only(
          top: _spacing.step10,
          right: _spacing.step6,
        ),
      ),
      ShadeMark(
        _whole,
        _shade([
          (math.max(0, top / eventSlideSize.height - 0.12), 0),
          (math.min(1, top / eventSlideSize.height + 0.04), 0.92),
        ], TunnelSceneHues.space),
      ),
      for (final (index, stop) in names.indexed) ...[
        NumberMark(
          _words(
            '${stop.number}',
            eventSummaryNumberStyle(_tokens),
          ),
          Offset(
            _spacing.step6 + NumberMark.least.width / 2,
            top + index * row + NumberMark.least.height / 2,
          ),
          _tokens.colors.interactive.enabled,
        ),
        _beside(stop.name ?? stop.time, top + index * row),
      ],
    ]);
  }

  WordsMark _beside(String name, double top) {
    final indent = NumberMark.least.width + _spacing.step3;
    final words = _words(name, _small, width: _width - indent, maxLines: 1);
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
          ]),
        );
  }

  Iterable<EventSummaryPage> _stop(EventSummaryStop stop) sync* {
    final photos = [
      for (final photo in stop.photos)
        if (photo.id != summary.cover?.id) photo,
    ];
    // Three to a slide, but never one that is left alone.
    final sets = <List<EventSummaryPhoto>>[];
    for (var i = 0; i < photos.length;) {
      final left = photos.length - i;
      final count = left == 4 ? 2 : math.min(3, left);
      sets.add(photos.sublist(i, i + count));
      i += count;
    }
    final texts = stop.texts.isEmpty
        ? const <String>[]
        : _words.parts(
            stop.texts.join('\n\n'),
            _body,
            width: _width,
            height: _mostWords,
          );
    for (var i = 0; i < math.max(sets.length, texts.length); i++) {
      yield _slide([
        if (i < sets.length) ...[
          ..._photos(sets[i]),
          ShadeMark(_whole, _overPhoto),
        ] else
          ..._dimmed(photos.lastOrNull ?? summary.cover),
        ..._stack([
          (stop.name ?? stop.time, _heading, 0),
          if (stop.name != null) (stop.time, _small, 0),
          if (i < texts.length) (texts[i], _body, _spacing.step3),
        ]),
      ]);
    }
  }

  List<EventSummaryMark> _photos(List<EventSummaryPhoto> photos) {
    if (photos case [final photo]) return [_full(photo)];
    final gap = _spacing.step2;
    final Size(:width, :height) = eventSlideSize;
    final upper = photos.length == 2 ? (height - gap) / 2 : height * 0.59;
    final lower = Rect.fromLTRB(0, upper + gap, width, height);
    final half = (width - gap) / 2;
    return [
      PhotoMark(photos.first.id, Rect.fromLTWH(0, 0, width, upper)),
      if (photos.length == 2)
        PhotoMark(photos.last.id, lower)
      else ...[
        PhotoMark(photos[1].id, lower.topLeft & Size(half, lower.height)),
        PhotoMark(
          photos.last.id,
          Offset(half + gap, lower.top) & Size(half, lower.height),
        ),
      ],
    ];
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
