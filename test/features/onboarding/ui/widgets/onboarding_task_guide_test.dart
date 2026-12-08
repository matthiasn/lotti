import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/onboarding_event.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/companion/animation/mouth_track.dart';
import 'package:lotti/features/companion/rig/companion_painter.dart';
import 'package:lotti/features/companion/state/spoken_track.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/onboarding/model/onboarding_task_guide_phase.dart';
import 'package:lotti/features/onboarding/state/onboarding_task_guide_providers.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_companion.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_task_guide.dart';
import 'package:lotti/features/tasks/ui/widgets/task_page_guide.dart';
import 'package:lotti/features/tts/cloud/cloud_speech_synthesizer.dart';
import 'package:lotti/features/tts/state/tts_audio_player.dart';
import 'package:lotti/features/tts/state/tts_engine_provider.dart';
import 'package:lotti/features/tts/state/tts_model_repository.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/l10n/app_localizations_en.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../mocks/mocks.dart';
import '../../../../test_helper.dart';
import '../../../tts/test_utils.dart';

const _taskId = 'first-task';

/// The phase the task under the guide is in, set by each case.
class _Phase extends Notifier<OnboardingTaskGuidePhase> {
  @override
  OnboardingTaskGuidePhase build() => OnboardingTaskGuidePhase.invite;

  // A test double's one mutation; a setter would hide the intent.
  // ignore: use_setters_to_change_properties
  void move(OnboardingTaskGuidePhase phase) => state = phase;
}

final _phaseProvider = NotifierProvider<_Phase, OnboardingTaskGuidePhase>(
  _Phase.new,
);

/// Whether a saved recording is on the task under the guide — null while
/// that is not known.
class _Recording extends Notifier<bool?> {
  @override
  bool? build() => false;

  // A test double's one mutation; a setter would hide the intent.
  // ignore: use_setters_to_change_properties
  void resolve({required bool? saved}) => state = saved;
}

final _recordingProvider = NotifierProvider<_Recording, bool?>(_Recording.new);

/// A title on the task that its phase does not show: one that landed while
/// a take runs.
class _HiddenTitle extends Notifier<bool> {
  @override
  bool build() => false;

  void land() => state = true;
}

final _hiddenTitleProvider = NotifierProvider<_HiddenTitle, bool>(
  _HiddenTitle.new,
);

