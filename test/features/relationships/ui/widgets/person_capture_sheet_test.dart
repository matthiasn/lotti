import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/features/agents/model/agent_report_provenance.dart';
import 'package:lotti/features/ai/ui/animation/ai_running_animation.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/spinners/design_system_spinner.dart';
import 'package:lotti/features/relationships/model/person_capture.dart';
import 'package:lotti/features/relationships/repository/person_timeline_repository.dart';
import 'package:lotti/features/relationships/service/check_in_transcription_service.dart';
import 'package:lotti/features/relationships/service/person_capture_filer.dart';
import 'package:lotti/features/relationships/service/person_capture_sort_tool.dart';
import 'package:lotti/features/relationships/service/person_capture_sorter.dart';
import 'package:lotti/features/relationships/state/person_capture_providers.dart';
import 'package:lotti/features/relationships/state/unsorted_capture_providers.dart';
import 'package:lotti/features/relationships/ui/widgets/person_capture_sheet.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/speech/ui/widgets/recording/inline_recorder.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../helpers/check_in_speech_fakes.dart';

/// Files nothing, records what it was asked to file, and hands back what
/// [remaining] says could not be.
class _FakeFiler implements PersonCaptureFiler {
  final calls = <({String audioId, List<PersonCaptureItem> items})>[];
  List<PersonCaptureItem> remaining = const [];
  Completer<void>? gate;
  bool throws = false;

  @override
  Future<List<PersonCaptureItem>> file({
    required RelationshipEntry person,
    required String audioId,
    required List<PersonCaptureItem> items,
    required DateTime now,
  }) async {
    calls.add((audioId: audioId, items: items));
    await gate?.future;
    if (throws) throw StateError('database locked');
    return remaining;
  }
}

/// A transcription service whose probe fails.
class _ThrowingProbe extends StubCheckInTranscriptionService {
  @override
  Future<bool> canTranscribe({required String relationshipId}) async =>
      throw StateError('profile store gone');
}

