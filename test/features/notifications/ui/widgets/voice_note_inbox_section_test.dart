import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/notifications/state/voice_note_inbox.dart';
import 'package:lotti/features/notifications/ui/widgets/voice_note_inbox_section.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

JournalAudio _note(
  String id, {
  String? text,
  List<AudioTranscript>? transcripts,
  Duration duration = const Duration(seconds: 74),
}) {
  final at = DateTime(2026, 12, 23, 8, 12);
  return JournalEntity.journalAudio(
    meta: Metadata(
      id: id,
      createdAt: at,
      updatedAt: at,
      dateFrom: at,
      dateTo: at,
    ),
    data: AudioData(
      dateFrom: at,
      dateTo: at,
      audioFile: '$id.m4a',
      audioDirectory: '/audio/',
      duration: duration,
      transcripts: transcripts,
    ),
    entryText: text == null ? null : EntryText(plainText: text),
  ) as JournalAudio;
}

AudioTranscript _transcript(String text, int hour) => AudioTranscript(
  created: DateTime(2026, 12, 23, hour),
  library: 'test',
  model: 'test',
  detectedLanguage: 'en',
  transcript: text,
);

/// A list the test can change, and that records what was dismissed.
class _Notes extends VoiceNoteInbox {
  new(this.initial);

  final List<JournalAudio> initial;
  final List<String> dismissed = [];
  final List<String> restored = [];
  Error? dismissFails;

  @override
  Future<List<JournalAudio>> build() async => initial;

  @override
  Future<void> dismiss(String id) async {
    if (dismissFails case final Error error) throw error;
    dismissed.add(id);
  }

  @override
  Future<void> restore(String id) async => restored.add(id);

  // The notifier keeps the last value across a loading or failed state, as
  // a real re-read does.
  // ignore: use_setters_to_change_properties
  void show(AsyncValue<List<JournalAudio>> next) => state = next;
}

