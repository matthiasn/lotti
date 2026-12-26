import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/features/design_system/components/glass_strip.dart';
import 'package:lotti/features/relationships/repository/person_timeline_repository.dart';
import 'package:lotti/features/relationships/service/check_in_transcription_service.dart';
import 'package:lotti/features/relationships/service/person_capture_sorter.dart';
import 'package:lotti/features/relationships/state/person_capture_providers.dart';
import 'package:lotti/features/relationships/state/unsorted_capture_providers.dart';
import 'package:lotti/features/relationships/ui/widgets/person_capture_sheet.dart';
import 'package:lotti/features/relationships/ui/widgets/relationship_action_bar.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/speech/state/recorder_state.dart';
import 'package:lotti/features/speech/state/recording_session.dart';
import 'package:lotti/features/speech/ui/widgets/recording/action_bar_recording.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../helpers/stub_audio_recorder_controller.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../helpers/check_in_speech_fakes.dart';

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

  late MockRecordingSession session;
  late MockPersonTimelineRepository timeline;
  late StubCheckInTranscriptionService transcription;
  late MockDomainLogger logger;
  late MockSettingsDb settingsDb;
  late Map<String, String> settings;
  late Completer<String?> take;
  late int adds;

  setUpAll(registerAllFallbackValues);

  setUp(() async {
    await setUpTestGetIt();
    session = MockRecordingSession();
    timeline = MockPersonTimelineRepository();
    transcription = StubCheckInTranscriptionService(transcript: 'Called Pip.');
    logger = MockDomainLogger();
    settingsDb = MockSettingsDb();
    settings = {};
    adds = 0;
    when(
      () => session.start(
        linkedId: any(named: 'linkedId'),
        categoryId: any(named: 'categoryId'),
        transcriptionHandledByCaller: any(
          named: 'transcriptionHandledByCaller',
        ),
      ),
    ).thenAnswer((_) => take.future);
    when(
      () => timeline.addToTimeline(
        personId: any(named: 'personId'),
        entryId: any(named: 'entryId'),
      ),
    ).thenAnswer((_) async => true);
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
  });

  tearDown(tearDownTestGetIt);

  AudioRecorderState recording(String linkedId) => AudioRecorderState(
    status: AudioRecorderStatus.recording,
    progress: const Duration(seconds: 25),
    dBFS: -100,
    inlineHostVisible: false,
    linkedId: linkedId,
  );

  Future<void> pumpBar(
    WidgetTester tester, {
    AudioRecorderState? state,
    ValueNotifier<bool>? shown,
    ValueNotifier<bool>? onScreen,
  }) async {
    // Made inside the test's fake-async zone, so its completion is pumped.
    take = Completer<String?>();
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The person's page is the one on screen, so the bar is their home.
    final nav = MockNavService();
    final active = ValueNotifier<String>('/people/pip');
    addTearDown(active.dispose);
    when(() => nav.activeRoute).thenAnswer((_) => active.value);
    when(() => nav.activeRouteChanges).thenReturn(active);
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        Align(
          alignment: Alignment.bottomCenter,
          child: ValueListenableBuilder<bool>(
            valueListenable: shown ?? ValueNotifier(true),
            builder: (context, show, _) => show
                ? ValueListenableBuilder<bool>(
                    valueListenable: onScreen ?? ValueNotifier(true),
                    builder: (context, enabled, child) =>
                        TickerMode(enabled: enabled, child: child!),
                    child: RelationshipActionBar(
                      person: pip,
                      onAdd: () => adds++,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ),
        mediaQueryData: const MediaQueryData(size: Size(800, 600)),
        overrides: [
          recordingSessionProvider.overrideWithValue(session),
          navServiceProvider.overrideWithValue(nav),
          audioRecorderControllerProvider.overrideWith(
            () => StubAudioRecorderController(state),
          ),
          personTimelineRepositoryProvider.overrideWithValue(timeline),
          checkInTranscriptionServiceProvider.overrideWithValue(transcription),
          domainLoggerProvider.overrideWithValue(logger),
          settingsDbProvider.overrideWithValue(settingsDb),
          // No sorting model: the opened sheet keeps the take as a voice note.
          personCaptureSorterProvider.overrideWithValue(
            PersonCaptureSorter(
              modelFor: (_) async => null,
              generate: ({
                required prompt,
                required systemMessage,
                required model,
                required categoryId,
              }) async => const [],
            ),
          ),
        ],
      ),
    );
    await tester.pump();
  }

  Map<String, String> marked() {
    final raw = settings[unsortedCapturesKey];
    return raw == null
        ? const {}
        : Map<String, String>.from(jsonDecode(raw) as Map);
  }

  testWidgets('the mic, then the plus that names whose timeline it adds to', (
    tester,
  ) async {
    await pumpBar(tester);
    expect(find.byType(DesignSystemGlassStrip), findsOneWidget);

    final mic = tester.getRect(find.byKey(RelationshipActionBar.micKey));
    final add = tester.getRect(find.byKey(RelationshipActionBar.addKey));
    expect(mic.top, add.top);
    expect(mic.left, lessThan(add.left));
    expect(find.bySemanticsLabel("Add to Pip's timeline"), findsOneWidget);

    await tester.tap(find.byKey(RelationshipActionBar.addKey));
    expect(adds, 1);
  });

  testWidgets('the mic records about the person, in their category, and '
      'their capture transcribes the take itself', (tester) async {
    await pumpBar(tester);

    await tester.tap(find.byKey(RelationshipActionBar.micKey));
    await tester.pump();

    verify(
      () => session.start(
        linkedId: 'pip',
        categoryId: 'cat-1',
        transcriptionHandledByCaller: true,
      ),
    ).called(1);
  });

  testWidgets('a saved take opens Speak about Pip on it, to put it on the '
      'timeline and sort its words', (tester) async {
    await pumpBar(tester);
    await tester.tap(find.byKey(RelationshipActionBar.micKey));
    await tester.pump();

    take.complete('audio-1');
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    final sheet = tester.widget<PersonCaptureFlowView>(
      find.byType(PersonCaptureFlowView),
    );
    expect(sheet.recordedAudioId, 'audio-1');
    expect(sheet.person, pip);
  });

  testWidgets('a take that was discarded opens nothing', (tester) async {
    await pumpBar(tester);
    await tester.tap(find.byKey(RelationshipActionBar.micKey));
    await tester.pump();

    take.complete(null);
    await tester.pump();
    await tester.pump();

    expect(find.byType(PersonCaptureFlowView), findsNothing);
    verifyNever(
      () => timeline.addToTimeline(
        personId: any(named: 'personId'),
        entryId: any(named: 'entryId'),
      ),
    );
  });

  testWidgets('a take that ends after the page was left still lands on the '
      'timeline, marked for the sort, with its words on their way', (
    tester,
  ) async {
    final shown = ValueNotifier(true);
    addTearDown(shown.dispose);
    await pumpBar(tester, shown: shown);
    await tester.tap(find.byKey(RelationshipActionBar.micKey));
    await tester.pump();
    shown.value = false;
    await tester.pump();

    take.complete('audio-2');
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(tester.takeException(), isNull);
    expect(find.byType(PersonCaptureFlowView), findsNothing);
    verify(
      () => timeline.addToTimeline(personId: 'pip', entryId: 'audio-2'),
    ).called(1);
    expect(marked(), {'audio-2': 'pip'});
    expect(transcription.transcribeCalls, ['audio-2']);
  });

  testWidgets('a take that ends while another tab is on screen opens no '
      'sheet over it: it lands on the timeline, marked for the sort', (
    tester,
  ) async {
    final onScreen = ValueNotifier(true);
    addTearDown(onScreen.dispose);
    await pumpBar(tester, onScreen: onScreen);
    await tester.tap(find.byKey(RelationshipActionBar.micKey));
    await tester.pump();
    // The shell keeps the person page mounted, muted, under the Tasks tab.
    onScreen.value = false;
    await tester.pump();

    take.complete('audio-3');
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.byType(RelationshipActionBar), findsOneWidget);
    expect(find.byType(PersonCaptureFlowView), findsNothing);
    verify(
      () => timeline.addToTimeline(personId: 'pip', entryId: 'audio-3'),
    ).called(1);
    expect(marked(), {'audio-3': 'pip'});
  });

  testWidgets('a take that ends before the frame of a tab switch opens no '
      'sheet either', (tester) async {
    final onScreen = ValueNotifier(true);
    addTearDown(onScreen.dispose);
    await pumpBar(tester, onScreen: onScreen);
    await tester.tap(find.byKey(RelationshipActionBar.micKey));
    await tester.pump();
    onScreen.value = false;
    take.complete('audio-4');
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.byType(PersonCaptureFlowView), findsNothing);
    expect(marked(), {'audio-4': 'pip'});
  });

  testWidgets('a take that fails to start is logged, never thrown at the '
      'tap', (tester) async {
    when(
      () => logger.error(
        any<LogDomain>(),
        any<Object>(),
        stackTrace: any<StackTrace?>(named: 'stackTrace'),
        subDomain: any<String>(named: 'subDomain'),
        message: any<String>(named: 'message'),
      ),
    ).thenAnswer((_) async {});
    await pumpBar(tester);
    when(
      () => session.start(
        linkedId: any(named: 'linkedId'),
        categoryId: any(named: 'categoryId'),
        transcriptionHandledByCaller: any(
          named: 'transcriptionHandledByCaller',
        ),
      ),
    ).thenAnswer((_) async => throw StateError('microphone gone'));
    await tester.tap(find.byKey(RelationshipActionBar.micKey));
    await tester.pump();
    await tester.pump();

    expect(tester.takeException(), isNull);
    verify(
      () => logger.error(
        LogDomain.general,
        any<Object>(that: isA<StateError>()),
        stackTrace: any<StackTrace?>(named: 'stackTrace'),
        subDomain: 'RelationshipActionBar',
        message: any<String>(named: 'message'),
      ),
    ).called(1);
    expect(find.byType(PersonCaptureFlowView), findsNothing);
  });

  testWidgets('a take about this person turns the mic into the Stop of the '
      "bar's recording row, with the running time", (tester) async {
    await pumpBar(tester, state: recording('pip'));

    expect(find.byKey(RelationshipActionBar.micKey), findsNothing);
    final band = find.byKey(ActionBarRecording.bandKey);
    expect(band, findsOneWidget);
    expect(
      find.descendant(
        of: band,
        matching: find.byKey(ActionBarRecording.stopKey),
      ),
      findsOneWidget,
    );
    expect(
      tester.widget<Text>(find.byKey(ActionBarRecording.timeKey)).data,
      '00:25',
    );
  });

  testWidgets("someone else's take leaves the mic in place", (tester) async {
    await pumpBar(tester, state: recording('tilly'));

    expect(find.byKey(RelationshipActionBar.micKey), findsOneWidget);
    expect(find.byKey(ActionBarRecording.bandKey), findsNothing);
  });
}