void main() {
  final now = DateTime(2026, 8, 13, 14, 5);
  final pip = RelationshipEntry(
    meta: Metadata(
      id: 'pip',
      createdAt: now,
      updatedAt: now,
      dateFrom: now,
      dateTo: now,
      categoryId: 'cat-1',
    ),
    data: RelationshipData(
      title: 'Commander Pip Frostbeak',
      nickname: 'Pip',
      status: RelationshipStatus.active(id: 's', createdAt: now, utcOffset: 0),
    ),
  );
  final model = (
    modelId: 'gemini-2.5-flash',
    provider: AiConfigInferenceProvider(
      id: 'provider-1',
      baseUrl: 'https://example.invalid',
      apiKey: 'key',
      name: 'Example Cloud',
      createdAt: now,
      inferenceProviderType: InferenceProviderType.gemini,
    ),
    route: const InferenceRouteSnapshot(
      providerModelId: 'gemini-2.5-flash',
      modelName: 'Gemini 2.5 Flash',
      servingProviderType: InferenceProviderType.gemini,
      servingProviderName: 'Example Cloud',
      runtimeSettings: {},
    ),
    supportsTools: true,
  );

  late FakeAudioRecorderController recorder;
  late StubCheckInTranscriptionService transcription;
  late MockPersonTimelineRepository timeline;
  late MockDomainLogger logger;
  late _FakeFiler filer;
  late PersonCaptureModel? sortModel;
  late FutureOr<List<ChatCompletionMessageToolCall>> Function() answer;
  late List<String> prompts;
  late Map<String, String> settings;
  late MockSettingsDb settingsDb;

  /// What the person page will offer to sort after this run, as stored.
  Map<String, String> marked() {
    final raw = settings[unsortedCapturesKey];
    return raw == null
        ? const {}
        : Map<String, String>.from(jsonDecode(raw) as Map);
  }

  ChatCompletionMessageToolCall call(
    List<Map<String, Object?>> items, {
    String? oneLiner,
  }) => ChatCompletionMessageToolCall(
    id: 'call-1',
    type: ChatCompletionMessageToolCallType.function,
    function: ChatCompletionMessageFunctionCall(
      name: personCaptureSortToolName,
      arguments: jsonEncode({'oneLiner': ?oneLiner, 'items': items}),
    ),
  );

  final twoItems = [
    {
      'kind': 'checkIn',
      'interactionType': 'call',
      'summary': 'Talked about the launch.',
      'bringUp': 'The krill contract.',
    },
    {'kind': 'task', 'title': 'Send the draft', 'dueDate': '2026-08-20'},
  ];

  setUpAll(registerAllFallbackValues);

  setUp(() {
    recorder = FakeAudioRecorderController();
    transcription = StubCheckInTranscriptionService(
      transcript: 'Called Pip about the launch. Send the draft by Thursday.',
    );
    timeline = MockPersonTimelineRepository();
    logger = MockDomainLogger();
    filer = _FakeFiler();
    sortModel = model;
    prompts = [];
    settings = {};
    settingsDb = MockSettingsDb();
    when(() => settingsDb.itemByKey(any())).thenAnswer(
      (invocation) async => settings[invocation.positionalArguments.first],
    );
    when(() => settingsDb.saveSettingsItem(any(), any())).thenAnswer((
      invocation,
    ) async {
      settings[invocation.positionalArguments[0] as String] =
          invocation.positionalArguments[1] as String;
      return 1;
    });
    answer = () => [call(twoItems)];
    when(
      () => timeline.addToTimeline(
        personId: any(named: 'personId'),
        entryId: any(named: 'entryId'),
      ),
    ).thenAnswer((_) async => true);
    when(
      () => timeline.saveRecordingSummary(
        audioId: any(named: 'audioId'),
        summary: any(named: 'summary'),
        modelId: any(named: 'modelId'),
        categoryId: any(named: 'categoryId'),
      ),
    ).thenAnswer((_) async => true);
    when(
      () => logger.error(
        any<LogDomain>(),
        any<Object>(),
        stackTrace: any<StackTrace?>(named: 'stackTrace'),
        subDomain: any<String>(named: 'subDomain'),
        message: any<String>(named: 'message'),
      ),
    ).thenAnswer((_) async {});
  });

  /// The recorder's level meter and the spinners animate for as long as
  /// they are up, so the tree never settles: pump a bounded while instead.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 15; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(
    WidgetTester tester, {
    ({String audioId, String transcript})? sortAgain,
    String? recordedAudioId,
  }) async {
    final sorter = PersonCaptureSorter(
      modelFor: (_) async => sortModel,
      generate:
          ({
            required prompt,
            required systemMessage,
            required model,
            required categoryId,
          }) async {
            prompts.add(prompt);
            return answer();
          },
    );
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        Builder(
          builder: (context) => TextButton(
            key: const ValueKey('open'),
            onPressed: () => showPersonCaptureSheet(
              context: context,
              person: pip,
              sortAgain: sortAgain,
              recordedAudioId: recordedAudioId,
            ),
            child: const Text('open'),
          ),
        ),
        overrides: [
          audioRecorderControllerProvider.overrideWith(() => recorder),
          checkInTranscriptionServiceProvider.overrideWithValue(transcription),
          personTimelineRepositoryProvider.overrideWithValue(timeline),
          personCaptureSorterProvider.overrideWithValue(sorter),
          personCaptureFilerProvider.overrideWithValue(filer),
          domainLoggerProvider.overrideWithValue(logger),
          settingsDbProvider.overrideWithValue(settingsDb),
        ],
      ),
    );
    await withClock(Clock.fixed(now), () async {
      await tester.tap(find.byKey(const ValueKey('open')));
      await settle(tester);
    });
  }

  Future<void> stop(WidgetTester tester) => withClock(
    Clock.fixed(now),
    () async {
      await tester.tap(find.byKey(const ValueKey('stop_recording')));
      await settle(tester);
    },
  );

  /// Taps [key], scrolled into view first: the sheet's actions sit under
  /// the review, below a test surface's fold.
  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(ValueKey(key)));
    await tester.pump();
    await tester.tap(find.byKey(ValueKey(key)));
  }

  DesignSystemButton button(WidgetTester tester, String key) =>
      tester.widget(find.byKey(ValueKey(key)));

  testWidgets('opens recording for the person: the title, the recorder, and '
      'not a word more — no hint, no model or provider name', (tester) async {
    await open(tester);

    expect(find.text('Speak about Pip'), findsOneWidget);
    expect(find.byType(InlineRecorder), findsOneWidget);
    // Everything else on the sheet is the recorder's own: its clock.
    final sheet = find.byType(PersonCaptureFlowView);
    expect(
      tester
          .widgetList<Text>(
            find.descendant(of: sheet, matching: find.byType(Text)),
          )
          .map((text) => text.data),
      ['00:00'],
    );
    expect(find.textContaining('Gemini'), findsNothing);
    expect(find.textContaining('Example Cloud'), findsNothing);
    expect(recorder.recordCalls.single.linkedId, 'pip');
    expect(recorder.categoryIds, contains('cat-1'));
    expect(prompts, isEmpty);
  });

  testWidgets("opened on a take the page's bar saved, it records nothing: "
      'the take goes on the timeline, marked, and its words are sorted for '
      'review', (tester) async {
    await open(tester, recordedAudioId: 'audio-9');

    expect(find.byType(InlineRecorder), findsNothing);
    expect(recorder.recordCalls, isEmpty);
    verify(
      () => timeline.addToTimeline(personId: 'pip', entryId: 'audio-9'),
    ).called(1);
    expect(transcription.transcribeCalls, ['audio-9']);
    expect(find.byKey(const ValueKey('person-capture-file')), findsOneWidget);
    // Closing it leaves the recorder's strip as it was: the sheet never
    // hosted the take.
    expect(recorder.inlineHostVisibleLog, isEmpty);
  });

  testWidgets('stopping puts the recording on the timeline, then its words '
      'are sorted for review, every item accepted', (tester) async {
    await open(tester);
    await stop(tester);

    verify(
      () => timeline.addToTimeline(personId: 'pip', entryId: 'audio-1'),
    ).called(1);
    expect(transcription.transcribeCalls, ['audio-1']);
    expect(transcription.transcribePeople, ['pip']);
    // The sort writes the capture's line; no second summary is asked for.
    expect(transcription.summarizeCalls, isEmpty);
    expect(prompts.single, contains('Called Pip about the launch.'));
    expect(find.text("Here's what I heard"), findsOneWidget);
    expect(
      find.text('Called Pip about the launch. Send the draft by Thursday.'),
      findsOneWidget,
    );
    expect(find.text('Log as a check-in'), findsOneWidget);
    expect(find.text('Talked about the launch.'), findsOneWidget);
    expect(find.text('Add a task'), findsOneWidget);
    expect(find.text('Send the draft'), findsOneWidget);
    expect(find.text('File 2 items'), findsOneWidget);
    // The review lives only in this sheet: until it ends, an app closed
    // here leaves the person page offering the sort.
    expect(marked(), {'audio-1': 'pip'});
  });

  testWidgets("the sort's one line is saved as the voice note's summary "
      'before the review opens; without one nothing is saved', (tester) async {
    answer = () => [call(twoItems, oneLiner: 'Pip called about the launch.')];
    await open(tester);
    await stop(tester);

    verify(
      () => timeline.saveRecordingSummary(
        audioId: 'audio-1',
        summary: 'Pip called about the launch.',
        modelId: 'gemini-2.5-flash',
        categoryId: 'cat-1',
      ),
    ).called(1);
    expect(find.text("Here's what I heard"), findsOneWidget);
  });

  testWidgets('a summary that cannot be saved is logged, and the review '
      'still opens', (tester) async {
    answer = () => [call(twoItems, oneLiner: 'Pip called.')];
    when(
      () => timeline.saveRecordingSummary(
        audioId: any(named: 'audioId'),
        summary: any(named: 'summary'),
        modelId: any(named: 'modelId'),
        categoryId: any(named: 'categoryId'),
      ),
    ).thenThrow(StateError('database locked'));
    await open(tester);
    await stop(tester);

    expect(find.text("Here's what I heard"), findsOneWidget);
    verify(
      () => logger.error(
        LogDomain.general,
        any<Object>(),
        stackTrace: any<StackTrace?>(named: 'stackTrace'),
        subDomain: 'PersonCaptureSheet',
        message: any<String>(named: 'message'),
      ),
    ).called(1);
  });

  testWidgets('Save files exactly the accepted items and closes', (
    tester,
  ) async {
    await open(tester);
    await stop(tester);

    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('person-capture-item-1')),
        matching: find.byKey(const ValueKey('person-capture-item-toggle')),
      ),
    );
    await settle(tester);
    expect(find.text('File 1 item'), findsOneWidget);
    await tapKey(tester, 'person-capture-file');
    await settle(tester);

    final filed = filer.calls.single;
    expect(filed.audioId, 'audio-1');
    expect(filed.items.single, isA<PersonCaptureCheckIn>());
    expect(
      (filed.items.single as PersonCaptureCheckIn).interactionType,
      CheckInInteractionType.call,
    );
    expect(find.text("Here's what I heard"), findsNothing);
    expect(recorder.inlineHostVisibleLog.last, isFalse);
    expect(marked(), isEmpty);
  });

  testWidgets('an item edited in review is filed as edited', (tester) async {
    await open(tester);
    await stop(tester);

    await tapKey(tester, 'person-capture-check-in-type');
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('check-in-type-inPerson')));
    await settle(tester);
    await tapKey(tester, 'person-capture-file');
    await settle(tester);

    expect(
      (filer.calls.single.items.first as PersonCaptureCheckIn).interactionType,
      CheckInInteractionType.inPerson,
    );
  });

  testWidgets('with everything set aside there is nothing to file', (
    tester,
  ) async {
    await open(tester);
    await stop(tester);
    for (final index in [0, 1]) {
      await tester.tap(
        find.descendant(
          of: find.byKey(ValueKey('person-capture-item-$index')),
          matching: find.byKey(const ValueKey('person-capture-item-toggle')),
        ),
      );
      await settle(tester);
    }

    expect(button(tester, 'person-capture-file').onPressed, isNull);
  });

  testWidgets('what could not be filed stays in review, said so, and the '
      'sheet holds while the filing runs', (tester) async {
    filer
      ..gate = Completer<void>()
      ..remaining = const [PersonCaptureTask(title: 'Send the draft')];
    await open(tester);
    await stop(tester);

    await tapKey(tester, 'person-capture-file');
    await tester.pump();
    expect(button(tester, 'person-capture-keep').onPressed, isNull);
    await tester.tap(find.byTooltip('Close'));
    await settle(tester);
    expect(find.text("Here's what I heard"), findsOneWidget);

    filer.gate!.complete();
    await settle(tester);
    expect(
      find.text('Some items could not be filed. They are still here.'),
      findsOneWidget,
    );
    expect(find.text('Send the draft'), findsOneWidget);
    expect(find.text('Talked about the launch.'), findsNothing);
    expect(find.text('File 1 item'), findsOneWidget);
    // The check-in is filed: a re-sort of the whole recording would file it
    // twice, so the person page no longer offers one.
    expect(marked(), isEmpty);
  });

  testWidgets('a filing that throws leaves the sheet usable, everything '
      'still in review', (tester) async {
    filer.throws = true;
    await open(tester);
    await stop(tester);

    await tapKey(tester, 'person-capture-file');
    await settle(tester);

    expect(
      find.text('Some items could not be filed. They are still here.'),
      findsOneWidget,
    );
    expect(find.text('File 2 items'), findsOneWidget);
    expect(button(tester, 'person-capture-file').onPressed, isNotNull);
    expect(button(tester, 'person-capture-keep').onPressed, isNotNull);
    // Nothing is known to be filed, so the sort stays offered.
    expect(marked(), {'audio-1': 'pip'});
  });

  testWidgets('Keep as a voice note closes without filing', (tester) async {
    await open(tester);
    await stop(tester);

    await tapKey(tester, 'person-capture-keep');
    await settle(tester);

    expect(filer.calls, isEmpty);
    expect(find.text("Here's what I heard"), findsNothing);
    expect(marked(), isEmpty);
  });

  for (final (name, setUpCase, copy, stillOffered)
      in <(String, void Function(), String, bool)>[
        (
          'nothing can transcribe',
          () => transcription.canTranscribeResult = false,
          'Saved as a voice note. Nothing can transcribe it yet.',
          false,
        ),
        (
          'no words came',
          () => transcription.transcript = '  ',
          'Saved as a voice note. No words came through.',
          true,
        ),
        (
          'no model can sort',
          () => sortModel = null,
          'Saved as a voice note, with its words. No model can sort it.',
          false,
        ),
        (
          'the sort fails',
          () => answer = () => throw StateError('offline'),
          'Saved as a voice note, with its words. Sorting did not work — use '
              'Sort this on its row to try again.',
          true,
        ),
        (
          'nothing is filed separately',
          () => answer = () => [call(const [])],
          'Saved as a voice note — nothing in it to file on its own.',
          false,
        ),
      ]) {
    testWidgets('when $name, it says the capture stayed a voice note, and '
        'Done closes', (tester) async {
      setUpCase();
      await open(tester);
      await stop(tester);

      expect(find.text(copy), findsOneWidget);
      // The probe asked about this person, so their category's profile is
      // the one that answers.
      expect(transcription.probedPeople, ['pip']);
      verify(
        () => timeline.addToTimeline(personId: 'pip', entryId: 'audio-1'),
      ).called(1);
      await tapKey(tester, 'person-capture-done');
      await settle(tester);
      expect(find.text(copy), findsNothing);
      // Words that may yet come, or a sort that may yet work, keep the
      // person page offering it; an ending that cannot change stops asking.
      expect(marked(), stillOffered ? {'audio-1': 'pip'} : isEmpty);
    });
  }

  testWidgets('while its words come it says it is listening, then sorting', (
    tester,
  ) async {
    final words = Completer<String?>();
    transcription = StubCheckInTranscriptionService(gate: words);
    final sorted = Completer<List<ChatCompletionMessageToolCall>>();
    answer = () => sorted.future;
    await open(tester);
    await stop(tester);

    expect(find.text('Listening back…'), findsOneWidget);
    // The app's AI-running bars, running — not a spinner.
    expect(
      tester
          .widget<AiThinkingShaderPresence>(
            find.byType(AiThinkingShaderPresence),
          )
          .isRunning,
      isTrue,
    );
    expect(find.byType(DesignSystemSpinner), findsNothing);
    words.complete('Called Pip.');
    await tester.pump();
    await tester.pump();
    expect(find.text('Sorting what you said…'), findsOneWidget);
    expect(find.byType(AiThinkingShaderPresence), findsOneWidget);
    sorted.complete([call(twoItems)]);
    await settle(tester);
    expect(find.text("Here's what I heard"), findsOneWidget);
  });

  testWidgets('a voice note the timeline could not take stops the capture '
      'there, says where the recording is, and is logged', (tester) async {
    when(
      () => timeline.addToTimeline(
        personId: any(named: 'personId'),
        entryId: any(named: 'entryId'),
      ),
    ).thenAnswer((_) async => false);
    await open(tester);
    await stop(tester);

    expect(
      find.text(
        "The recording is saved in your journal, but it could not be put on Pip's timeline.",
      ),
      findsOneWidget,
    );
    expect(transcription.transcribeCalls, isEmpty);
    expect(prompts, isEmpty);
    expect(marked(), isEmpty);
    await tapKey(tester, 'person-capture-done');
    await settle(tester);
    expect(find.text('Speak about Pip'), findsNothing);
    verify(
      () => logger.error(
        LogDomain.general,
        any<Object>(),
        stackTrace: any<StackTrace?>(named: 'stackTrace'),
        subDomain: 'PersonCaptureSheet',
        message: any<String>(named: 'message'),
      ),
    ).called(1);
  });

  testWidgets('a transcription probe that throws keeps the voice note', (
    tester,
  ) async {
    transcription = _ThrowingProbe();
    await open(tester);
    await stop(tester);

    expect(
      find.text('Saved as a voice note. Nothing can transcribe it yet.'),
      findsOneWidget,
    );
  });

  testWidgets('a timeline write that throws is logged too', (tester) async {
    when(
      () => timeline.addToTimeline(
        personId: any(named: 'personId'),
        entryId: any(named: 'entryId'),
      ),
    ).thenThrow(StateError('database locked'));
    await open(tester);
    await stop(tester);

    expect(
      find.text(
        "The recording is saved in your journal, but it could not be put on Pip's timeline.",
      ),
      findsOneWidget,
    );
    expect(transcription.transcribeCalls, isEmpty);
  });

  testWidgets('discarding the recording closes the sheet, writing nothing', (
    tester,
  ) async {
    await open(tester);

    await tester.tap(find.byKey(const ValueKey('cancel_recording')));
    await settle(tester);
    await tester.tap(find.text('Discard'));
    await settle(tester);

    expect(recorder.cancelCalls, 1);
    expect(find.text('Speak about Pip'), findsNothing);
    verifyNever(
      () => timeline.addToTimeline(
        personId: any(named: 'personId'),
        entryId: any(named: 'entryId'),
      ),
    );
  });

  testWidgets('while recording the sheet holds against its close', (
    tester,
  ) async {
    await open(tester);

    await tester.tap(find.byTooltip('Close'));
    await settle(tester);

    expect(find.text('Speak about Pip'), findsOneWidget);
  });

  testWidgets('a refused microphone says so, and Done closes', (tester) async {
    recorder.recordFailure = AudioRecordingFailure.permissionDenied;
    await open(tester);

    expect(find.byKey(const ValueKey('person-capture-ending')), findsOneWidget);
    await tapKey(tester, 'person-capture-done');
    await settle(tester);
    expect(find.text('Speak about Pip'), findsNothing);
  });

  testWidgets('Sort this opens straight on sorting the voice note it is on, '
      'and filing it stops the page offering it', (tester) async {
    settings[unsortedCapturesKey] = jsonEncode({
      'audio-9': 'pip',
      'audio-other': 'bo',
    });
    await open(
      tester,
      sortAgain: (audioId: 'audio-9', transcript: 'Old words.'),
    );

    expect(recorder.recordCalls, isEmpty);
    expect(prompts.single, contains('Old words.'));
    expect(find.text("Here's what I heard"), findsOneWidget);
    await tapKey(tester, 'person-capture-file');
    await settle(tester);
    expect(filer.calls.single.audioId, 'audio-9');
    expect(marked(), {'audio-other': 'bo'});
  });

  testWidgets('a sheet dismissed in review leaves the sort offered', (
    tester,
  ) async {
    await open(tester);
    await stop(tester);
    expect(find.text("Here's what I heard"), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await settle(tester);

    expect(find.text("Here's what I heard"), findsNothing);
    expect(filer.calls, isEmpty);
    expect(marked(), {'audio-1': 'pip'});
  });
}