void main() {
  Future<({List<String> opened, List<String> made})> pump(
    WidgetTester tester,
    _Notes notes, {
    bool divided = false,
    bool canMakeTask = true,
    bool showHeader = true,
  }) async {
    final opened = <String>[];
    final made = <String>[];
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        VoiceNoteInboxSection(
          divided: divided,
          showHeader: showHeader,
          onOpen: (note) => opened.add(note.meta.id),
          onMakeTask: canMakeTask ? (note) => made.add(note.meta.id) : null,
        ),
        overrides: [voiceNoteInboxProvider.overrideWith(() => notes)],
      ),
    );
    await tester.pump();
    return (opened: opened, made: made);
  }

  testWidgets('draws nothing while there is no voice note', (tester) async {
    await pump(tester, _Notes(const []), divided: true);

    expect(find.text('Voice notes without a task'), findsNothing);
    expect(find.byType(Divider), findsNothing);
    expect(tester.getSize(find.byType(VoiceNoteInboxSection)).height, 0);
  });

  testWidgets('lists each note with what was said, when and how long', (
    tester,
  ) async {
    await pump(
      tester,
      _Notes([
        _note('said', text: '  Order more herring  '),
        _note('silent', duration: const Duration(seconds: 23)),
      ]),
    );

    expect(find.text('Voice notes without a task'), findsOneWidget);
    expect(find.text('Order more herring'), findsOneWidget);
    // The day, the time and the length; the space before AM is the
    // locale's own, so the line is matched with a wildcard.
    expect(
      find.textContaining(RegExp(r'^Dec 23, 8:12.AM · 01:14$')),
      findsOneWidget,
    );
    // Nothing transcribed yet: when it was recorded names the note, and
    // the meta line says what it is.
    expect(find.textContaining(RegExp(r'^Dec 23, 8:12.AM$')), findsOneWidget);
    expect(find.text('Not transcribed yet · 00:23'), findsOneWidget);
    expect(find.text('Make it a task'), findsNWidgets(2));
    // The same close control an alert row ends in, named for what it does.
    expect(find.byTooltip('Keep as note'), findsNWidgets(2));
    expect(find.byIcon(LottiIcons.close), findsNWidgets(2));
    // Nothing above it to be set apart from.
    expect(find.byType(Divider), findsNothing);
  });

  testWidgets('leaves its name to the popover when told to', (tester) async {
    await pump(tester, _Notes([_note('a', text: 'A note')]), showHeader: false);

    expect(find.text('Voice notes without a task'), findsNothing);
    expect(find.text('A note'), findsOneWidget);
  });

  testWidgets('sets itself apart from alerts listed above', (tester) async {
    await pump(tester, _Notes([_note('a')]), divided: true);

    expect(find.byType(Divider), findsOneWidget);
  });

  testWidgets('offers no task button where no task can be made', (
    tester,
  ) async {
    final notes = _Notes([_note('a', text: 'A note')]);
    final calls = await pump(tester, notes, canMakeTask: false);

    expect(find.text('Make it a task'), findsNothing);
    // The rest of the row still works.
    await tester.tap(find.text('A note'));
    await tester.tap(find.byTooltip('Keep as note'));
    expect(calls.opened, ['a']);
    expect(notes.dismissed, ['a']);
  });

  testWidgets('"Keep as note" says what it did and can be taken back', (
    tester,
  ) async {
    final notes = _Notes([_note('a', text: 'A note')]);
    await pump(tester, notes);

    await tester.tap(find.byTooltip('Keep as note'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(notes.dismissed, ['a']);
    expect(find.text('Taken off this list'), findsOneWidget);
    expect(
      find.text('The recording is still in your logbook.'),
      findsOneWidget,
    );
    expect(notes.restored, isEmpty);

    await tester.tap(find.text('Undo'));
    await tester.pump();
    expect(notes.restored, ['a']);
  });

  testWidgets('says nothing when the note could not be taken off', (
    tester,
  ) async {
    final notes = _Notes([_note('a', text: 'A note')])
      ..dismissFails = StateError('disk full');
    await pump(tester, notes);

    await tester.tap(find.byTooltip('Keep as note'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
    expect(find.text('Taken off this list'), findsNothing);
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('each action reaches its own note', (tester) async {
    final notes = _Notes([
      _note('first', text: 'First note'),
      _note('second', text: 'Second note'),
    ]);
    final calls = await pump(tester, notes);

    await tester.tap(find.text('Make it a task').last);
    expect(calls.made, ['second']);

    await tester.tap(find.text('First note'));
    expect(calls.opened, ['first']);

    await tester.tap(find.byTooltip('Keep as note').last);
    expect(notes.dismissed, ['second']);
    // Dismissing is not opening.
    expect(calls.opened, ['first']);
    expect(calls.made, ['second']);
  });

  testWidgets('keeps its rows mounted while the list is read again and '
      'when that read fails', (tester) async {
    final notes = _Notes([_note('kept', text: 'Kept note')]);
    await pump(tester, notes);
    final row = tester.element(find.byKey(const ValueKey('kept')));

    notes.show(const AsyncLoading<List<JournalAudio>>());
    await tester.pump();
    expect(find.text('Kept note'), findsOneWidget);
    expect(tester.element(find.byKey(const ValueKey('kept'))), same(row));

    notes.show(
      AsyncError<List<JournalAudio>>(StateError('db gone'), StackTrace.empty),
    );
    await tester.pump();
    expect(find.text('Kept note'), findsOneWidget);
    expect(tester.element(find.byKey(const ValueKey('kept'))), same(row));

    // Fresh data replaces the row in place.
    notes.show(AsyncData([_note('kept', text: 'Kept, retitled')]));
    await tester.pump();
    expect(find.text('Kept, retitled'), findsOneWidget);
    expect(tester.element(find.byKey(const ValueKey('kept'))), same(row));
  });

  testWidgets('names a note in the weight an alert is named in', (
    tester,
  ) async {
    await pump(tester, _Notes([_note('a', text: 'A note')]));

    final context = tester.element(find.text('A note'));
    expect(
      tester.widget<Text>(find.text('A note')).style?.fontWeight,
      context.designTokens.typography.weight.semiBold,
    );
  });

  testWidgets('uses the mic glyph, not the alert bell', (tester) async {
    await pump(tester, _Notes([_note('a')]));

    expect(find.byIcon(LottiIcons.mic), findsOneWidget);
    expect(find.byIcon(LottiIcons.notificationActive), findsNothing);
  });

  group('voiceNoteInboxSnippet', () {
    test('prefers the entry text', () {
      expect(
        voiceNoteInboxSnippet(
          _note(
            'a',
            text: ' typed over ',
            transcripts: [_transcript('heard', 9)],
          ),
        ),
        'typed over',
      );
    });

    test('falls back to the latest transcript', () {
      expect(
        voiceNoteInboxSnippet(
          _note(
            'a',
            transcripts: [
              _transcript('first pass', 9),
              _transcript(' second pass ', 10),
            ],
          ),
        ),
        'second pass',
      );
    });

    test('runs line breaks and repeated spaces together', () {
      expect(
        voiceNoteInboxSnippet(_note('a', text: 'Order  more\n\nherring ')),
        'Order more herring',
      );
    });

    test('falls back to the latest transcript that says something when '
        'the entry text is blank', () {
      expect(
        voiceNoteInboxSnippet(
          _note(
            'a',
            text: ' \n ',
            transcripts: [
              _transcript('Order more herring', 8),
              _transcript('   ', 9),
            ],
          ),
        ),
        'Order more herring',
      );
    });

    test('is null when nothing was said or it is blank', () {
      expect(voiceNoteInboxSnippet(_note('a')), isNull);
      expect(voiceNoteInboxSnippet(_note('a', text: '   ')), isNull);
      expect(voiceNoteInboxSnippet(_note('a', transcripts: const [])), isNull);
    });
  });
}