/// Her ticker runs for as long as she is on screen, so these tests pump a
/// fixed number of frames instead of settling.
Future<void> _pumpFrames(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

void main() {
  final messages = AppLocalizationsEn();
  late FakeTtsEngine engine;

  setUp(() => engine = FakeTtsEngine());

  /// Pumps a stand-in for the task page: the slot's guide, if one stands on
  /// [_taskId], above the page's own content.
  Future<ProviderContainer> pumpPage(
    WidgetTester tester, {
    OnboardingTaskGuidePhase phase = OnboardingTaskGuidePhase.invite,
    void Function(OnboardingEventName event)? onEvent,
    bool show = true,
    bool? recording = false,
  }) async {
    await tester.pumpWidget(
      RiverpodWidgetTestBench(
        overrides: [
          onboardingTaskGuidePhaseProvider(_taskId).overrideWith(
            (ref) => ref.watch(_phaseProvider),
          ),
          onboardingTaskHasTitleProvider(_taskId).overrideWith(
            (ref) =>
                ref.watch(_hiddenTitleProvider) ||
                ref.watch(_phaseProvider) == OnboardingTaskGuidePhase.created,
          ),
          onboardingTaskHasRecordingProvider(_taskId).overrideWith(
            (ref) => ref.watch(_recordingProvider),
          ),
          configFlagProvider.overrideWith(
            (ref, flagName) => Stream.value(true),
          ),
          ttsEngineProvider.overrideWithValue(engine),
          cloudSpeechSynthesizerProvider.overrideWithValue(
            FakeCloudSpeechSynthesizer(),
          ),
          ttsPlaybackControllerProvider.overrideWith(
            () => TtsPlaybackController(logger: MockDomainLogger()),
          ),
          ttsAudioPlayerProvider.overrideWithValue(FakeTtsAudioPlayer()),
          ttsModelRepositoryProvider.overrideWithValue(
            FakeTtsModelRepository(),
          ),
          spokenTrackLoaderProvider.overrideWithValue(
            (clip, text) => Completer<MouthTrack>().future,
          ),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            final guide = watchTaskPageGuide(ref, _taskId);
            return Column(
              children: [
                if (guide != null) Builder(builder: guide.builder),
                const Text('the task page'),
              ],
            );
          },
        ),
      ),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.text('the task page')),
    );
    container.read(_phaseProvider.notifier).move(phase);
    container.read(_recordingProvider.notifier).resolve(saved: recording);
    if (show) {
      showOnboardingTaskGuide(
        container.read(taskPageGuideProvider.notifier),
        taskId: _taskId,
        onEvent: onEvent,
      );
    }
    await _pumpFrames(tester);
    return container;
  }

  Future<void> move(
    WidgetTester tester,
    ProviderContainer container,
    OnboardingTaskGuidePhase phase,
  ) async {
    container.read(_phaseProvider.notifier).move(phase);
    await _pumpFrames(tester);
  }

  OnboardingCompanion companion(WidgetTester tester) =>
      tester.widget<OnboardingCompanion>(find.byType(OnboardingCompanion));

  group('showOnboardingTaskGuide', () {
    testWidgets('stands the guide on the task page, for that task', (
      tester,
    ) async {
      final container = await pumpPage(tester, show: false);
      expect(find.byType(OnboardingTaskGuide), findsNothing);

      showOnboardingTaskGuide(
        container.read(taskPageGuideProvider.notifier),
        taskId: _taskId,
      );
      await _pumpFrames(tester);

      expect(container.read(taskPageGuideProvider)?.taskId, _taskId);
      expect(
        tester
            .widget<OnboardingTaskGuide>(find.byType(OnboardingTaskGuide))
            .taskId,
        _taskId,
      );
      // Beside the page's own content, never instead of it.
      expect(find.text('the task page'), findsOneWidget);
    });
  });

  group('OnboardingTaskGuide — what she says', () {
    final cases = {
      OnboardingTaskGuidePhase.invite: (
        title: messages.onboardingTaskGuideInviteTitle,
        text: messages.onboardingTaskGuideInviteText,
      ),
      OnboardingTaskGuidePhase.listening: (
        title: messages.onboardingTaskGuideListeningTitle,
        text: messages.onboardingTaskGuideListeningText,
      ),
      OnboardingTaskGuidePhase.thinking: (
        title: messages.onboardingCaptureThinking,
        text: messages.onboardingTaskGuideThinkingText,
      ),
      OnboardingTaskGuidePhase.created: (
        title: messages.onboardingFirstTaskCreatedTitle,
        text: messages.onboardingTaskGuideCreatedText,
      ),
    };

    for (final MapEntry(key: phase, value: words) in cases.entries) {
      testWidgets('${phase.name}: its own words, on its own beat', (
        tester,
      ) async {
        await pumpPage(tester, phase: phase);

        expect(find.text(words.title), findsOneWidget);
        expect(find.text(words.text), findsOneWidget);
        expect(companion(tester).beat, OnboardingCompanionBeat.of(phase));
        // Every other phase's words are off the page.
        for (final other in cases.entries.where((e) => e.key != phase)) {
          expect(find.text(other.value.title), findsNothing);
          expect(find.text(other.value.text), findsNothing);
        }
      });
    }

    testWidgets('the words follow the task as it moves on', (tester) async {
      final container = await pumpPage(tester);
      expect(find.text(messages.onboardingTaskGuideInviteTitle), findsOne);

      await move(tester, container, OnboardingTaskGuidePhase.listening);
      expect(find.text(messages.onboardingTaskGuideListeningTitle), findsOne);
      expect(find.text(messages.onboardingTaskGuideInviteTitle), findsNothing);

      await move(tester, container, OnboardingTaskGuidePhase.created);
      expect(find.text(messages.onboardingFirstTaskCreatedTitle), findsOne);
    });
  });

  group('OnboardingTaskGuide — the companion', () {
    testWidgets('is a bust in a square box', (tester) async {
      await pumpPage(tester);

      expect(companion(tester).framing, CompanionFraming.bust);
      final box = tester.getSize(find.byKey(OnboardingTaskGuide.figureKey));
      expect(box.width, box.height);
      expect(box.width, greaterThan(0));
    });

    testWidgets('speaks the title and the text of the phase', (tester) async {
      await pumpPage(tester);

      final line =
          '${messages.onboardingTaskGuideInviteTitle} '
          '${messages.onboardingTaskGuideInviteText}';
      expect(companion(tester).line, line);
      expect(engine.calls.single.text, line);
    });

    testWidgets('says nothing while a take runs, so she never talks into '
        'the recording', (tester) async {
      await pumpPage(tester, phase: OnboardingTaskGuidePhase.listening);

      expect(companion(tester).line, isNull);
      expect(engine.calls, isEmpty);
    });
  });

  group('OnboardingTaskGuide — sending her away', () {
    testWidgets('"Got it" is offered only once the task is created', (
      tester,
    ) async {
      final container = await pumpPage(tester);

      for (final phase in OnboardingTaskGuidePhase.values) {
        await move(tester, container, phase);
        expect(
          find.widgetWithText(
            DesignSystemButton,
            messages.onboardingTaskGuideDismiss,
          ),
          phase == OnboardingTaskGuidePhase.created
              ? findsOneWidget
              : findsNothing,
          reason: phase.name,
        );
      }
    });

    testWidgets('"Got it" takes the guide off the page and leaves the page', (
      tester,
    ) async {
      final container = await pumpPage(
        tester,
        phase: OnboardingTaskGuidePhase.created,
      );

      await tester.tap(find.text(messages.onboardingTaskGuideDismiss));
      await _pumpFrames(tester);

      expect(container.read(taskPageGuideProvider), isNull);
      expect(find.byType(OnboardingTaskGuide), findsNothing);
      expect(find.text('the task page'), findsOneWidget);
    });

    for (final phase in OnboardingTaskGuidePhase.values) {
      testWidgets('the close button dismisses her while ${phase.name}', (
        tester,
      ) async {
        final container = await pumpPage(tester, phase: phase);

        await tester.tap(find.byTooltip('Close'));
        await _pumpFrames(tester);

        expect(container.read(taskPageGuideProvider), isNull);
        expect(find.byType(OnboardingTaskGuide), findsNothing);
      });
    }
  });

  group('OnboardingTaskGuide — the funnel', () {
    testWidgets('an empty task counts nothing', (tester) async {
      final events = <OnboardingEventName>[];
      await pumpPage(tester, onEvent: events.add);

      expect(events, isEmpty);
    });

    testWidgets('a spoken task counts its take, the hand-off and the title, '
        'each once and in order', (tester) async {
      final events = <OnboardingEventName>[];
      final container = await pumpPage(tester, onEvent: events.add);

      await move(tester, container, OnboardingTaskGuidePhase.listening);
      container.read(_recordingProvider.notifier).resolve(saved: true);
      await move(tester, container, OnboardingTaskGuidePhase.thinking);
      expect(events, [
        OnboardingEventName.firstAudioCaptured,
        OnboardingEventName.makeTaskTapped,
      ]);

      await move(tester, container, OnboardingTaskGuidePhase.created);
      expect(events, [
        OnboardingEventName.firstAudioCaptured,
        OnboardingEventName.makeTaskTapped,
        OnboardingEventName.realAha,
      ]);

      // A second take on the same task is not a second first task.
      await move(tester, container, OnboardingTaskGuidePhase.listening);
      await move(tester, container, OnboardingTaskGuidePhase.created);
      expect(events, hasLength(3));
    });

    // The take was discarded: nothing was saved, so nothing was spoken.
    testWidgets('a take that leaves no recording counts what follows as '
        'typed', (tester) async {
      final events = <OnboardingEventName>[];
      final container = await pumpPage(tester, onEvent: events.add);

      await move(tester, container, OnboardingTaskGuidePhase.listening);
      await move(tester, container, OnboardingTaskGuidePhase.invite);
      await move(tester, container, OnboardingTaskGuidePhase.created);

      expect(events, [
        OnboardingEventName.typedCaptureUsed,
        OnboardingEventName.makeTaskTapped,
      ]);
    });

    testWidgets('a title that lands while a take runs is seen then, so the '
        'take saved after it earns no aha', (tester) async {
      final events = <OnboardingEventName>[];
      final container = await pumpPage(tester, onEvent: events.add);

      await move(tester, container, OnboardingTaskGuidePhase.listening);
      container.read(_hiddenTitleProvider.notifier).land();
      await _pumpFrames(tester);
      expect(events, [
        OnboardingEventName.typedCaptureUsed,
        OnboardingEventName.makeTaskTapped,
      ]);

      container.read(_recordingProvider.notifier).resolve(saved: true);
      await move(tester, container, OnboardingTaskGuidePhase.created);
      expect(events, hasLength(2));
    });

    // The page came back to a titled task before what is linked under it
    // had loaded: the phase does not change again, the answer does.
    testWidgets('waits for what is linked under the task, and counts once '
        'it is known', (tester) async {
      final events = <OnboardingEventName>[];
      final container = await pumpPage(
        tester,
        phase: OnboardingTaskGuidePhase.created,
        onEvent: events.add,
        recording: null,
      );
      expect(events, isEmpty);

      container.read(_recordingProvider.notifier).resolve(saved: true);
      await _pumpFrames(tester);

      expect(events, [
        OnboardingEventName.firstAudioCaptured,
        OnboardingEventName.makeTaskTapped,
        OnboardingEventName.realAha,
      ]);
    });

    testWidgets('counts on arrival what happened while the page was away', (
      tester,
    ) async {
      final events = <OnboardingEventName>[];
      await pumpPage(
        tester,
        phase: OnboardingTaskGuidePhase.thinking,
        onEvent: events.add,
      );

      expect(events, [
        OnboardingEventName.typedCaptureUsed,
        OnboardingEventName.makeTaskTapped,
      ]);
    });

    testWidgets('a guide nobody measures follows the task all the same', (
      tester,
    ) async {
      final container = await pumpPage(
        tester,
        phase: OnboardingTaskGuidePhase.thinking,
      );

      await move(tester, container, OnboardingTaskGuidePhase.created);

      expect(tester.takeException(), isNull);
      expect(find.text(messages.onboardingFirstTaskCreatedTitle), findsOne);
      // The bookkeeping ran even with nobody listening.
      expect(
        container
            .read(onboardingTaskGuideFunnelProvider(_taskId))
            .advance(
              OnboardingTaskGuidePhase.created,
              hasTitle: true,
              hasRecording: false,
            ),
        isEmpty,
      );
    });
  });
}
