import 'dart:async';
import 'dart:ui' as ui;

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/logic/event_share_marks.dart';
import 'package:lotti/features/events/logic/event_share_pages.dart';
import 'package:lotti/features/events/logic/event_share_slides.dart';
import 'package:lotti/features/events/service/event_share_exporter.dart';
import 'package:lotti/features/events/service/event_share_painter.dart';
import 'package:lotti/widgets/map/map_tiles.dart';

/// Reads the photos of a shared event, makes the files, and hands them over.
final eventPhotoReaderProvider = Provider<EventPhotoReader>(
  (ref) => readEventPhoto,
  name: 'eventPhotoReaderProvider',
);
final eventShareFileProvider = Provider<EventShareFileMaker>(
  (ref) => eventShareFile,
  name: 'eventShareFileProvider',
);
final eventShareHandoverProvider = Provider<EventShareHandover>(
  (ref) => handOverEventShare,
  name: 'eventShareHandoverProvider',
);

/// What the user has picked to share of an event, null until the sheet was
/// open. It stays while the app runs, so that a sheet closed by accident loses
/// nothing.
final NotifierProviderFamily<
  EventShareChoiceController,
  EventShareChoice?,
  String
>
eventShareChoiceProvider =
    NotifierProvider.family<
      EventShareChoiceController,
      EventShareChoice?,
      String
    >(
      (_) => EventShareChoiceController(),
      name: 'eventShareChoiceProvider',
    );

class EventShareChoiceController extends Notifier<EventShareChoice?> {
  @override
  EventShareChoice? build() => null;

  void open(EventShareSource source) =>
      state ??= EventShareChoice.opening(source);

  void change(EventShareChoice Function(EventShareChoice choice) change) {
    if (state case final choice?) state = change(choice);
  }

  void togglePhoto(String id) =>
      change((it) => it.copyWith(photos: _flipped(it.photos, id)));

  /// Whether what is on a photo is said with it.
  void toggleCaption(String id) =>
      change((it) => it.copyWith(captions: _flipped(it.captions, id)));

  void toggleText(String id) =>
      change((it) => it.copyWith(texts: _flipped(it.texts, id)));

  /// Ticks all photos of a [stop], or none if all are. A private one is only
  /// ever ticked by itself.
  void toggleAll(EventShareStop stop) => change((it) {
    final all = {for (final photo in stop.openPhotos) photo.id};
    return it.copyWith(
      photos: it.photos.containsAll(all)
          ? it.photos.difference(all)
          : it.photos.union(all),
    );
  });

  void name(String stopId, String name) =>
      change((it) => it.copyWith(names: {...it.names, stopId: name}));

  static Set<String> _flipped(Set<String> ids, String id) =>
      ids.contains(id) ? ids.difference({id}) : {...ids, id};
}

/// The pages as they will be shared, laid out again for every change of the
/// choice. What was there stays until the photos of the next are read.
class EventSharePreview extends ChangeNotifier {
  new({
    required this.source,
    required this.labels,
    required this.withPeople,
    required this.tilesFor,
    required this.read,
  });

  final EventShareSource source;
  final EventSummaryLabels labels;
  final String Function(String people) withPeople;
  final MapTiles Function(EventShareFormat format) tilesFor;
  final EventPhotoReader read;

  /// Enough for the preview. The files are drawn from the photos themselves.
  static const _longest = 640;

  /// Of a photo that is looked at closely more has to be there.
  static const _longestFramed = 2048;

  /// With more photos than this each is small on its page.
  static const _many = 40;

  /// A map that takes longer than this is left out.
  static const Duration patience = Duration(seconds: 15);

  /// Null until the first ones are laid out.
  List<EventSummaryPage>? get pages => _pages;
  List<EventSummaryPage>? _pages;
  EventSummary? _summary;
  bool get isEmpty => _summary?.isEmpty ?? true;

  EventShareFormat get format => _format;
  EventShareFormat _format = EventShareFormat.pdf;
  int get photoCount =>
      _summary?.stops.fold<int>(0, (sum, it) => sum + it.photos.length) ?? 0;

  /// Whether there is a map to be had: not without a connection, unless it was
  /// looked at before.
  bool get canMap => _canMap;
  bool _canMap = true;

