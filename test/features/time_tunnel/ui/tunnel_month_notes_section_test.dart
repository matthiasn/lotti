import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/design_system/components/chat_input/design_system_chat_input.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/speech/state/recording_session.dart';
import 'package:lotti/features/speech/ui/widgets/recording_playback.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_month_notes.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_month_notes_section.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../../widget_test_utils.dart';
import '../test_utils.dart';

void main() {
  setUpAll(registerAllFallbackValues);
  final november = DateTime(2026, 11);
  final id = tunnelMonthNotesId(november);
  final typed = testTextEntry.copyWith(
    meta: testTextEntry.meta.copyWith(
      id: 'typed',
      dateFrom: DateTime(2026, 12, 2),
    ),
    entryText: const EntryText(plainText: 'Cold, and worth it.\n'),
  );
  final spoken = penguinRecording(
    'spoken',
    DateTime(2026, 12, 6),
    'Pebble still laughs.',
  );

  late MockPersistenceLogic persistence;
  late MockRecordingSession session;
  late TunnelMonthDraft draft;
  late List<String> went;
  late List<JournalEntity> notes;

  setUp(() async {
    persistence = MockPersistenceLogic();
    session = MockRecordingSession();
    when(
      () => session.start(linkedId: any(named: 'linkedId')),
    ).thenAnswer((_) async => null);
    when(
      () => persistence.createMetadata(dateFrom: any(named: 'dateFrom')),
    ).thenAnswer((_) async => testTextEntry.meta);
    await setUpTestGetIt(
      additionalSetup: () => getIt
        ..allowReassignment = true
        ..registerSingleton<PersistenceLogic>(persistence),
    );
    draft = TunnelMonthDraft(november);
    went = [];
    notes = [typed, spoken];
  });
  tearDown(() async {
    draft.dispose();
    await tearDownTestGetIt();
  });

  Future<void> pump(WidgetTester tester, {bool isRecording = false}) async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: SingleChildScrollView(
            child: TunnelMonthNotesSection(
              month: november,
              goTo: (path) =>
                  () => went.add(path),
            ),
          ),
        ),
        overrides: [
          tunnelMonthNotesProvider(november).overrideWith((_) async => notes),
          tunnelMonthDraftProvider(november).overrideWithValue(draft),
          recordingSessionProvider.overrideWithValue(session),
          subjectTakeLiveProvider(id).overrideWithValue(isRecording),
        ],
      ),
    );
    await tester.pump();
  }

  void stores(FutureOr<bool?> Function() answer) => when(
    () => persistence.createDbEntity(any(), linkedId: any(named: 'linkedId')),
  ).thenAnswer((_) async => answer());

  final send = find.byKey(DesignSystemChatInputKeys.send);
  final mic = find.byKey(DesignSystemChatInputKeys.mic);

  testWidgets('shows each note as it was typed or said, with its day, and '
      'leads to it', (tester) async {
    await pump(tester);
    expect(find.text('Your notes'), findsOneWidget);
    expect(find.text('Cold, and worth it.'), findsOneWidget);
    expect(find.text('Dec 2, 2026'), findsOneWidget);
    expect(find.text('Pebble still laughs.'), findsOneWidget);
    expect(find.textContaining('Dec 6, 2026 · '), findsOneWidget);
    // Only what was spoken can be heard.
    expect(find.byType(RecordingPlayback), findsOneWidget);
    await tester.tap(find.text('Cold, and worth it.'));
    await tester.tap(find.text('Pebble still laughs.'));
    expect(went, ['/journal/typed', '/journal/spoken']);
  });

  testWidgets('keeps what is typed, and clears the field once it is saved', (
    tester,
  ) async {
    notes = [];
    stores(() => true);
    await pump(tester);
    expect(find.text('How was November?'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Long nights.');
    await tester.pump();
    await tester.tap(send);
    await tester.pump();
    await tester.pump();
    final entry =
        verify(
              () => persistence.createDbEntity(captureAny(), linkedId: id),
            ).captured.single
            as JournalEntry;
    expect(entry.entryText!.plainText.trim(), 'Long nights.');
    expect(draft.text.text, isEmpty);
    expect(find.byKey(DesignSystemChatInputKeys.error), findsNothing);
  });

  testWidgets('that could not be saved stays in the field, and can be sent '
      'again', (tester) async {
    var works = false;
    stores(() => works);
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'Long nights.');
    await tester.pump();
    await tester.tap(send);
    await tester.pump();
    await tester.pump();
    expect(draft.text.text, 'Long nights.');
    expect(find.textContaining('could not be saved'), findsOneWidget);
    works = true;
    await tester.tap(send);
    await tester.pump();
    await tester.pump();
    expect(draft.text.text, isEmpty);
    expect(find.textContaining('could not be saved'), findsNothing);
  });

  testWidgets('what is typed while one is saved is not lost, and nothing is '
      'saved twice', (tester) async {
    final saving = Completer<bool>();
    stores(() => saving.future);
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'Long nights.');
    await tester.pump();
    await tester.tap(send);
    await tester.pump();
    await tester.tap(send, warnIfMissed: false);
    await tester.enterText(find.byType(TextField), 'Long nights. And stars.');
    saving.complete(true);
    await tester.pump();
    await tester.pump();
    expect(draft.text.text, 'Long nights. And stars.');
    verify(() => persistence.createDbEntity(any(), linkedId: id)).called(1);
  });

  testWidgets('one that is saved after the user went on does not wait in the '
      'field to be sent again', (tester) async {
    final saving = Completer<bool>();
    stores(() => saving.future);
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'Long nights.');
    await tester.pump();
    await tester.tap(send);
    await tester.pumpWidget(const SizedBox());
    // Back before that, it cannot be sent a second time either.
    await pump(tester);
    expect(find.text('Long nights.'), findsOneWidget);
    await tester.tap(send, warnIfMissed: false);
    verify(() => persistence.createDbEntity(any(), linkedId: id)).called(1);
    saving.complete(true);
    await tester.pump();
    await tester.pump();
    expect(draft.text.text, isEmpty);
  });

  testWidgets('speaking one starts a recording on the month, once', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(mic);
    verify(() => session.start(linkedId: id)).called(1);
    await tester.pumpWidget(const SizedBox());
    await pump(tester, isRecording: true);
    await tester.tap(mic, warnIfMissed: false);
    verifyNever(() => session.start(linkedId: any(named: 'linkedId')));
  });
}
