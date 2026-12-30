import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flutter/widgets.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/photo_chrome_tokens.dart';
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/logic/event_share_marks.dart';

/// What the app itself writes on a page.
typedef EventSummaryLabels = ({
  String credit,
  String Function(int page, int pages) pageOf,
});

/// Lays an [EventSummary] out on A4 paper: on one page if it can be, and on as
/// few as it takes if not.
///
/// A page is 1.4 units to a point, which makes the app's own text sizes those
/// of a printed page: its body text is 10 pt. Stops are read down the first
/// column and then the second.
class EventSummaryPaper {
  new(this.summary, this.labels, {EventSummaryWords? words})
    : _words = words ?? EventSummaryWords(dsTokensLight) {
    final report = summary.report;
    if (report == null) return;
    // A long report would push everything else off the page, so it is set in
    // the columns like the stops.
    _isReportLong =
        _words(report, _lead, width: _width).height > _mostReportHeight;
  }

  final EventSummary summary;
  final EventSummaryLabels labels;
  final EventSummaryWords _words;
  bool _isReportLong = false;

  static const Size size = Size(833, 1178);

  // How high a photo can get, and the parts of the head, for each of the three
  // sizes a page is tried in.
  static const List<double> _tallestPhoto = [364, 280, 238];
  static const List<double> _lowestLimit = [210, 148, 106];
  static const List<double> _coverHeight = [378, 308, 245];
  static const List<double> _mapHeight = [196, 170, 140];
  static const List<double> _mapHeightAlone = [322, 252, 190];
  static const double _step = 7;

  /// Below this a photo in a row shows nothing any more.
  static const double _leastRow = 70;
  static const double _mostReportHeight = 300;

  /// Six fill two rows of a column, or three.
  static const int _photosToAPart = 6;

  DsTokens get _tokens => _words.tokens;
  DsSpacing get _spacing => _tokens.spacing;
  double get _margin => _spacing.step9;
  double get _gutter => _spacing.step6;
  double get _stopGap => _spacing.step6;
  double get _photoGap => _spacing.step2;
  double get _width => size.width - 2 * _margin;
  double get _column => (_width - _gutter) / 2;

  /// Where the stops end, over the foot.
  double get _bottom => size.height - _margin - _spacing.step6;

  TextStyle _ink(TextStyle style, [Color? color]) =>
      style.copyWith(color: color ?? _tokens.colors.text.highEmphasis);
  TextStyle get _lead => _ink(_tokens.typography.styles.body.bodyMedium);
  TextStyle get _body => _ink(_tokens.typography.styles.body.bodySmall);
  TextStyle get _name => _ink(_tokens.typography.styles.subtitle.subtitle1);
  TextStyle get _quiet => _ink(
    _tokens.typography.styles.others.caption,
    _tokens.colors.text.mediumEmphasis,
  );

  /// What is under the head. The cover is not shown twice, but a stop that has
  /// nothing else keeps its line while its dot is on the map.
  late final List<EventSummaryStop> _stops = [
    if (_isReportLong)
      EventSummaryStop(
        texts: summary.report!.split(RegExp(r'\n\s*\n')),
        isContinued: true,
      ),
    for (final stop in summary.stops)
      if (stop.copyWith(
            photos: [
              for (final photo in stop.photos)
                if (photo.id != summary.cover?.id) photo,
            ],
          )
          case final rest
          when summary.hasMap && rest.place != null ||
              rest.photos.isNotEmpty ||
              rest.texts.isNotEmpty)
        rest,
  ];

  late final List<EventSummaryPage> pages = _pages();

  /// How many photos fewer would fit on one page, taken from the stops with
  /// the most of them. Null when it fits, or cannot be made to.
  late final int? photosTooMany = _photosTooMany();

  List<EventSummaryPage> _pages() {
    final fit = _fitOnePage();
    final marks = fit == null ? _flow() : [_onePage(fit)];
    return [
      for (final (index, page) in marks.indexed)
        EventSummaryPage(
          size: size,
          ground: _tokens.colors.background.level01,
          marks: [...page, ..._foot(index + 1, marks.length)],
        ),
    ];
  }

