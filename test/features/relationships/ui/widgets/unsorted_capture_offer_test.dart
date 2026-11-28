import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/relationships/state/unsorted_capture_providers.dart';
import 'package:lotti/features/relationships/ui/widgets/unsorted_capture_offer.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../../widget_test_utils.dart';

/// The markers an earlier run left, without a settings read.
class _Marked extends UnsortedCaptures {
  _Marked(this.initial);

  final Map<String, String> initial;

  @override
  Future<Map<String, String>> build() async => initial;
}

void main() {
  final now = DateTime(2026, 11, 28, 20);

  JournalAudio voiceNote(String id, DateTime at, {String words = ''}) =>
      testAudioEntry.copyWith(
        meta: testAudioEntry.meta.copyWith(id: id, dateFrom: at),
        entryText: EntryText(plainText: words),
      );

  final spoken = voiceNote(
    'audio-1',
    DateTime(2026, 11, 28, 19, 28),
    words: 'Called Pip about the launch.',
  );

  late List<JournalAudio> sorted;
  late MockSettingsDb settingsDb;

  setUp(() {
    sorted = [];
    settingsDb = MockSettingsDb();
    when(
      () => settingsDb.saveSettingsItem(any(), any()),
    ).thenAnswer((_) async => 1);
  });

  Future<void> pump(
    WidgetTester tester, {
    required Map<String, String> marked,
    required List<JournalEntity> entries,
  }) async {
    await withClock(Clock.fixed(now), () async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          UnsortedCaptureOffer(
            relationshipId: 'pip',
            personName: 'Pip',
            entries: entries,
            onSort: sorted.add,
          ),
          overrides: [
            unsortedCapturesProvider.overrideWith(() => _Marked(marked)),
            settingsDbProvider.overrideWithValue(settingsDb),
          ],
        ),
      );
      await tester.pump();
    });
  }

  final offer = find.byKey(const ValueKey('person-unsorted-capture-offer'));

  testWidgets('a capture cut short before its review is offered with its '
      'time, and Sort this opens the sort on that voice note', (tester) async {
    await pump(tester, marked: {'audio-1': 'pip'}, entries: [spoken]);

    expect(offer, findsOneWidget);
    expect(find.text('Sort what you said about Pip?'), findsOneWidget);
    expect(find.text('Today 19:28'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('person-unsorted-capture-sort')),
    );
    await tester.pump();

    expect(sorted.single.meta.id, 'audio-1');
  });

  testWidgets('Keep as a voice note stops asking and forgets the marker', (
    tester,
  ) async {
    await pump(tester, marked: {'audio-1': 'pip'}, entries: [spoken]);

    await tester.tap(
      find.byKey(const ValueKey('person-unsorted-capture-keep')),
    );
    await tester.pump();

    expect(offer, findsNothing);
    expect(sorted, isEmpty);
    verify(
      () => settingsDb.saveSettingsItem(unsortedCapturesKey, '{}'),
    ).called(1);
  });

  testWidgets('with two cut short, the newest is offered', (tester) async {
    final older = voiceNote(
      'audio-0',
      DateTime(2026, 11, 27, 9),
      words: 'Older words.',
    );
    await pump(
      tester,
      marked: {'audio-0': 'pip', 'audio-1': 'pip'},
      entries: [spoken, older],
    );

    await tester.tap(
      find.byKey(const ValueKey('person-unsorted-capture-sort')),
    );
    await tester.pump();

    expect(sorted.single.meta.id, 'audio-1');
  });

  for (final (name, marked, entries) in [
    ('nothing is marked', <String, String>{}, [spoken]),
    ('the marker is about someone else', {'audio-1': 'bo'}, [spoken]),
    (
      'the voice note is no longer on the timeline',
      {'audio-1': 'pip'},
      <JournalEntity>[],
    ),
    (
      // The row's own Retry carries it until its words land.
      'the voice note has no words yet',
      {'audio-1': 'pip'},
      [voiceNote('audio-1', DateTime(2026, 11, 28, 19, 28), words: '  ')],
    ),
  ]) {
    testWidgets('nothing is offered when $name', (tester) async {
      await pump(tester, marked: marked, entries: entries);

      expect(offer, findsNothing);
    });
  }
}
