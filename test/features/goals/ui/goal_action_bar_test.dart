import 'dart:async';

import 'package:file_selector_platform_interface/file_selector_platform_interface.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/state/agent_chat_projection.dart';
import 'package:lotti/features/design_system/components/glass_strip.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/goals/state/goal_checkin_panel_providers.dart';
import 'package:lotti/features/goals/state/goal_checkin_providers.dart';
import 'package:lotti/features/goals/ui/goal_action_bar.dart';
import 'package:lotti/features/journal/ui/create/entry_creation_service.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/speech/state/recorder_state.dart';
import 'package:lotti/features/speech/ui/widgets/recording/action_bar_recording.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../helpers/stub_audio_recorder_controller.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../helpers/goal_check_in_fixtures.dart';

const _agentId = 'agent-1';
const _route = '/goals/details/agent-1';
const _question = 'What got in the way of Thursday’s session?';

/// The agent's open question, as a test sets it: a new wake asks again.
class _Questions extends Notifier<AgentChatMessage?> {
  new(this._initial);

  final AgentChatMessage? _initial;

  @override
  AgentChatMessage? build() => _initial;

  // ignore: use_setters_to_change_properties
  void ask(AgentChatMessage? question) => state = question;
}

/// The agent's question as the chat stores it: [id] tells one asking from
/// another in the same words.
AgentChatMessage? _asked(String? text, {String id = 'question-1'}) =>
    text == null
    ? null
    : AgentChatMessage(
        id: id,
        role: AgentChatRole.agent,
        text: text,
        createdAt: DateTime(2026, 8, 18, 7),
      );

AudioRecorderState _recorder({String? linkedId, bool live = false}) =>
    AudioRecorderState(
      status: live
          ? AudioRecorderStatus.recording
          : AudioRecorderStatus.stopped,
      progress: Duration(seconds: live ? 25 : 0),
      dBFS: live ? -100 : -160,
      inlineHostVisible: false,
      linkedId: linkedId,
    );