  List<EventSummaryMark> _foot(int page, int pages) {
    final top = _bottom + _spacing.step4;
    final number = _words(labels.pageOf(page, pages), _quiet);
    return [
      if (summary.hasCredit)
        WordsMark(_words(labels.credit, _quiet), Offset(_margin, top)),
      if (pages > 1)
        WordsMark(number, Offset(size.width - _margin - number.width, top)),
    ];
  }

  // The head.

  _Head _head(int size, {double grow = 0}) {
    final marks = <EventSummaryMark>[];
    final report = _isReportLong ? null : summary.report;
    final cover = summary.cover;
    final double top;
    if (cover != null) {
      final box =
          Offset.zero &
          Size(EventSummaryPaper.size.width, _coverHeight[size] + grow);
      marks.addAll([
        PhotoMark(
          cover.id,
          box,
          // People and roofs are rather at the top of a photo.
          alignment: Alignment(summary.coverCropX * 2 - 1, -0.8),
        ),
        ShadeMark(box, _coverShade),
        ..._title(
          (height) => box.bottom - _spacing.step6 - height,
          PhotoNeutralGlass.glyph,
          PhotoNeutralGlass.glyph,
        ).marks,
      ]);
      top = box.bottom + _spacing.step6;
    } else {
      final title = _title(
        (_) => _margin,
        _tokens.colors.text.highEmphasis,
        _tokens.colors.text.mediumEmphasis,
      );
      marks.addAll(title.marks);
      top = _margin + title.height + _spacing.step5;
    }
    if (report != null && summary.hasMap && cover != null) {
      final words = _words(report, _lead, width: _column);
      final height = math.max(_mapHeight[size], words.height);
      marks
        ..add(WordsMark(words, Offset(_margin, top)))
        ..addAll(
          _map(
            Rect.fromLTWH(_margin + _column + _gutter, top, _column, height),
          ),
        );
      return (marks: marks, bottom: top + height + _stopGap);
    }
    var bottom = top;
    if (report != null) {
      final words = _words(report, _lead, width: _width);
      marks.add(WordsMark(words, Offset(_margin, bottom)));
      bottom += words.height + _stopGap;
    }
    if (summary.hasMap) {
      final height = cover == null
          ? _mapHeightAlone[size] + grow
          : _mapHeight[size];
      marks.addAll(_map(Rect.fromLTWH(_margin, bottom, _width, height)));
      bottom += height + _stopGap;
    }
    return (marks: marks, bottom: bottom);
  }

  List<EventSummaryMark> _map(Rect box) => eventSummaryMap(
    summary.placed,
    box: box,
    words: _words,
    brightness: Brightness.light,
    radius: _tokens.radii.s,
  );

  _Block _title(
    double Function(double height) top,
    Color color,
    Color whenColor,
  ) {
    final title = _words(
      summary.title,
      _ink(_tokens.typography.styles.heading.heading1, color),
      width: _width,
      maxLines: 3,
    );
    final when = _words(
      summary.when,
      _ink(_tokens.typography.styles.body.bodySmall, whenColor),
      width: _width,
      maxLines: 2,
    );
    final height = title.height + _spacing.step2 + when.height;
    final at = Offset(_margin, top(height));
    return (
      height: height,
      gap: 0,
      marks: [
        WordsMark(title, at),
        WordsMark(when, at.translate(0, title.height + _spacing.step2)),
      ],
    );
  }

  // The stops.

