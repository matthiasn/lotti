import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flutter/widgets.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/logic/event_share_marks.dart';
import 'package:lotti/features/events/logic/photo_window.dart';

part 'event_share_rows_part.dart';

/// Texts of fewer letters than this are short.
const _few = 160;

/// Longer texts can go on on the next page.
const double _mostText = 420;
const double _leastMap = 190;
const double _mostMap = 300;

/// What the app itself writes on a page.
typedef EventSummaryLabels = ({
  String credit,
  String Function(int page, int pages) pageOf,
});

/// Lays an [EventSummary] out on A4 paper: a front page, and then the event from
/// stop to stop with its map, its photos and what is said about them.
///
/// A page is 1.4 units to a point, which makes the app's own text sizes those
/// of a printed page: its body text is 10 pt.
class EventSummaryPaper {
  new(this.summary, this.labels);

  final EventSummary summary;
  final EventSummaryLabels labels;
  final _words = EventSummaryWords(dsTokensLight);

  static const Size size = Size(833, 1178);

  DsTokens get _tokens => _words.tokens;
  DsSpacing get _spacing => _tokens.spacing;
  DsTypographyStyles get _styles => _tokens.typography.styles;
  double get _margin => _spacing.step10;
  double get _top => _spacing.step9;
  double get _gap => _spacing.step3;
  double get _width => size.width - 2 * _margin;
  double get _bottom => size.height - _top - _spacing.step7;

  TextStyle _ink(TextStyle style, [Color? color]) =>
      style.copyWith(color: color ?? _tokens.colors.text.highEmphasis);
  Color get _quietInk => _tokens.colors.text.mediumEmphasis;

  late final List<EventSummaryPage> pages = _pages();

  List<EventSummaryPage> _pages() {
    final all = [
      _front(),
      ..._inner(),
      if (_closing case final photo?) _end(photo),
    ];
    return [
      for (final (index, marks) in all.indexed)
        EventSummaryPage(
          size: size,
          ground: _tokens.colors.background.level01,
          marks: [
            ...marks,
            if (index > 0)
              ..._foot(index + 1, all.length)
            else if (all.length == 1 && summary.hasCredit)
              WordsMark(
                _words(labels.credit, _ink(_styles.others.caption)),
                Offset(_margin, size.height - _top + _spacing.step3),
              ),
          ],
        ),
    ];
  }

  List<EventSummaryMark> _foot(int page, int pages) {
    final top = _bottom + _spacing.step6;
    final style = _ink(_styles.others.caption);
    final number = _words(labels.pageOf(page, pages), style);
    return [
      WordsMark(
        _words(
          [
            summary.title,
            summary.when,
            if (summary.hasCredit && page == pages) labels.credit,
          ].join(' · '),
          style,
          width: _width * 0.85,
          maxLines: 1,
        ),
        Offset(_margin, top),
      ),
      WordsMark(number, Offset(size.width - _margin - number.width, top)),
    ];
  }

  // The front.

  TextPainter _title(double width, Color color) {
    for (final style in [_styles.display.display2, _styles.heading.heading1]) {
      final title = _words(summary.title, _ink(style, color), width: width);
      if (title.computeLineMetrics().length <= 3 &&
          title.minIntrinsicWidth <= width) {
        return title;
      }
    }
    return _words(
      summary.title,
      _ink(_styles.heading.heading2, color),
      width: width,
      maxLines: 8,
    );
  }

  /// The stops with a photo of each, for the front:
  /// what it was in one look.
  late final List<(EventSummaryStop, EventSummaryPhoto)> _teasers = () {
    final all = [
      for (final stop in summary.stops)
        if (stop.photos.firstWhereOrNull((it) => it.id != summary.cover?.id)
            case final photo?)
          (stop, photo),
    ];
    // With words alone somewhere a list of names says more.
    if (all.length < 3 || all.length < summary.stops.length) {
      return all.take(0).toList();
    }
    final step = math.max(1, (all.length - 1) / (_mostTeasers - 1));
    return [
      for (var at = 0.0; at.round() < all.length; at += step) all[at.round()],
    ];
  }();

  static const _mostTeasers = 6;

  /// The photo that closes the document, as large as the one that opens it. With
  /// a single one after the front there is nothing to close.
  late final EventSummaryPhoto? _closing = () {
    final others = [
      for (final stop in summary.stops)
        for (final photo in stop.photos)
          if (photo.id != summary.cover?.id) photo,
    ];
    return others.length > 1 &&
            others.last == summary.stops.last.photos.lastOrNull &&
            // There is no room for a detail beside it.
            others.last.detail == null
        ? others.last
        : null;
  }();

