part of 'event_share_pages.dart';

/// A stop in rows of words and photos.
extension _EventShareRows on EventSummaryPaper {
  /// Lower than this a photo is a thumbnail, and narrower too.
  static const double _leastPhoto = 125;
  static const double _leastWidth = 205;

  TextStyle get _heading => _ink(_styles.heading.heading3);
  TextStyle get _said => _ink(_styles.body.bodyLarge);
  TextStyle get _quote => _ink(
    _styles.heading.heading3,
  ).copyWith(fontWeight: _tokens.typography.weight.regular);

  /// Longer lines are hard to read.
  double get _measure => _width * 0.76;

  /// The number of a [stop], its name, and at the right when it was.
  _Words _headingOf(EventSummaryStop stop, double width) {
    final dot = NumberMark.least.width;
    final left = stop.number == null ? 0.0 : dot + _spacing.step3;
    final time = _words(stop.time, _said);
    final name = _words(
      stop.name ?? stop.time,
      switch (stop.name) {
        null => _said,
        _ when width > _width / 2 => _ink(_styles.heading.heading2),
        _ => _heading,
      },
      width: stop.name == null
          ? width - left
          : math.max(60, width - left - time.width - _gap),
    );
    final line = name.preferredLineHeight;
    return (
      height: math.max(name.height, dot),
      marks: [
        if (stop.number case final number?)
          NumberMark(
            _words('$number', eventSummaryNumberStyle(_tokens)),
            Offset(dot / 2, math.max(line, dot) / 2),
            _tokens.colors.interactive.enabled,
          ),
        WordsMark(name, Offset(left, math.max(0, (dot - line) / 2))),
        if (stop.name != null)
          WordsMark(
            time,
            Offset(
              width - time.width,
              (math.max(line, dot) - time.height) / 2,
            ),
          ),
      ],
    );
  }

  /// The name of a [stop] that goes on.
  _Words _againOf(EventSummaryStop stop) => _textOf(
    stop.name ?? stop.time,
    _width,
    _ink(_styles.subtitle.subtitle1, _quietInk),
  );

  /// Few words are set larger.
  _Words _textOf(String text, double width, [TextStyle? style]) {
    style ??= text.length < _few && width > _width / 2 ? _quote : _said;
    final marks = <EventSummaryMark>[];
    var top = 0.0;
    for (final part in text.split('\n\n')) {
      if (top > 0) top += _spacing.step3;
      final words = _words(part, style, width: math.min(width, _measure));
      marks.add(WordsMark(words, Offset(0, top)));
      top += words.height;
    }
    return (height: top, marks: marks);
  }

  TextStyle get _large => _ink(
    _styles.heading.heading2,
  ).copyWith(fontWeight: _tokens.typography.weight.regular);

  /// A heading with [text] under it.
  _Words _wordsOf(EventSummaryStop stop, String text, double width) {
    final head = _headingOf(stop, width);
    if (text.isEmpty) return head;
    final said = _textOf(text, width);
    final top = head.height + _spacing.step3;
    return (
      height: top + said.height,
      marks: [
        ...head.marks,
        ...said.marks.map((it) => it.moved(Offset(0, top))),
      ],
    );
  }

  /// What stands under a [photo], no wider than it: when it was, if that is not
  /// what the heading says, and what is on it.
  TextPainter? _under(EventSummaryPhoto photo, double width, String time) {
    final text = [
      if (photo.time != time && photo.time.isNotEmpty) photo.time,
      ?photo.caption,
    ].join(' · ');
    return text.isEmpty
        ? null
        : _words(
            text,
            _ink(_styles.body.bodySmall, _quietInk),
            width: width.floorToDouble(),
          );
  }

  double _heightUnder(EventSummaryPhoto photo, double width, String time) =>
      switch (_under(photo, _underWidth(width), time)) {
        final words? => words.height + _spacing.step2,
        null => 0,
      };