  /// The heading and the words of a [stop]. In a [narrow] one the time is under
  /// the name rather than beside it.
  _Block _wordsOf(EventSummaryStop stop, double width, {bool narrow = false}) {
    final marks = <EventSummaryMark>[];
    var height = 0.0;
    if (!stop.isContinued) {
      final number = stop.number;
      final indent = number == null
          ? 0.0
          : NumberMark.least.width + _spacing.step3;
      if (number != null) {
        marks.add(
          NumberMark(
            _words('$number', eventSummaryNumberStyle(_tokens)),
            NumberMark.least.center(Offset.zero),
            _tokens.colors.interactive.enabled,
          ),
        );
      }
      final time = stop.name == null ? null : _words(stop.time, _quiet);
      final isBeside = time != null && !narrow;
      final name = _words(
        stop.name ?? stop.time,
        _name,
        width: width - indent - (isBeside ? time.width + _spacing.step3 : 0),
      );
      marks.add(WordsMark(name, Offset(indent, 0)));
      height = name.height;
      if (isBeside) {
        marks.add(
          WordsMark(
            time,
            Offset(
              width - time.width,
              name.computeDistanceToActualBaseline(TextBaseline.alphabetic) -
                  time.computeDistanceToActualBaseline(TextBaseline.alphabetic),
            ),
          ),
        );
      } else if (time != null) {
        marks.add(WordsMark(time, Offset(indent, height)));
        height += time.height;
      }
    }
    for (final text in stop.texts) {
      if (height > 0) height += _spacing.step2;
      final words = _words(text, _body, width: width);
      marks.add(WordsMark(words, Offset(0, height)));
      height += words.height;
    }
    return (height: height, gap: _gapOver(stop), marks: marks);
  }

  final Map<EventSummaryStop, List<List<List<EventSummaryPhoto>>>> _rows = {};

  static double _aspects(List<EventSummaryPhoto> photos) =>
      photos.map((photo) => photo.aspect).sum;

  double _heightOf(List<EventSummaryPhoto> row, double width) =>
      (width - _photoGap * (row.length - 1)) / _aspects(row);

  /// A [stop] that is [width] wide, with no photo higher than [limit] unless a
  /// row would get lower than [_leastRow].
  _Block _block(EventSummaryStop stop, double limit, double width) {
    final photos = stop.photos;
    final words = _wordsOf(stop, width);
    if (photos.isEmpty) return words;
    final gap = words.height == 0 ? 0.0 : _spacing.step3;
    final arrangements = _rows[stop] ??= photoRows(photos);
    for (var count = photos.length; count > 0; count--) {
      var rows = arrangements[count - 1];
      if (rows.any((row) => _heightOf(row, width) > limit)) continue;
      if (count < photos.length &&
          rows.any((row) => _heightOf(row, width) < _leastRow)) {
        rows = arrangements[count];
      }
      final marks = [...words.marks];
      var top = words.height + gap;
      for (final row in rows) {
        final height = _heightOf(row, width);
        marks.addAll(_row(row, Offset(0, top), height));
        top += height + _photoGap;
      }
      return (height: top - _photoGap, gap: words.gap, marks: marks);
    }
    // Too high across the whole column: they go beside the words.
    final gaps = _photoGap * (photos.length - 1);
    final share = words.height == 0 ? 1 : 0.54;
    final height = math.min(limit, (width * share - gaps) / _aspects(photos));
    final taken = height * _aspects(photos) + gaps;
    final beside = _wordsOf(
      stop,
      width - taken - _spacing.step4,
      narrow: true,
    );
    return (
      height: math.max(height, beside.height),
      gap: words.gap,
      marks: [
        ...beside.marks,
        ..._row(photos, Offset(width - taken, 0), height),
      ],
    );
  }

  Iterable<EventSummaryMark> _row(
    List<EventSummaryPhoto> row,
    Offset at,
    double height,
  ) sync* {
    var left = at.dx;
    for (final (:id, :aspect) in row) {
      yield PhotoMark(
        id,
        Rect.fromLTWH(left, at.dy, aspect * height, height),
        radius: _tokens.radii.xs,
      );
      left += aspect * height + _photoGap;
    }
  }

  double _tall(List<_Block> blocks) =>
      blocks.map((block) => block.height).sum +
      blocks.skip(1).map((block) => block.gap).sum;

  double _gapOver(EventSummaryStop stop) =>
      stop.isContinued ? _spacing.step2 : _stopGap;

  /// Where the second column begins so that both are about as long.
  int _cut(List<_Block> blocks) {
    var best = blocks.length;
    var least = _tall(blocks);
    for (var i = 1; i < blocks.length; i++) {
      final height = math.max(
        _tall(blocks.sublist(0, i)),
        _tall(blocks.sublist(i)),
      );
      if (height < least) {
        least = height;
        best = i;
      }
    }
    return best;
  }