  /// What stands under it: what was said there, if that is not much.
  /// The others of the last stop, if there is room for them under it. Its name
  /// is said only once then.
  late final List<EventSummaryPhoto> _withClosing = () {
    final others = [
      if (_closing case final last?)
        for (final photo in summary.stops.last.photos)
          if (photo.id != last.id && photo.id != summary.cover?.id) photo,
    ];
    return others.length > 1 &&
            others.length < 5 &&
            others.every((it) => it.detail == null)
        ? others
        : const <EventSummaryPhoto>[];
  }();

  late final String? _closingWords = () {
    final text = summary.stops.last.texts.join('\n\n');
    return _closing != null && text.isNotEmpty && text.length < _few
        ? text
        : null;
  }();

  TextPainter? get _report => summary.report == null
      ? null
      : _words(summary.report!, _ink(_styles.body.bodyLarge), width: _width);

  /// A report longer than this takes too much of the photo on the front. It
  /// opens the next page instead.
  static const double _mostReport = 260;
  bool get _isReportOnFront => (_report?.height ?? 0) <= _mostReport;

  List<EventSummaryMark> _front() {
    // Without photos to look forward to, where it went.
    final stops = [
      if (_teasers.isEmpty && summary.stops.length <= _mostListed)
        if (summary.stops.any((it) => it.name != null))
          for (final EventSummaryStop(:time, :name) in summary.stops)
            _words(
              [time, ?name].join('  '),
              _ink(_styles.body.bodyLarge),
              width: _width / 2 - _spacing.step5,
              maxLines: 1,
            ),
    ];
    final lineHeight = stops.isEmpty
        ? 0.0
        : stops.first.height + _spacing.step2;
    // Two columns can be read in two ways, so one if there is room for it.
    final half = stops.length > 6 ? (stops.length / 2).ceil() : stops.length;
    final lines = [
      (_title(_width, _tokens.colors.text.highEmphasis), 0.0),
      (
        _words(
          summary.when,
          _ink(_styles.body.bodyLarge, _quietInk),
          width: _width,
        ),
        _spacing.step3,
      ),
      if (_isReportOnFront)
        if (_report case final report?) (report, _spacing.step6),
    ];
    final low = [
      if (_teasers.isNotEmpty) _teaserHeight + _spacing.step9 + _spacing.step6,
      if (stops.isNotEmpty) half * lineHeight + _spacing.step6,
    ].sum;
    final said = switch (summary.cover?.caption) {
      final caption? => _words(
        caption,
        _ink(_styles.body.bodySmall, _quietInk),
        width: _measure,
      ),
      null => null,
    };
    final saidHeight = said == null ? 0.0 : said.height + _spacing.step2;
    final cover =
        size.height -
        _top -
        low -
        saidHeight -
        lines.map((it) => it.$1.height + it.$2).sum -
        _spacing.step6;
    var top = summary.cover == null
        ? size.height * 0.3
        : cover + saidHeight + _spacing.step6;
    final marks = <EventSummaryMark>[
      if (summary.cover case final photo?)
        PhotoMark(
          photo.id,
          Rect.fromLTWH(0, 0, size.width, cover),
          part: photo.part,
          alignment: Alignment(summary.coverCropX * 2 - 1, -0.6),
        ),
      if (said != null)
        WordsMark(said, Offset(_margin, cover + _spacing.step2)),
    ];
    for (final (line, gap) in lines) {
      top += gap;
      marks.add(WordsMark(line, Offset(_margin, top)));
      top += line.height;
    }
    top += _spacing.step6;
    final width = (_width - _gap * 2 * (_teasers.length - 1)) / _teasers.length;
    return [
      ...marks,
      for (final (index, line) in stops.indexed)
        WordsMark(
          line,
          Offset(
            index < half ? _margin : size.width / 2,
            top + index % half * lineHeight,
          ),
        ),
      for (final (index, (stop, photo)) in _teasers.indexed)
        ...() {
          final left = _margin + index * (width + _gap * 2);
          final style = _ink(_styles.body.bodySmall);
          return [
            PhotoMark(
              photo.id,
              Rect.fromLTWH(left, top, width, _teaserHeight),
              radius: _tokens.radii.xs,
              part: photo.part,
            ),
            for (final (line, text) in [stop.time, ?stop.name].indexed)
              WordsMark(
                _words(text, style, width: width, maxLines: 1),
                Offset(
                  left,
                  top +
                      _teaserHeight +
                      _spacing.step2 +
                      line * _words(text, style).height,
                ),
              ),
          ];
        }(),
    ];
  }