  /// One that goes to the edges of the paper is wider than its words can be.
  double _underWidth(double width) => width > _width + 1 ? _measure : width;

  /// A [photo] in a [box], and under it its words.
  List<EventSummaryMark> _photo(
    EventSummaryPhoto photo,
    Rect box,
    String time,
  ) {
    final isWide = box.width > _width + 1;
    final words = _under(photo, _underWidth(box.width), time);
    return [
      PhotoMark(
        photo.id,
        box,
        radius: isWide ? 0 : _tokens.radii.xs,
        part: photo.part,
        // Rather the ground than a roof or a head, unless the user says what.
        alignment: photo.part == wholePhoto
            ? const Alignment(0, -0.6)
            : Alignment.center,
      ),
      if (words != null)
        WordsMark(
          words,
          box.bottomLeft.translate(isWide ? _margin : 0, _spacing.step2),
        ),
    ];
  }

  /// What a pity it is that a photo is not [wanted] high, or too small.
  double _costOf(
    EventSummaryPhoto photo,
    double width,
    double height,
    double wanted,
    String time,
  ) {
    final off = math.log(height / wanted);
    final said = _heightUnder(photo, width, time);
    return off * off * 3 +
        math.max(0, _leastPhoto - height) / 20 +
        math.max(0, _leastWidth - width) / 40 +
        math.max(0, said / height - 0.25) * 8;
  }

  /// [photos] side by side at one height, as wide as the page.
  _Row _side(List<EventSummaryPhoto> photos, double wanted, String time) {
    // One by itself goes to the edges of the paper.
    final isAlone = photos.length == 1;
    final room = isAlone
        ? EventSummaryPaper.size.width
        : _width - _gap * (photos.length - 1);
    // Almost the same width looks like a mistake.
    final all = photos.map((it) => it.aspect);
    final shapes = all.max / all.min < 1.3
        ? List.filled(photos.length, all.average)
        : all.toList();
    final aspects = shapes.sum;
    final height = room / aspects;
    final low = [
      for (final (index, it) in photos.indexed)
        _heightUnder(it, room * shapes[index] / aspects, time),
    ];
    return _Row(
      height: height,
      after: low.max == 0 ? 0 : low.max + _spacing.step4,
      isWide: isAlone,
      cost: photos
          .map((it) => _costOf(it, height * it.aspect, height, wanted, time))
          .max,
      draw: (at, height) {
        final marks = <EventSummaryMark>[];
        // Rather smaller than with much of it cut off.
        if (isAlone &&
            height <
                EventSummaryPaper.size.width / photos.single.aspect * 0.8) {
          return _photo(
            photos.single,
            Rect.fromLTWH(at.dx, at.dy, _width, height),
            time,
          );
        }
        var left = isAlone ? 0.0 : at.dx;
        for (final (index, photo) in photos.indexed) {
          final width = room * shapes[index] / aspects;
          marks.addAll(
            _photo(
              photo,
              Rect.fromLTWH(left, at.dy, width, height),
              time,
            ),
          );
          left += width + _gap;
        }
        return marks;
      },
    );
  }