  _Fit? _fitOnePage() {
    final width = _stops.length > 1 ? _column : _width;
    for (var size = 0; size < _tallestPhoto.length; size++) {
      final top = _head(size).bottom;
      for (
        var limit = _tallestPhoto[size];
        limit >= _lowestLimit[size];
        limit -= _step
      ) {
        final blocks = [for (final stop in _stops) _block(stop, limit, width)];
        final cut = _cut(blocks);
        final columns = [blocks.sublist(0, cut), blocks.sublist(cut)];
        final used = columns.map(_tall).max;
        if (top + used > _bottom) continue;
        final stops = [_stops.sublist(0, cut), _stops.sublist(cut)];
        return (
          size: size,
          // The shorter column can have larger photos.
          columns: [
            for (final (index, column) in columns.indexed)
              _grown(column, stops[index], limit, width, used),
          ],
          left: _bottom - top - used,
        );
      }
    }
    return null;
  }

  List<_Block> _grown(
    List<_Block> column,
    List<EventSummaryStop> stops,
    double from,
    double width,
    double room,
  ) {
    var best = column;
    for (var limit = from; limit <= _tallestPhoto.first; limit += _step) {
      final next = [for (final stop in stops) _block(stop, limit, width)];
      final height = _tall(next);
      if (height <= room && height > _tall(best)) best = next;
    }
    return best;
  }

  List<EventSummaryMark> _onePage(_Fit fit) {
    // What is left over goes to the head first, then between the stops.
    final head = _head(fit.size, grow: math.min(fit.left * 0.7, 98));
    return [
      ...head.marks,
      ..._columns(fit.columns, head.bottom, _bottom - head.bottom),
    ];
  }

  /// The [columns] from [top] on, spread a little over the [room] they have.
  Iterable<EventSummaryMark> _columns(
    List<List<_Block>> columns,
    double top,
    double room,
  ) sync* {
    for (final (index, column) in columns.indexed) {
      final stops = column.skip(1).where((it) => it.gap == _stopGap).length;
      final spare = (room - _tall(column)) / math.max(1, stops);
      final wider = spare.clamp(0, _stopGap);
      var at = Offset(_margin + index * (_column + _gutter), top);
      for (final (place, (:height, :gap, :marks)) in column.indexed) {
        if (place > 0) {
          at = at.translate(0, gap == _stopGap ? gap + wider : gap);
        }
        yield* marks.map((mark) => mark.moved(at));
        at = at.translate(0, height);
      }
    }
  }

  // More than one page.

  /// Over as few pages as it takes, and on those the photos as large as they
  /// can be.
  List<List<EventSummaryMark>> _flow() {
    List<List<EventSummaryMark>>? best;
    for (var limit = 280.0; limit >= 112; limit -= 2 * _step) {
      final pages = _flowWith(limit);
      if (best == null || pages.length < best.length) best = pages;
    }
    return best!;
  }

  List<List<EventSummaryMark>> _flowWith(double limit) {
    final head = _head(1);
    final blocks = [
      for (final stop in _stops)
        for (final part in _parts(stop, limit)) _block(part, limit, _column),
    ];
    final pages = <List<EventSummaryMark>>[];
    var next = 0;
    while (next < blocks.length) {
      final top = pages.isEmpty ? head.bottom : _margin;
      final columns = <List<_Block>>[[], []];
      for (final column in columns) {
        while (next < blocks.length &&
            (top + _tall([...column, blocks[next]]) <= _bottom ||
                column.isEmpty && pages.isNotEmpty)) {
          column.add(blocks[next++]);
        }
      }
      final isLast = next == blocks.length;
      final all = columns.flattened.toList();
      final cut = isLast ? _cut(all) : columns.first.length;
      pages.add([
        if (pages.isEmpty) ...head.marks,
        ..._columns(
          [all.sublist(0, cut), all.sublist(cut)],
          top,
          isLast ? 0 : _bottom - top,
        ),
      ]);
    }
    return pages;
  }