  static const _mostListed = 10;
  static const double _teaserHeight = 100;

  /// All stops one after the other. Those of a single photo can share a row.
  (List<_Row>, double) _sections(double wanted) {
    final stops = [
      for (final stop in summary.stops)
        if (_textIn(stop).isNotEmpty ||
            _photosIn(stop).isNotEmpty ||
            // The map has its number, so it has to be said when that was.
            summary.hasMap &&
                stop.number != null &&
                // The last page says it.
                (_closing == null || !identical(stop, summary.stops.last)))
          stop,
    ];
    bool isSmall(EventSummaryStop stop) =>
        _photosIn(stop).length == 1 &&
        _photosIn(stop).single.detail == null &&
        _textIn(stop).length < _few;
    final report = _isReportOnFront ? null : summary.report;
    final best = <(List<_Row>, double)>[
      (
        [
          if (report != null)
            for (final part in _words.parts(
              report,
              _said,
              width: _measure,
              height: _mostText,
            ))
              _Row.words(_textOf(part, _width)),
        ],
        0,
      ),
    ];
    for (final (index, stop) in stops.indexed) {
      final (rows, cost) = _section(stop, wanted, isLeadLeft: index.isEven);
      var found = ([...best[index].$1, ...rows], best[index].$2 + cost);
      if (index > 0 && isSmall(stop) && isSmall(stops[index - 1])) {
        final row = _together([stops[index - 1], stop], wanted);
        final sum = best[index - 1].$2 + row.cost * 2;
        if (sum < found.$2) found = ([...best[index - 1].$1, row], sum);
      }
      best.add(found);
    }
    return best.last;
  }

  /// Where a stop goes on, its name is said again.
  _Words? _again(_Row row) =>
      row.isFirst || row.stop == null ? null : _againOf(row.stop!);

  double _gapOver(_Row row, {required bool isTop}) => isTop
      ? 0
      : row.isFirst
      ? _spacing.step8
      : _spacing.step3;

  /// How much higher the photos of a page get for it to be full, and how much
  /// of a pity that is.
  _Fit _fit(List<_Row> rows, {required bool hasMap, required bool isEnd}) {
    final again = _again(rows.first);
    final said =
        rows.map((row) => row.before + row.after).sum +
        rows.indexed
            .map((it) => _gapOver(it.$2, isTop: it.$1 == 0 && !hasMap))
            .sum +
        (again == null ? 0 : again.height + _spacing.step3) +
        // Words need some air over the foot.
        (rows.last.height == 0 ? _spacing.step7 : 0);
    final photos = rows.map((row) => row.height).sum;
    var best = (scale: 1.0, map: 0.0, cost: double.infinity);
    for (
      var map = hasMap ? _leastMap : 0.0;
      map <= (hasMap ? _mostMap : 0);
      map += 10
    ) {
      final left = _bottom - _top - said - map;
      final scale = photos == 0 ? (left < 0 ? 0.0 : 1.0) : left / photos;
      final most = rows.length == 1 ? _mostScale * 1.15 : _mostScale;
      final empty = left - photos * math.min(scale, most);
      final off = math.log(math.max(0.01, scale));
      var cost = off * off * 6 + (hasMap ? (map - 230).abs() / 600 : 0);
      final needed = rows
          .map((row) => math.max(row.least, row.height * math.min(scale, most)))
          .sum;
      if (scale < 0.6 || needed > left + 1) cost += 100;
      if (empty > 0) cost += empty / _bottom * 9;
      if (cost < best.cost) {
        best = (scale: math.min(scale, most), map: map, cost: cost);
      }
    }
    return best;
  }

  /// More than this and too much of a photo is cut off.
  static const double _mostScale = 1.3;