  /// A large photo with the [others] one over the other beside it.
  _Row? _stack(
    EventSummaryPhoto lead,
    List<EventSummaryPhoto> others,
    double wanted,
    String time, {
    required bool isLeadLeft,
  }) {
    // Words under some of them would leave the edges uneven.
    if ([lead, ...others].any((it) => _under(it, _width, time) != null)) {
      return null;
    }
    // How high the others are for each unit of their width.
    final tall = others.map((it) => 1 / it.aspect).sum;
    var narrow = _leastWidth;
    var fixed = 0.0;
    // What is said under them depends on how wide they are.
    for (var i = 0; i < 4; i++) {
      final under = _heightUnder(lead, _width - _gap - narrow, time);
      fixed =
          _gap * (others.length - 1) +
          others.map((it) => _heightUnder(it, narrow, time)).sum;
      narrow =
          ((_width - _gap) / lead.aspect + under - fixed) /
          (tall + 1 / lead.aspect);
      if (narrow < _leastWidth || _width - _gap - narrow < _leastWidth) {
        return null;
      }
    }
    final wide = _width - _gap - narrow;
    final height = wide / lead.aspect + _heightUnder(lead, wide, time);
    return _Row(
      height: height,
      cost: [
        _costOf(lead, wide, height, wanted, time),
        for (final it in others)
          _costOf(it, narrow, narrow / it.aspect, wanted * 0.5, time),
      ].max,
      draw: (at, height) {
        final marks = [
          ..._photo(
            lead,
            Rect.fromLTWH(
              isLeadLeft ? at.dx : at.dx + narrow + _gap,
              at.dy,
              wide,
              height - _heightUnder(lead, wide, time),
            ),
            time,
          ),
        ];
        var top = at.dy;
        for (final photo in others) {
          final box = Rect.fromLTWH(
            isLeadLeft ? at.dx + wide + _gap : at.dx,
            top,
            narrow,
            (height - fixed) / tall / photo.aspect,
          );
          marks.addAll(_photo(photo, box, time));
          top = box.bottom + _heightUnder(photo, narrow, time) + _gap;
        }
        return marks;
      },
    );
  }

  /// [photos] in rows that are about as high as [wanted], and what a pity they
  /// are not quite.
  (List<_Row>, double) _rowsOf(
    List<EventSummaryPhoto> photos,
    double wanted,
    String time,
  ) {
    final best = <(List<_Row>, double)>[(const [], 0)];
    for (var to = 1; to <= photos.length; to++) {
      (List<_Row>, double)? found;
      for (var from = to - 1; from >= 0 && from >= to - 4; from--) {
        final row = _side(photos.sublist(from, to), wanted, time);
        // Only the large one goes to the edges of the paper.
        final cost = best[from].$2 + row.cost + (to - from == 1 ? 3 : 0);
        if (found == null || cost < found.$2) {
          found = ([...best[from].$1, row], cost);
        }
      }
      best.add(found!);
    }
    return best.last;
  }

  /// The photos of a stop: a large one, and the others small.
  (List<_Row>, double) _photosOf(
    List<EventSummaryPhoto> photos,
    double wanted,
    String time, {
    required bool isLeadLeft,
  }) {
    if (photos.isEmpty) return (const [], 0);
    final (whole, closely) = (
      photos.where((it) => it.detail == null).toList(),
      [
        for (final photo in photos)
          if (photo.detail != null) _closely(photo, wanted, time),
      ],
    );
    if (closely.isNotEmpty) {
      final (rows, cost) = _photosOf(
        whole,
        wanted,
        time,
        isLeadLeft: isLeadLeft,
      );
      return (
        [...closely, ...rows],
        math.max(cost, closely.map((it) => it.cost).max),
      );
    }
    final small = wanted * 0.5;
    // Two alike can also share a row.
    final (rows, cost) = _rowsOf(photos, wanted * 0.75, time);
    var best = (rows, cost / rows.length + (photos.length > 2 ? 1.2 : 0.3));
    for (var at = 0; at < math.min(3, photos.length); at++) {
      final lead = photos[at];
      final others = [...photos]..removeAt(at);
      for (var beside = 0; beside <= math.min(3, others.length); beside++) {
        final row = beside == 0
            ? _side([lead], wanted, time)
            : _stack(
                lead,
                others.sublist(0, beside),
                wanted,
                time,
                isLeadLeft: isLeadLeft,
              );
        if (row == null) continue;
        final (rest, cost) = _rowsOf(others.sublist(beside), small, time);
        // Rather in the order they were taken in.
        final all =
            (row.cost * 2 + cost) / (rest.length + 2) +
            at * 0.15 +
            (beside == 0 ? 0 : 0.4);
        if (all < best.$2) best = ([row, ...rest], all);
      }
    }
    return best;
  }