void main() {
  late MockEntryCreationService creation;
  late NotifierProvider<_Questions, AgentChatMessage?> questions;
  late int writes;
  late int adds;

  setUpAll(registerAllFallbackValues);

  setUp(() async {
    creation = MockEntryCreationService();
    writes = 0;
    adds = 0;
    await setUpTestGetIt();
    when(
      () => creation.startRecording(
        linkedId: any(named: 'linkedId'),
        categoryId: any(named: 'categoryId'),
      ),
    ).thenAnswer((_) async => null);
  });

  tearDown(tearDownTestGetIt);

  Future<void> pumpBar(
    WidgetTester tester, {
    double width = 800,
    AudioRecorderState? state,
    String? goalEntryId = 'goal-1',
    Future<String?> Function()? captureTarget,
    String? hostCategory = 'cat-1',
    String? goalRowCategory,
    String? question,
    bool withAdd = true,
    bool journals = false,
    ValueNotifier<bool>? shown,
  }) async {
    tester.view.physicalSize = Size(width, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The goal's page is the one on screen, so the bar is its home.
    final nav = MockNavService();
    final active = ValueNotifier<String>(_route);
    addTearDown(active.dispose);
    when(() => nav.activeRoute).thenAnswer((_) => active.value);
    when(() => nav.activeRouteChanges).thenReturn(active);
    questions = NotifierProvider<_Questions, AgentChatMessage?>(
      () => _Questions(_asked(question)),
    );
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        Align(
          alignment: Alignment.bottomCenter,
          child: ValueListenableBuilder<bool>(
            valueListenable: shown ?? ValueNotifier(true),
            builder: (context, show, _) => show
                ? GoalActionBar(
                    agentId: _agentId,
                    onWrite: () => writes++,
                    onAdd: withAdd ? () => adds++ : null,
                    categoryId: hostCategory,
                  )
                : const SizedBox.shrink(),
          ),
        ),
        mediaQueryData: MediaQueryData(size: Size(width, 600)),
        overrides: [
          entryCreationServiceProvider.overrideWithValue(creation),
          navServiceProvider.overrideWithValue(nav),
          audioRecorderControllerProvider.overrideWith(
            () => StubAudioRecorderController(state),
          ),
          goalOpenQuestionProvider(
            _agentId,
          ).overrideWith((ref) => ref.watch(questions)),
          goalEntryIdProvider(_agentId).overrideWithValue(goalEntryId),
          goalCaptureTargetProvider(_agentId).overrideWith(
            (ref) => captureTarget != null
                ? captureTarget()
                : Future.syncValue('goal-1'),
          ),
          goalCategoryIdProvider(
            _agentId,
          ).overrideWith((ref) async => goalRowCategory),
          if (journals)
            goalJournalProvider(
              _agentId,
            ).overrideWithValue((habitId: kJournalHabitId)),
        ],
      ),
    );
    await tester.pump();
  }

  testWidgets('records into the goal row in its category, writes and adds '
      'from their own buttons', (tester) async {
    await pumpBar(tester);
    expect(find.byType(DesignSystemGlassStrip), findsOneWidget);

    await tester.tap(find.byKey(GoalActionBar.micKey));
    await tester.pump();
    verify(
      () => creation.startRecording(linkedId: 'goal-1', categoryId: 'cat-1'),
    ).called(1);

    await tester.tap(find.byKey(GoalActionBar.writeKey));
    await tester.tap(find.byKey(GoalActionBar.addKey));
    expect(writes, 1);
    expect(adds, 1);
  });

  testWidgets('the three buttons sit on one line, mic first', (tester) async {
    await pumpBar(tester, width: 320);
    final rects = [
      for (final key in [
        GoalActionBar.micKey,
        GoalActionBar.writeKey,
        GoalActionBar.addKey,
      ])
        tester.getRect(find.byKey(key)),
    ];
    expect({for (final rect in rects) rect.top}, hasLength(1));
    expect(rects[0].left, lessThan(rects[1].left));
    expect(rects[1].left, lessThan(rects[2].left));
  });

  testWidgets('with nothing else to add there is no plus', (tester) async {
    await pumpBar(tester, withAdd: false);

    expect(find.byKey(GoalActionBar.addKey), findsNothing);
    expect(find.byKey(GoalActionBar.writeKey), findsOneWidget);
  });

  testWidgets('with no host category the take is filed in the goal row '
      'category', (tester) async {
    await pumpBar(tester, hostCategory: null, goalRowCategory: 'cat-row');

    await tester.tap(find.byKey(GoalActionBar.micKey));
    await tester.pump();

    verify(
      () => creation.startRecording(linkedId: 'goal-1', categoryId: 'cat-row'),
    ).called(1);
  });

  testWidgets('the take waits for the goal row rather than linking to a row '
      'that does not exist yet', (tester) async {
    final target = Completer<String?>();
    await pumpBar(tester, captureTarget: () => target.future);

    await tester.tap(find.byKey(GoalActionBar.micKey));
    await tester.pump();
    verifyNever(
      () => creation.startRecording(
        linkedId: any(named: 'linkedId'),
        categoryId: any(named: 'categoryId'),
      ),
    );

    target.complete('goal-row');
    await tester.pump();
    await tester.pump();
    verify(
      () => creation.startRecording(linkedId: 'goal-row', categoryId: 'cat-1'),
    ).called(1);
  });

  testWidgets('leaving the page while the goal row is read starts nothing '
      'and fails nothing', (tester) async {
    final target = Completer<String?>();
    final shown = ValueNotifier(true);
    addTearDown(shown.dispose);
    await pumpBar(tester, captureTarget: () => target.future, shown: shown);

    await tester.tap(find.byKey(GoalActionBar.micKey));
    await tester.pump();
    shown.value = false;
    await tester.pump();

    target.complete('goal-row');
    await tester.pump();
    await tester.pump();

    expect(tester.takeException(), isNull);
    verifyNever(
      () => creation.startRecording(
        linkedId: any(named: 'linkedId'),
        categoryId: any(named: 'categoryId'),
      ),
    );
  });

  testWidgets('a goal row that cannot be read records nothing and says so', (
    tester,
  ) async {
    await pumpBar(tester, captureTarget: () async => null);

    await tester.tap(find.byKey(GoalActionBar.micKey));
    await tester.pump();
    await tester.pump();

    verifyNever(
      () => creation.startRecording(
        linkedId: any(named: 'linkedId'),
        categoryId: any(named: 'categoryId'),
      ),
    );
    expect(find.text("This goal's page didn't load."), findsOneWidget);
  });

  testWidgets('a goal with the check-in panel records there, under the name '
      'of the day: the bar has no mic', (tester) async {
    await pumpBar(tester, journals: true);

    expect(find.byKey(GoalActionBar.micKey), findsNothing);
    expect(find.byKey(GoalActionBar.writeKey), findsOneWidget);
    expect(find.byKey(GoalActionBar.addKey), findsOneWidget);
  });

  testWidgets('with no goal row reachable at all there is no mic', (
    tester,
  ) async {
    await pumpBar(tester, goalEntryId: null);

    expect(find.byKey(GoalActionBar.micKey), findsNothing);
    expect(find.byKey(GoalActionBar.writeKey), findsOneWidget);
  });

  testWidgets("a take for this goal turns the mic into the Stop of the bar's "
      'recording row, with the running time', (tester) async {
    await pumpBar(tester, state: _recorder(linkedId: 'goal-1', live: true));

    expect(find.byKey(GoalActionBar.micKey), findsNothing);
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

  testWidgets("another subject's take leaves the mic in place", (tester) async {
    await pumpBar(tester, state: _recorder(linkedId: 'another', live: true));

    expect(find.byKey(GoalActionBar.micKey), findsOneWidget);
    expect(find.byKey(ActionBarRecording.bandKey), findsNothing);
  });

  group("the agent's question", () {
    testWidgets('floats above the strip and can be put away', (tester) async {
      await pumpBar(tester, question: _question);

      final bubble = find.byKey(GoalActionBar.questionKey);
      expect(find.text(_question), findsOneWidget);
      expect(
        tester.getRect(bubble).bottom,
        lessThanOrEqualTo(
          tester.getRect(find.byType(DesignSystemGlassStrip)).top,
        ),
      );

      await tester.tap(find.byKey(GoalActionBar.questionDismissKey));
      await tester.pump();
      expect(bubble, findsNothing);
    });

    testWidgets('stays above the bar while a take runs', (tester) async {
      await pumpBar(
        tester,
        question: _question,
        state: _recorder(linkedId: 'goal-1', live: true),
      );
      expect(find.text(_question), findsOneWidget);
      expect(
        tester.getRect(find.byKey(GoalActionBar.questionKey)).bottom,
        lessThanOrEqualTo(
          tester.getRect(find.byKey(ActionBarRecording.bandKey)).top,
        ),
      );
    });

    testWidgets('a new question shows even after the last was put away', (
      tester,
    ) async {
      await pumpBar(tester, question: _question);
      await tester.tap(find.byKey(GoalActionBar.questionDismissKey));
      await tester.pump();
      expect(find.text(_question), findsNothing);

      // The next wake asks another question.
      ProviderScope.containerOf(
            tester.element(find.byType(GoalActionBar)),
          )
          .read(questions.notifier)
          .ask(_asked('Did the floor routine help?', id: 'q2'));
      await tester.pump();

      expect(find.text('Did the floor routine help?'), findsOneWidget);
    });

    testWidgets('a later question in the same words shows again', (
      tester,
    ) async {
      await pumpBar(tester, question: _question);
      await tester.tap(find.byKey(GoalActionBar.questionDismissKey));
      await tester.pump();
      expect(find.text(_question), findsNothing);

      // Asked again on a later wake: a new message, the same words.
      ProviderScope.containerOf(
        tester.element(find.byType(GoalActionBar)),
      ).read(questions.notifier).ask(_asked(_question, id: 'question-2'));
      await tester.pump();

      expect(find.text(_question), findsOneWidget);
    });

    testWidgets('no question, or a blank one, shows no bubble', (tester) async {
      await pumpBar(tester, question: '   ');
      expect(find.byKey(GoalActionBar.questionKey), findsNothing);
    });
  });

  group('addGoalPhotos', () {
    late FakeFileSelectorPlatform files;

    setUp(() {
      final original = FileSelectorPlatform.instance;
      files = FakeFileSelectorPlatform();
      FileSelectorPlatform.instance = files;
      addTearDown(() => FileSelectorPlatform.instance = original);
      when(
        () => creation.pasteImage(
          any(),
          linkedId: any(named: 'linkedId'),
          categoryId: any(named: 'categoryId'),
          analysisTrigger: any(named: 'analysisTrigger'),
        ),
      ).thenAnswer((_) async {});
    });

    Future<void> add(
      WidgetTester tester, {
      required bool paste,
      String? target = 'goal-row',
    }) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          Consumer(
            builder: (context, ref, _) => TextButton(
              onPressed: () =>
                  addGoalPhotos(ref, agentId: _agentId, paste: paste),
              child: const Text('add'),
            ),
          ),
          overrides: [
            entryCreationServiceProvider.overrideWithValue(creation),
            goalCaptureTargetProvider(
              _agentId,
            ).overrideWith((ref) async => target),
            goalCategoryIdProvider(
              _agentId,
            ).overrideWith((ref) async => 'cat-row'),
          ],
        ),
      );
      await tester.tap(find.text('add'));
      await tester.pumpAndSettle();
    }

    testWidgets('pastes onto the goal row, in its category, and asks for no '
        'analysis', (tester) async {
      await add(tester, paste: true);

      final triggers = verify(
        () => creation.pasteImage(
          any(),
          linkedId: 'goal-row',
          categoryId: 'cat-row',
          analysisTrigger: captureAny(named: 'analysisTrigger'),
        ),
      ).captured;
      // Nothing about a goal's photo goes to a model.
      expect(triggers, [null]);
      expect(files.lastAcceptedTypeGroups, isNull);
    });

    testWidgets('opens the photo picker', (tester) async {
      await add(tester, paste: false);

      expect(files.lastAcceptedTypeGroups, isNotEmpty);
    });

    testWidgets('a goal whose row cannot be read takes no photo and says '
        'so', (tester) async {
      await add(tester, paste: true, target: null);

      verifyNever(
        () => creation.pasteImage(
          any(),
          linkedId: any(named: 'linkedId'),
          categoryId: any(named: 'categoryId'),
          analysisTrigger: any(named: 'analysisTrigger'),
        ),
      );
      expect(find.byType(DesignSystemToast), findsOneWidget);
    });
  });
}