  Map<String, ui.Image> get photos => _photos;
  Map<String, ui.Image> _photos = const {};

  /// Those that are there large, and the small ones they came in for, which can
  /// still be on the screen.
  final Set<String> _framed = {};
  final List<ui.Image> _outgrown = [];
  final Set<String> _unreadable = {};

  /// [choice] without the photos that turned out to be unreadable.
  EventShareChoice drawable(EventShareChoice choice) =>
      choice.copyWith(photos: choice.photos.difference(_unreadable));

  /// Ends when what was picked last is laid out, with its map.
  Future<void> get settled => _settled;
  Future<void> _settled = Future.value();
  int _turn = 0;
  bool _isDisposed = false;

  Future<void> show(EventShareChoice choice) => _settled = _show(choice);

  Future<void> _show(EventShareChoice choice) async {
    final turn = ++_turn;
    bool isStale() => _isDisposed || turn != _turn;
    await _readPhotos(choice, isStale: isStale);
    if (isStale()) return;
    final withMap = _layOut(choice);
    void use() => _use(
      _canMap ? withMap : _layOut(choice, canMap: false),
      choice.format,
    );
    use();

    final tiles = tilesFor(choice.format);
    final wanted = eventSummaryTiles(withMap.pages);
    try {
      await tiles.want(wanted, by: this).timeout(patience);
    } on TimeoutException {
      // What is there by now has to do.
    }
    if (isStale()) return;
    final missing = wanted.where((tile) => tiles[tile] == null).length;
    final couldMap = _canMap;
    // One of many can be missing for good. Without a map in it there is no
    // telling whether there would be one.
    if (wanted.isNotEmpty) _canMap = missing * 2 < wanted.length;
    if (_canMap != couldMap) use();
  }

  /// A few at a time: hundreds of files at once are more than a phone can hold.
  Future<void> _readPhotos(
    EventShareChoice choice, {
    required bool Function() isStale,
  }) async {
    final longest = choice.photos.length > _many ? _longest ~/ 2 : _longest;
    bool isFramed(String id) =>
        choice.crops.containsKey(id) || choice.details.containsKey(id);
    bool isThere(String id) =>
        isFramed(id) ? _framed.contains(id) : _photos.containsKey(id);
    final missing = source.items.where(
      (item) =>
          item.photoPath != null &&
          choice.photos.contains(item.id) &&
          !isThere(item.id) &&
          !_unreadable.contains(item.id),
    );
    for (final some in missing.toList().slices(4)) {
      if (isStale()) return;
      final found = await Future.wait([
        for (final item in some)
          read(
            item.photoPath!,
            isFramed(item.id) ? _longestFramed : longest,
          ).then((photo) => (item.id, photo)),
      ]);
      for (final (id, photo) in found) {
        if (photo == null) {
          _unreadable.add(id);
        } else if (_isDisposed || isThere(id)) {
          // Another change can have read the same one in the meantime.
          photo.dispose();
        } else {
          if (_photos[id] case final small?) _outgrown.add(small);
          if (isFramed(id)) _framed.add(id);
          _photos = {..._photos, id: photo};
        }
      }
    }
  }

  _Laid _layOut(EventShareChoice choice, {bool canMap = true}) {
    final summary = EventSummary.of(
      source,
      choice,
      aspects: {
        for (final MapEntry(:key, :value) in _photos.entries)
          key: value.width / value.height,
      },
      withPeople: withPeople,
      canMap: canMap,
    );
    if (choice.format == EventShareFormat.story) {
      return (
        summary: summary,
        pages: eventSummarySlides(summary, credit: labels.credit),
      );
    }
    return (summary: summary, pages: EventSummaryPaper(summary, labels).pages);
  }

  void _use(_Laid laid, EventShareFormat format) {
    _pages = laid.pages;
    _summary = laid.summary;
    _format = format;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    for (final format in EventShareFormat.values) {
      tilesFor(format).leave(this);
    }
    for (final photo in [..._photos.values, ..._outgrown]) {
      photo.dispose();
    }
    super.dispose();
  }
}

typedef _Laid = ({
  EventSummary summary,
  List<EventSummaryPage> pages,
});
