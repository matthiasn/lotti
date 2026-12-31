import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart' hide expect, group, setUp, test;
import 'package:glados/glados.dart' hide any;
import 'package:glados/glados.dart' as glados show any;
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/logic/event_share_marks.dart';

import '../event_share_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final words = EventSummaryWords(dsTokensLight);
  final style = dsTokensLight.typography.styles.body.bodySmall;

  group('the map', () {
    const box = Rect.fromLTWH(50, 300, 700, 200);
    List<EventSummaryMark> map(
      List<EventSummaryStop> placed, {
      double low = 0,
    }) => eventSummaryMap(
      placed,
      box: box,
      words: words,
      brightness: Brightness.light,
      low: low,
    );

    test('shows every number inside of it, and says who it is from', () {
      final marks = map([
        EventSummaryStop(number: 1, place: quay),
        EventSummaryStop(number: 2, place: square),
        EventSummaryStop(number: 3, place: hall),
      ], low: 60);

      final numbers = marks.whereType<NumberMark>();
      expect([for (final it in numbers) it.words.plainText], ['1', '2', '3']);
      final clear = Rect.fromLTRB(
        box.left,
        box.top,
        box.right,
        box.bottom - 60,
      );
      for (final number in numbers) {
        expect(clear.expandToInclude(number.box), clear);
      }
      final credit = marks.whereType<WordsMark>().single;
      expect(credit.words.plainText, '© OpenStreetMap');
      expect(box.expandToInclude(credit.box), box);
      expect(marks.whereType<MapMark>().single.taken, contains(credit.box));
    });

    test('puts the numbers of one place into one mark', () {
      final marks = map([
        EventSummaryStop(number: 1, place: quay),
        EventSummaryStop(number: 2, place: hall),
        EventSummaryStop(number: 3, place: quay),
      ]);
      expect(
        [for (final it in marks.whereType<NumberMark>()) it.words.plainText],
        ['1, 3', '2'],
      );
      expect(marks.whereType<MapMark>().single.trail, hasLength(3));
    });

    test('of a single stop has it in the middle', () {
      final marks = map([EventSummaryStop(number: 1, place: quay)]);
      final number = marks.whereType<NumberMark>().single;
      expect((number.centre - box.center).distance, lessThan(0.01));
    });
  });

  test('a mark moves with everything on it', () {
    const by = Offset(10, 20);
    final marks = [
      const PhotoMark('a', Rect.fromLTWH(0, 0, 10, 10), radius: 4),
      const ShadeMark(
        Rect.fromLTWH(0, 0, 10, 10),
        LinearGradient(colors: [Color(0x00000000), Color(0xFF000000)]),
      ),
      ...eventSummaryMap(
        [EventSummaryStop(number: 1, place: quay)],
        box: const Rect.fromLTWH(0, 0, 200, 200),
        words: words,
        brightness: Brightness.dark,
      ),
    ];
    Rect boxOf(EventSummaryMark mark) => switch (mark) {
      PhotoMark(:final box) ||
      ShadeMark(:final box) ||
      WordsMark(:final box) ||
      NumberMark(:final box) ||
      MapMark(:final box) => box,
    };
    for (final mark in marks) {
      expect(boxOf(mark.moved(by)), boxOf(mark).shift(by));
    }
    final map = marks.whereType<MapMark>().single;
    expect(map.moved(by).trail.single, map.trail.single + by);
    expect(map.moved(by).taken.first, map.taken.first.shift(by));
  });

  test('a text is divided after a sentence', () {
    final parts = words.parts(
      '${'It was loud. ' * 10}And then: cake.',
      style,
      width: 200,
      height: 60,
    );
    expect(parts.length, greaterThan(1));
    expect(parts.every((it) => it.endsWith('.')), isTrue);
  });

  Glados(
    glados.any.listWithLengthInRange(
      1,
      60,
      glados.any.choose(['a', 'loud', '🐧', '🐧🐧🐧', 'x' * 40, 'Cake.', '\n']),
    ),
    ExploreConfig(numRuns: 80),
  ).test('of a divided text nothing is lost and no part is too high', (some) {
    final text = some.join(' ');
    final parts = words.parts(text, style, width: 120, height: 50);

    String letters(String it) => it.replaceAll(RegExp(r'\s'), '');
    expect(letters(parts.join()), letters(text));
    for (final part in parts) {
      expect(
        words(part, style, width: 120).height,
        lessThanOrEqualTo(50),
        reason: part,
      );
      // Half an emoji is no text any more.
      expect(String.fromCharCodes(part.runes), part);
      expect(part.runes.every((it) => it & 0xFFFFF800 != 0xD800), isTrue);
    }
  }, tags: 'glados');
}
