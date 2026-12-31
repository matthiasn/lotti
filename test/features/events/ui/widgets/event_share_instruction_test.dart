import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/spoken_take.dart';
import 'package:lotti/classes/transcript_correction.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_controller.dart';
import 'package:lotti/features/ai/state/subject_dictation_providers.dart';
import 'package:lotti/features/design_system/components/chat_input/design_system_chat_input.dart';
import 'package:lotti/features/events/logic/event_share_edit.dart';
import 'package:lotti/features/events/state/event_share_controller.dart';
import 'package:lotti/features/events/state/event_share_director.dart';
import 'package:lotti/features/events/ui/widgets/event_share_instruction.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../event_share_fixtures.dart';

/// The recorder the whole app shares, doing what the test says.
class _Recorder extends ChatRecorderController {
  int starts = 0;
  int stops = 0;
  int cancels = 0;

  /// Whether somebody asked to be given the recording itself.
  bool isKept = false;

  // ignore: use_setters_to_change_properties
  void now(ChatRecorderState next) => state = next;
  void hear(String transcript, {List<TranscriptCorrection> open = const []}) =>
      state = ChatRecorderState(
        status: ChatRecorderStatus.idle,
        amplitudeHistory: const [],
        transcript: transcript,
        corrections: open,
      );

  @override
  ChatRecorderState build() => const ChatRecorderState.initial();

  @override
  List<double> getNormalizedAmplitudeHistory() => const [0.4, 0.6];

  @override
  Future<void> start({
    ChatTranscriptionTargetResolver? resolveTranscriptionTarget,
    ChatCorrectionProposer? proposeCorrections,
    ChatDictionaryCategoryResolver? resolveDictionaryCategory,
    void Function(SpokenTake take)? onTake,
  }) async {
    starts++;
    isKept = onTake != null;
    state = const ChatRecorderState(
      status: ChatRecorderStatus.recording,
      amplitudeHistory: [],
    );
  }

  @override
  Future<void> stopAndTranscribe() async {
    stops++;
    state = const ChatRecorderState(
      status: ChatRecorderStatus.processing,
      amplitudeHistory: [],
    );
  }

  @override
  Future<void> cancel() async {
    cancels++;
    state = const ChatRecorderState.initial();
  }

  @override
  void clearResult() => state = const ChatRecorderState.initial();
}