  /// A [photo], and beside it, smaller, the detail of it that is looked at
  /// closely, with as much around it as there is room for.
  _Row _closely(EventSummaryPhoto photo, double wanted, String time) {
    final wide = (_width - _gap) * 0.62;
    final narrow = _width - _gap - wide;
    final height = wide / photo.aspect;
    return _Row(
      height: height,
      after: _heightUnder(photo, wide, time),
      cost: _costOf(photo, wide, height, wanted, time),
      draw: (at, height) {
        Rect? around(double height) => windowInBox(
          photo.detail!,
          aspect: photo.wholeAspect,
          box: Size(narrow, height),
          bounds: photo.part,
        );
        // A long one is as wide as there is room for, and lower.
        var high = height;
        while (high > narrow / 6 && around(high) == null) {
          high *= 0.98;
        }
        return [
          ..._photo(photo, at & Size(wide, height), time),
          PhotoMark(
            photo.id,
            Rect.fromLTWH(
              at.dx + wide + _gap,
              at.dy + height - high,
              narrow,
              high,
            ),
            radius: _tokens.radii.xs,
            part: around(high) ?? photo.detail!,
          ),
        ];
      },
    );
  }

  /// The photo of a [stop], and beside it its words.
  _Row? _beside(
    EventSummaryStop stop,
    double wanted, {
    required bool isLeadLeft,
  }) {
    final photo = _photosIn(stop).single;
    final width = math.min(wanted * photo.aspect, _width * 0.56);
    final low = _heightUnder(photo, width, stop.time);
    final room = _width - width - _spacing.step6;
    final words = _wordsOf(stop, _textIn(stop), room);
    final height = width / photo.aspect;
    // Next to a few words a photo leaves a hole.
    if (words.height > height + low || words.height < height * 0.45) {
      return null;
    }
    return _Row(
      height: height,
      after: low,
      least: words.height - low,
      cost:
          _costOf(photo, width, height, wanted, stop.time) +
          (1 - words.height / (height + low)) * 2,
      draw: (at, height) {
        final box = Rect.fromLTWH(
          isLeadLeft ? at.dx : at.dx + room + _spacing.step6,
          at.dy,
          width,
          height,
        );
        final beside = Offset(
          isLeadLeft ? box.right + _spacing.step6 : at.dx,
          at.dy,
        );
        return [
          ..._photo(photo, box, stop.time),
          ...words.marks.map((it) => it.moved(beside)),
        ];
      },
    );
  }

  /// Two stops of one photo beside each other.
  _Row _together(List<EventSummaryStop> stops, double wanted) {
    final gap = _spacing.step6;
    final width = (_width - gap) / 2;
    final photos = [for (final stop in stops) _photosIn(stop).single];
    final aspect = photos.map((it) => it.aspect).average.clamp(0.8, 1.6);
    final height = width / aspect;
    final heads = [for (final stop in stops) _headingOf(stop, width)];
    final head = heads.map((it) => it.height).max + _spacing.step3;
    final low = [
      for (final (index, stop) in stops.indexed)
        _heightUnder(photos[index], width, stop.time),
    ];
    final words = [for (final stop in stops) _textOf(_textIn(stop), width)];
    return _Row(
      height: height,
      before: head,
      after: [
        for (final (index, it) in words.indexed)
          low[index] + (it.height == 0 ? 0 : it.height + _spacing.step3),
      ].max,
      cost: [
        for (final (index, it) in photos.indexed)
          _costOf(it, width, height, wanted * 0.65, stops[index].time) +
              math.pow(math.log(it.aspect / aspect), 2) * 2,
      ].average,
      draw: (at, height) => [
        for (final (index, photo) in photos.indexed)
          ...() {
            final left = at.translate(index * (width + gap), 0);
            final box = left.translate(0, head) & Size(width, height);
            return [
              ...heads[index].marks.map((it) => it.moved(left)),
              ..._photo(photo, box, stops[index].time),
              ...words[index].marks.map(
                (it) => it.moved(
                  box.bottomLeft.translate(0, low[index] + _spacing.step3),
                ),
              ),
            ];
          }(),
      ],
    );
  }

