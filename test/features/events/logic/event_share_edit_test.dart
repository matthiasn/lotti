import 'package:flutter/painting.dart' show Rect;
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/logic/event_share_edit.dart';
import 'package:lotti/features/events/logic/photo_window.dart';

import '../event_share_fixtures.dart';

final _opened = EventShareChoice.opening(shareSource);

EventShareSource _with(List<EventShareStop> stops) =>
    EventShareSource(title: 'Gala', when: 'Thu', stops: stops);

List<EventShareRow> _rows(
  List<EventShareEdit> edits, {
  EventShareChoice? choice,
  EventShareSource? source,
}) => eventShareRows(
  edits,
  choice: choice ?? _opened,
  source: source ?? shareSource,
);

EventShareChoice _done(EventShareEdit edit, {EventShareChoice? choice}) =>
    applied(choice ?? _opened, [edit], shareSource);

void main() {
  const window = Rect.fromLTWH(0.25, 0.25, 0.5, 0.5);

  group('what is done', () {
    test('ticks and unticks photos and words', () {
      expect(
        _done(const TickPhotos({'quay-1', 'hall-1'}, on: false)).photos,
        {'quay-2', 'square-2'},
      );
      expect(
        _done(const TickTexts({'square-said'}, on: true)).texts,
        {'quay-note', 'square-said'},
      );
    });

    test('leaves out what is not there', () {
      const edits = [
        TickPhotos({'quay-note', 'gone'}, on: true),
        TickTexts({'quay-1', 'gone'}, on: true),
        FramePhoto('gone', isCrop: true, window: window),
        ShowCaption('gone', on: true),
        MoveStop('gone'),
        MoveStop('quay-1', before: 'gone'),
      ];
      final after = applied(_opened, edits, shareSource);
      expect(after.photos, _opened.photos);
      expect(after.texts, _opened.texts);
      expect(after.crops, isEmpty);
      expect(after.captions, isEmpty);
      expect(after.order, isEmpty);
      expect(_rows(edits), isEmpty);
    });

    test('switches the map, the report and the people', () {
      final after = applied(_opened, const [
        ShowMap(on: false),
        ShowReport(on: false),
        ShowPeople(on: true),
      ], shareSource);
      expect(after.hasMap, isFalse);
      expect(after.hasReport, isFalse);
      expect(after.hasPeople, isTrue);
    });

    test('a photo that is framed is in, inside of what it was cropped to', () {
      final none = _opened.copyWith(photos: {});
      final cropped = applied(none, const [
        FramePhoto('hall-1', isCrop: true, window: window),
      ], shareSource);
      expect(cropped.photos, {'hall-1'});
      expect(cropped.crops, {'hall-1': window});

      final zoomed = applied(cropped, const [
        FramePhoto(
          'hall-1',
          isCrop: false,
          window: Rect.fromLTWH(0, 0, 0.3, 0.3),
        ),
      ], shareSource);
      expect(isWindowIn(zoomed.details['hall-1']!, window), isTrue);
      expect(
        applied(zoomed, const [ShowWhole('hall-1')], shareSource),
        isA<EventShareChoice>()
            .having((it) => it.crops, 'crops', isEmpty)
            .having((it) => it.details, 'details', isEmpty),
      );
    });

    test('nothing is framed before the user has drawn it', () {
      final after = _done(const FramePhoto('hall-1', isCrop: true));
      expect(after.crops, isEmpty);
      expect(
        const FramePhoto(
          'hall-1',
          isCrop: true,
          name: 'cake',
        ).drawn(window).window,
        window,
      );
    });

    test('moves a stop before another, or to the end of the event', () {
      Iterable<String> order(EventShareEdit edit) =>
          _done(edit).ordered(shareSource.stops).map((stop) => stop.id);
      expect(
        order(const MoveStop('hall-1', before: 'quay-1')),
        ['hall-1', 'quay-1', 'square-1', 'later-1'],
      );
      // What came after the event stays there.
      expect(
        order(const MoveStop('quay-1')),
        ['square-1', 'hall-1', 'quay-1', 'later-1'],
      );
      expect(_rows(const [MoveStop('hall-1')]), isEmpty);
      expect(_rows(const [MoveStop('hall-1', before: 'hall-1')]), isEmpty);
    });
  });

  group('the rows', () {
    test('are only of what changes something', () {
      final rows = _rows(const [
        TickPhotos({'quay-1', 'square-1'}, on: true),
        TickPhotos({'quay-2'}, on: true),
        TickTexts({'quay-note'}, on: true),
        ShowMap(on: true),
        ShowReport(on: true),
        ShowPeople(on: false),
        ShowWhole('quay-1'),
        ShowCaption('quay-1', on: false),
      ]);
      expect((rows.single.edit as TickPhotos).ids, {'square-1'});
      expect(rows.single.isOn, isTrue);
    });

    test('each go by what the ones before have done', () {
      final rows = _rows(const [
        TickPhotos({'square-1'}, on: true),
        TickPhotos({'square-1'}, on: false),
      ]);
      expect(rows, hasLength(2));
    });

    test('nothing the user did not write comes in with the rest', () {
      final rows = _rows(const [
        TickTexts({'quay-note', 'square-said', 'later-note'}, on: true),
      ], choice: _opened.copyWith(texts: {}));
      expect(
        [
          for (final row in rows)
            ((row.edit as TickTexts).ids.single, row.isOn),
        ],
        [
          ('quay-note', true),
          ('square-said', false),
          ('later-note', false),
        ],
      );
      expect(
        rows.map((row) => row.caution),
        [null, EventShareCaution.spoken, EventShareCaution.afterEvent],
      );
    });

    test('nothing from after the event comes in with the rest', () {
      final rows = _rows(const [
        TickPhotos({'square-1', 'later-1'}, on: true),
        FramePhoto('later-1', isCrop: false),
      ]);
      expect(rows.map((row) => row.isOn), [true, false, false]);
      expect((rows.first.edit as TickPhotos).ids, {'square-1'});
      expect(rows.last.caution, EventShareCaution.afterEvent);
    });

    test('who was there is for the user to put in', () {
      final row = _rows(const [ShowPeople(on: true)]).single;
      expect(row.isOn, isFalse);
      expect(row.caution, EventShareCaution.people);
      // Leaving them out is not.
      expect(
        _rows(
          const [ShowPeople(on: false)],
          choice: _opened.copyWith(hasPeople: true),
        ).single.isOn,
        isTrue,
      );
    });

    test('anything can be left out together', () {
      final rows = _rows(
        const [
          TickTexts({'square-said', 'later-note'}, on: false),
          TickPhotos({'later-1', 'quay-1'}, on: false),
        ],
        choice: _opened.copyWith(
          texts: {'square-said', 'later-note'},
          photos: {'later-1', 'quay-1'},
        ),
      );
      expect(rows, hasLength(2));
      expect(rows.every((row) => row.isOn), isTrue);
    });

    test('there is no map without places and no report without one', () {
      final source = _with([
        EventShareStop([shareItem('a', photo: true)]),
      ]);
      expect(
        _rows(const [
          ShowMap(on: false),
          ShowReport(on: true),
          ShowPeople(on: true),
        ], source: source),
        isEmpty,
      );
    });

    test('the words of a photo without a description are what was written', () {
      final source = _with([
        EventShareStop([
          shareItem('a', photo: true, caption: 'A crate of herring.'),
          shareItem('b', photo: true),
          shareItem('note', text: 'Late.', isNote: true),
          shareItem('secret', text: 'Hush.', isNote: true, isPrivate: true),
          shareItem('said', text: 'What a band.'),
        ]),
      ]);
      const choice = EventShareChoice(photos: {'a', 'b'});
      final rows = _rows(
        const [ShowCaption('a', on: true), ShowCaption('b', on: true)],
        source: source,
        choice: choice,
      );
      expect(rows.first.edit, isA<ShowCaption>());
      expect((rows.last.edit as TickTexts).ids, {'note'});
      expect(
        applied(choice, rows.map((row) => row.edit), source).captions,
        {'a'},
      );
    });

    test('one that asks, or has nothing drawn yet, is open', () {
      final rows = _rows([
        const AskWhichPhoto(['gone', 'quay-1'], ShowWhole.new),
        const FramePhoto('quay-1', isCrop: false),
        const FramePhoto('quay-1', isCrop: false, window: window),
      ]);
      expect(rows.map((row) => row.isOpen), [true, true, false]);
      expect((rows.first.edit as AskWhichPhoto).candidates, ['quay-1']);
      final off = _rows(const [ShowPeople(on: true)]).single.toggled();
      expect(off.isOn, isTrue);
      expect(off.caution, EventShareCaution.people);
    });
  });
}