void main() {
  late _Recorder recorder;
  late FakeEventShareInstructor instructor;
  late TextEditingController words;
  late ProviderContainer container;

  setUp(() {
    instructor = FakeEventShareInstructor();
    words = TextEditingController();
    addTearDown(words.dispose);
  });

  Future<void> pump(
    WidgetTester tester, {
    EventShareListeners listeners = (
      canAct: true,
      outside: const ['Iceberg AI'],
    ),
  }) async {
    final own = recorder = _Recorder();
    container = ProviderContainer(
      overrides: [
        chatRecorderControllerProvider.overrideWith(() => own),
        eventShareInstructorProvider.overrideWithValue(instructor),
        eventShareListenersProvider.overrideWith((ref, _) async => listeners),
        domainLoggerProvider.overrideWithValue(MockDomainLogger()),
        subjectDictationProvider.overrideWith(
          (ref, _) => SubjectDictation.unavailable(),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.read(eventShareChoiceProvider('gala').notifier).open(shareSource);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: makeTestableWidget2(
          Scaffold(
            body: ListView(
              children: [
                EventShareInstruction(
                  eventId: 'gala',
                  source: shareSource,
                  words: words,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  DesignSystemChatInput input(WidgetTester tester) =>
      tester.widget(find.byType(DesignSystemChatInput));

  Future<void> record(WidgetTester tester) async {
    input(tester).onStartRecording!();
    await tester.pump();
  }

  testWidgets('says who gets it before anything is said', (tester) async {
    await pump(tester);
    expect(find.textContaining('Iceberg AI gets your words'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await pump(tester, listeners: (canAct: true, outside: const []));
    expect(find.textContaining('gets'), findsNothing);
    expect(find.text('Stays on your devices'), findsOneWidget);
  });

  testWidgets('without a model there is a line, and nothing to speak into', (
    tester,
  ) async {
    await pump(tester, listeners: (canAct: false, outside: const []));
    expect(find.byType(DesignSystemChatInput), findsNothing);
    expect(find.byType(Text), findsOneWidget);
  });

  testWidgets('what is said lands in the field, and goes once it is sent', (
    tester,
  ) async {
    await pump(tester);
    words.text = 'No map. ';
    await record(tester);
    expect(input(tester).phase, DesignSystemChatInputPhase.recording);
    expect(find.textContaining('No photos.'), findsOneWidget);
    input(tester).onFinishRecording!();
    await tester.pump();
    expect(input(tester).phase, DesignSystemChatInputPhase.transcribing);
    recorder.hear(' Zoom into the clock ');
    await tester.pump();

    expect(words.text, 'No map. Zoom into the clock');
    expect(input(tester).phase, DesignSystemChatInputPhase.compose);
    expect(instructor.said, isEmpty);
    // The recording is given to nobody, and its words are not left behind.
    expect(recorder.isKept, isFalse);
    expect(recorder.state.transcript, isNull);

    input(tester).onSend!();
    await tester.pump();
    expect(instructor.said, ['No map. Zoom into the clock']);
  });

  testWidgets('a take that was begun elsewhere does not land here', (
    tester,
  ) async {
    await pump(tester);
    recorder.now(
      const ChatRecorderState(
        status: ChatRecorderStatus.recording,
        amplitudeHistory: [],
      ),
    );
    await tester.pump();
    expect(input(tester).phase, DesignSystemChatInputPhase.compose);
    expect(input(tester).onStartRecording, isNull);
    recorder.hear('Buy herring');
    await tester.pump();
    expect(words.text, isEmpty);
    expect(recorder.state.transcript, 'Buy herring');
  });

  testWidgets('a failed take says why, until the next', (tester) async {
    await pump(tester);
    await record(tester);
    recorder.now(
      const ChatRecorderState(
        status: ChatRecorderStatus.idle,
        amplitudeHistory: [],
        error: 'denied',
        errorKind: ChatRecorderErrorKind.permissionDenied,
      ),
    );
    await tester.pump();
    expect(input(tester).errorText, isNotEmpty);
    expect(input(tester).phase, DesignSystemChatInputPhase.compose);
    await record(tester);
    expect(input(tester).errorText, isNull);
    // Taken back by the user it is no error, and the next one can begin.
    input(tester).onCancelRecording!();
    await tester.pump();
    expect(input(tester).errorText, isNull);
    recorder.hear('Buy herring');
    await tester.pump();
    expect(words.text, isEmpty);
  });

  testWidgets('closed in the middle of a take, it ends', (tester) async {
    await pump(tester);
    await record(tester);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(recorder.cancels, 1);

    // One of somebody else goes on.
    await pump(tester);
    recorder.now(
      const ChatRecorderState(
        status: ChatRecorderStatus.recording,
        amplitudeHistory: [],
      ),
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(recorder.cancels, 0);
  });

  testWidgets('it can be stopped while it is thought about', (tester) async {
    await pump(tester);
    final answer = Completer<List<EventShareEdit>?>();
    instructor.answer = () => answer.future;
    words.text = 'No map';
    input(tester).onSend!();
    await tester.pump();
    expect(input(tester).enabled, isFalse);
    expect(input(tester).helperText, isNotNull);
    input(tester).onStop!();
    await tester.pump();
    expect(input(tester).enabled, isTrue);
    expect(words.text, 'No map');
    answer.complete(const [ShowMap(on: false)]);
    await tester.pump();
    expect(
      container.read(eventShareDirectorProvider('gala')).isOpen,
      isFalse,
    );
  });

  testWidgets('says why nothing came of it, and keeps the words', (
    tester,
  ) async {
    await pump(tester);
    final said = <String?>{};
    for (final answer in <Future<List<EventShareEdit>?> Function()>[
      () async => null,
      () async => const [],
      () => Future.error(StateError('no')),
    ]) {
      instructor.answer = answer;
      words.text = 'Make it nice';
      input(tester).onSend!();
      await tester.pump();
      await tester.pump();
      said.add(input(tester).errorText);
      expect(words.text, 'Make it nice');
    }
    expect(said, hasLength(3));
    expect(said, isNot(contains(null)));
  });
}