  List<List<EventSummaryMark>> _inner() {
    final hasMap = summary.hasMap;
    var least = double.infinity;
    var pages = <(List<_Row>, _Fit)>[];
    for (var wanted = 230.0; wanted <= 580; wanted *= 1.05) {
      final (rows, pity) = _sections(wanted);
      if (rows.isEmpty) break;
      final best = <(List<(List<_Row>, _Fit)>, double)>[(const [], 0)];
      for (var to = 1; to <= rows.length; to++) {
        (List<(List<_Row>, _Fit)>, double)? found;
        for (var from = to - 1; from >= 0; from--) {
          final some = rows.sublist(from, to);
          final fit = _fit(
            some,
            hasMap: hasMap && from == 0,
            isEnd: to == rows.length,
          );
          if (fit.scale < 0.4 && from < to - 1) break;
          final cost = best[from].$2 + fit.cost + (some.first.isFirst ? 0 : 3);
          if (found == null || cost < found.$2) {
            found = ([...best[from].$1, (some, fit)], cost);
          }
        }
        best.add(found!);
      }
      final off = math.log(wanted / 400);
      final cost =
          best.last.$2 / best.last.$1.length * 3 +
          best.last.$1.length * 0.3 +
          pity / math.max(1, summary.stops.length) * 2 +
          off * off;
      if (cost < least) {
        least = cost;
        pages = best.last.$1;
      }
    }
    if (pages.isEmpty) return [if (hasMap) _day(_wholeMap)];
    return [
      for (final (index, (rows, fit)) in pages.indexed)
        _page(
          rows,
          fit,
          hasMap: hasMap && index == 0,
          // Every other page, for them not to be all alike.
          isTurned: index.isOdd,
        ),
    ];
  }

  Rect get _wholeMap => Rect.fromLTWH(_margin, _top, _width, _mostMap * 2);

  List<EventSummaryMark> _page(
    List<_Row> rows,
    _Fit fit, {
    required bool hasMap,
    required bool isTurned,
  }) {
    var top = _top;
    final marks = <EventSummaryMark>[];
    if (hasMap) {
      marks.addAll(_day(Rect.fromLTWH(_margin, top, _width, fit.map)));
      top += fit.map;
    }
    if (_again(rows.first) case final again?) {
      marks.addAll(again.marks.map((it) => it.moved(Offset(_margin, top))));
      top += again.height + _spacing.step3;
    }
    for (final (index, row) in rows.indexed) {
      top += _gapOver(row, isTop: index == 0 && !hasMap);
      final height = math.max(row.least, row.height * fit.scale);
      if (row.turned case final turned?
          when isTurned && rows.every((it) => it.stop == row.stop)) {
        // Up to the edge above as well.
        marks.addAll(turned(Offset(_margin, 0), top + height - _spacing.step3));
        top += row.before + height + row.after;
        continue;
      }
      marks.addAll(row.draw(Offset(_margin, top), height));
      top += row.before + height + row.after;
    }
    return marks;
  }

  /// The last page: the last photo as large as the first, and what was said
  /// there.
  List<EventSummaryMark> _end(EventSummaryPhoto photo) {
    final stop = summary.stops.last;
    final head = _headingOf(stop, _width);
    final said = _textOf(
      _closingWords ?? '',
      _width,
      _large,
    );
    final words =
        head.height + (said.height == 0 ? 0 : said.height + _spacing.step4);
    final gap = _gap * (_withClosing.length - 1);
    final width = (_width - gap) / math.max(1, _withClosing.length);
    final height = math.min(width / 1.5, _teaserHeight * 1.8);
    final low = [
      0.0,
      for (final it in _withClosing) _heightUnder(it, width, stop.time),
    ].max;
    final others = _withClosing.isEmpty ? 0.0 : height + low + _spacing.step6;
    final top = _bottom - _spacing.step5 - words - others;
    return [
      ..._photo(
        photo,
        Rect.fromLTRB(
          0,
          0,
          size.width,
          top - _spacing.step7 - _heightUnder(photo, _measure, stop.time),
        ),
        stop.time,
      ),
      ...head.marks.map((it) => it.moved(Offset(_margin, top))),
      ...said.marks.map(
        (it) => it.moved(Offset(_margin, top + head.height + _spacing.step4)),
      ),
      for (final (index, it) in _withClosing.indexed)
        ..._photo(
          it,
          Rect.fromLTWH(
            _margin + index * (width + _gap),
            top + words + _spacing.step6,
            width,
            height,
          ),
          stop.time,
        ),
    ];
  }

  List<EventSummaryMark> _day(Rect box) => eventSummaryMap(
    summary.placed,
    box: box,
    words: _words,
    brightness: Brightness.light,
    radius: _tokens.radii.s,
    hasNames: true,
  );
}