  /// The ones on the front and at the end are not shown twice, unless there is
  /// more to see of them.
  List<EventSummaryPhoto> _photosIn(EventSummaryStop stop) => [
    for (final photo in stop.photos)
      if (photo.detail != null ||
          photo.id != summary.cover?.id &&
              photo.id != _closing?.id &&
              !_withClosing.contains(photo))
        photo,
  ];

  String _textIn(EventSummaryStop stop) =>
      _closingWords != null && identical(stop, summary.stops.last)
      ? ''
      : stop.texts.join('\n\n');

  /// A [stop] on its own: what it is and what is said about it over its photos.
  (List<_Row>, double) _section(
    EventSummaryStop stop,
    double wanted, {
    required bool isLeadLeft,
  }) {
    final photos = _photosIn(stop);
    final (rows, cost) = _photosOf(
      photos,
      wanted,
      stop.time,
      isLeadLeft: isLeadLeft,
    );
    final parts = _words.parts(
      _textIn(stop),
      _said,
      width: _measure,
      height: _mostText,
    );
    if (photos.length == 1 &&
        photos.single.detail == null &&
        parts.length == 1) {
      final beside = _beside(stop, wanted, isLeadLeft: isLeadLeft);
      if (beside != null && beside.cost < cost) {
        return ([beside..stop = stop], beside.cost);
      }
    }
    final head = _wordsOf(stop, parts.first, _width);
    final all = [
      if (parts.length > 1 || rows.isEmpty) _Row.words(head),
      for (final part in parts.skip(1)) _Row.words(_textOf(part, _width)),
      for (final (index, row) in rows.indexed)
        if (index == 0 && parts.length == 1)
          row.under(head, gap: _spacing.step5)
        else
          row,
    ];
    for (final (index, row) in all.indexed) {
      row
        ..stop = stop
        ..isFirst = index == 0;
    }
    return (all, cost);
  }
}

typedef _Words = ({double height, List<EventSummaryMark> marks});
typedef _Fit = ({double scale, double map, double cost});

/// Photos beside each other, or words without one, as wide as the page.
class _Row {
  new({
    required this.height,
    required this.draw,
    this.cost = 0,
    this.before = 0,
    this.after = 0,
    this.least = 0,
    this.isWide = false,
    this.turned,
  });

  new words(_Words words)
    : this(
        height: 0,
        after: words.height,
        draw: (at, _) => [for (final mark in words.marks) mark.moved(at)],
      );

  /// Of the photos. They get higher or lower for a page to be full, the words
  /// [before] and [after] them do not.
  final double height;
  final double before;
  final double after;
  final double cost;

  /// The words beside the photo need that much.
  final double least;
  final List<EventSummaryMark> Function(Offset at, double height) draw;

  /// Whether it is a photo up to the edges of the paper.
  final bool isWide;

  /// The same with the words under the photo, for the top of a page.
  final List<EventSummaryMark> Function(Offset at, double height)? turned;

  /// What it belongs to, if that has to be said again on the next page.
  EventSummaryStop? stop;
  bool isFirst = true;

  /// This one with [words] over it.
  _Row under(_Words words, {required double gap}) {
    final over = words.height + gap;
    return _Row(
      height: height,
      before: over,
      after: after,
      least: least,
      cost: cost,
      draw: (at, height) => [
        ...words.marks.map((it) => it.moved(at)),
        ...draw(at.translate(0, over), height),
      ],
      turned: !isWide
          ? null
          : (at, height) => [
              ...draw(at, height),
              ...words.marks.map(
                (it) => it.moved(at.translate(0, height + after + gap)),
              ),
            ],
    );
  }
}