  /// A [stop] in pieces that go on from one column to the next. Only one that is
  /// longer than a whole column is divided, and a long report, which fills up
  /// the first page.
  Iterable<EventSummaryStop> _parts(
    EventSummaryStop stop,
    double limit,
  ) sync* {
    final room = _bottom - _margin;
    final isReport = stop.isContinued && stop.photos.isEmpty;
    if (!isReport && _block(stop, limit, _column).height <= room) {
      yield stop;
      return;
    }
    var isContinued = stop.isContinued;
    EventSummaryStop next({
      List<String> texts = const [],
      List<EventSummaryPhoto> photos = const [],
    }) {
      final part = stop.copyWith(
        texts: texts,
        photos: photos,
        isContinued: isContinued,
      );
      isContinued = true;
      return part;
    }

    for (final text in stop.texts) {
      yield* _words
          .parts(text, _body, width: _column, height: room / 5)
          .map((part) => next(texts: [part]));
    }
    for (final photos in stop.photos.slices(_photosToAPart)) {
      yield next(photos: photos);
    }
  }

  int? _photosTooMany() {
    if (pages.length == 1) return null;
    final fewer = <EventSummary>[];
    var stops = summary.stops;
    while (true) {
      final most = stops
          .where((stop) => stop.photos.any((it) => it.id != summary.cover?.id))
          .sorted((a, b) => b.photos.length.compareTo(a.photos.length))
          .firstOrNull;
      if (most == null) break;
      final last = most.photos.lastWhere((it) => it.id != summary.cover?.id);
      stops = [
        for (final stop in stops)
          if (stop == most)
            stop.copyWith(
              photos: stop.photos.where((it) => it != last).toList(),
            )
          else
            stop,
      ];
      fewer.add(summary.withStops(stops));
    }
    // The fewer there are the better they fit, so not every number is tried.
    final least = lowerBound<EventSummary?>(
      [...fewer, null],
      null,
      compare: (it, _) =>
          it == null ||
              EventSummaryPaper(it, labels, words: _words)._fitOnePage() != null
          ? 0
          : -1,
    );
    return least == fewer.length ? null : least + 1;
  }

  static final Gradient _coverShade = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: const [0.3, 1],
    colors: [
      PhotoScrim.color.withValues(alpha: 0),
      PhotoScrim.color.withValues(alpha: 0.72),
    ],
  );
}

typedef _Head = ({List<EventSummaryMark> marks, double bottom});

/// The marks are from its own corner on, and `gap` is what is left free over it.
typedef _Block = ({double height, double gap, List<EventSummaryMark> marks});

typedef _Fit = ({int size, List<List<_Block>> columns, double left});

/// The [photos] in one row, in two and so on up to one for each of them, always
/// with rows that get about as high as each other when they are as wide.
///
/// That is where the squares of what the rows hold add up to the least.
List<List<List<EventSummaryPhoto>>> photoRows(List<EventSummaryPhoto> photos) {
  final sums = [0.0];
  for (final photo in photos) {
    sums.add(sums.last + photo.aspect);
  }
  double square(int from, int to) =>
      (sums[to] - sums[from]) * (sums[to] - sums[from]);
  final count = photos.length;
  // By rows and photos: the least they add up to, and where the last row starts.
  var least = [for (var to = 0; to <= count; to++) square(0, to)];
  final starts = [List.filled(count + 1, 0)];
  for (var rows = 2; rows <= count; rows++) {
    final next = List.filled(count + 1, double.infinity);
    final start = List.filled(count + 1, 0);
    for (var to = rows; to <= count; to++) {
      for (var from = rows - 1; from < to; from++) {
        final cost = least[from] + square(from, to);
        if (cost < next[to]) {
          next[to] = cost;
          start[to] = from;
        }
      }
    }
    least = next;
    starts.add(start);
  }
  return [
    for (var rows = 1; rows <= count; rows++)
      () {
        final found = <List<EventSummaryPhoto>>[];
        var to = count;
        for (var row = rows - 1; row >= 0; row--) {
          final from = starts[row][to];
          found.insert(0, photos.sublist(from, to));
          to = from;
        }
        return found;
      }(),
  ];
}
