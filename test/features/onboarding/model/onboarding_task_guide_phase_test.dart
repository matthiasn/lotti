import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/onboarding_event.dart';
import 'package:lotti/features/onboarding/model/onboarding_task_guide_phase.dart';

void main() {
  group('onboardingTaskGuidePhase', () {
    // Every combination of the three inputs, so no ordering of the rules
    // can go unnoticed.
    const expected =
        <
          ({bool recording, bool hasTitle, bool hasContent}),
          OnboardingTaskGuidePhase
        >{
          (recording: false, hasTitle: false, hasContent: false):
              OnboardingTaskGuidePhase.invite,
          (recording: false, hasTitle: false, hasContent: true):
              OnboardingTaskGuidePhase.thinking,
          (recording: false, hasTitle: true, hasContent: false):
              OnboardingTaskGuidePhase.created,
          (recording: false, hasTitle: true, hasContent: true):
              OnboardingTaskGuidePhase.created,
          (recording: true, hasTitle: false, hasContent: false):
              OnboardingTaskGuidePhase.listening,
          (recording: true, hasTitle: false, hasContent: true):
              OnboardingTaskGuidePhase.listening,
          (recording: true, hasTitle: true, hasContent: false):
              OnboardingTaskGuidePhase.listening,
          (recording: true, hasTitle: true, hasContent: true):
              OnboardingTaskGuidePhase.listening,
        };

    for (final MapEntry(key: input, value: phase) in expected.entries) {
      test('$input is ${phase.name}', () {
        expect(
          onboardingTaskGuidePhase(
            recording: input.recording,
            hasTitle: input.hasTitle,
            hasContent: input.hasContent,
          ),
          phase,
        );
      });
    }
  });

  group('OnboardingTaskGuideFunnel', () {
    late OnboardingTaskGuideFunnel funnel;

    setUp(() => funnel = OnboardingTaskGuideFunnel());

    // A created task has its title by definition; [titled] is for the one
    // case the phase hides it, a take running over it.
    List<OnboardingEventName> advance(
      OnboardingTaskGuidePhase phase, {
      bool? recording = false,
      bool titled = false,
    }) => funnel.advance(
      phase,
      hasTitle: titled || phase == OnboardingTaskGuidePhase.created,
      hasRecording: recording,
    );

    test('an empty task and a running take count nothing yet', () {
      expect(advance(OnboardingTaskGuidePhase.invite), isEmpty);
      expect(advance(OnboardingTaskGuidePhase.listening), isEmpty);
    });

    test('a spoken task counts the voice capture, then the aha at its '
        'title', () {
      advance(OnboardingTaskGuidePhase.invite);
      advance(OnboardingTaskGuidePhase.listening);

      expect(advance(OnboardingTaskGuidePhase.thinking, recording: true), [
        OnboardingEventName.firstAudioCaptured,
        OnboardingEventName.makeTaskTapped,
      ]);
      expect(advance(OnboardingTaskGuidePhase.created, recording: true), [
        OnboardingEventName.realAha,
      ]);
    });

    test('a spoken task whose title lands before the guide sees it think '
        'counts the capture and the aha together', () {
      advance(OnboardingTaskGuidePhase.listening);

      expect(advance(OnboardingTaskGuidePhase.created, recording: true), [
        OnboardingEventName.firstAudioCaptured,
        OnboardingEventName.makeTaskTapped,
        OnboardingEventName.realAha,
      ]);
    });

    test('a typed note counts as a typed capture, and its title is not the '
        'aha', () {
      expect(advance(OnboardingTaskGuidePhase.thinking), [
        OnboardingEventName.typedCaptureUsed,
        OnboardingEventName.makeTaskTapped,
      ]);
      expect(advance(OnboardingTaskGuidePhase.created), isEmpty);
    });

    test('a typed title alone counts as a typed capture and no aha', () {
      expect(advance(OnboardingTaskGuidePhase.created), [
        OnboardingEventName.typedCaptureUsed,
        OnboardingEventName.makeTaskTapped,
      ]);
    });

    // A discarded take leaves no recording behind: what follows was typed.
    test('a take that was discarded is no voice capture: the title typed '
        'after it is a typed capture, with no aha', () {
      advance(OnboardingTaskGuidePhase.listening);
      advance(OnboardingTaskGuidePhase.invite);

      expect(advance(OnboardingTaskGuidePhase.created), [
        OnboardingEventName.typedCaptureUsed,
        OnboardingEventName.makeTaskTapped,
      ]);
    });

    // The title was already there: no words came back as a task.
    test('a recording made on a task that already had its title earns no '
        'aha', () {
      advance(OnboardingTaskGuidePhase.created);
      advance(OnboardingTaskGuidePhase.listening);

      expect(
        advance(OnboardingTaskGuidePhase.created, recording: true),
        isEmpty,
      );
    });

    // The phase still reads as listening, so the title would otherwise go
    // unseen and the take's own save would pass for the words coming back.
    test('a title that lands while a take runs is the first title: the '
        'take saved after it earns no aha', () {
      expect(
        advance(OnboardingTaskGuidePhase.listening, titled: true),
        [
          OnboardingEventName.typedCaptureUsed,
          OnboardingEventName.makeTaskTapped,
        ],
      );

      expect(
        advance(OnboardingTaskGuidePhase.created, recording: true),
        isEmpty,
      );
    });

    // A page that has just come back knows its phase before it knows what
    // is linked under the task.
    test('nothing is counted, or marked as seen, while it is not known '
        'whether a recording is on the task', () {
      expect(
        advance(OnboardingTaskGuidePhase.created, recording: null),
        isEmpty,
      );

      expect(advance(OnboardingTaskGuidePhase.created, recording: true), [
        OnboardingEventName.firstAudioCaptured,
        OnboardingEventName.makeTaskTapped,
        OnboardingEventName.realAha,
      ]);
    });

    // Unknown is no reason to forget the title: the take running over it
    // cannot be where it came from.
    test('a title that lands while a take runs and the recording answer is '
        'not known is still the first title: the take saved after it earns '
        'no aha', () {
      advance(OnboardingTaskGuidePhase.listening, recording: null);
      expect(
        advance(
          OnboardingTaskGuidePhase.listening,
          titled: true,
          recording: null,
        ),
        isEmpty,
      );

      expect(advance(OnboardingTaskGuidePhase.created, recording: true), [
        OnboardingEventName.firstAudioCaptured,
        OnboardingEventName.makeTaskTapped,
      ]);
    });

    // A page that came back to a titled task, and a new take started before
    // its recording had loaded: the title was there all along.
    test('a title already there when a take starts is not one that landed '
        'under it: the recording that then resolves still earns the aha', () {
      advance(OnboardingTaskGuidePhase.created, recording: null);
      advance(
        OnboardingTaskGuidePhase.listening,
        titled: true,
        recording: null,
      );

      expect(advance(OnboardingTaskGuidePhase.created, recording: true), [
        OnboardingEventName.firstAudioCaptured,
        OnboardingEventName.makeTaskTapped,
        OnboardingEventName.realAha,
      ]);
    });

    test('nothing is counted twice, whatever the task does next', () {
      final first = [
        ...advance(OnboardingTaskGuidePhase.listening),
        ...advance(OnboardingTaskGuidePhase.thinking, recording: true),
        ...advance(OnboardingTaskGuidePhase.created, recording: true),
      ];
      expect(first, hasLength(3));

      // A second take on the finished task, and the page coming back.
      for (final phase in [
        OnboardingTaskGuidePhase.listening,
        OnboardingTaskGuidePhase.thinking,
        OnboardingTaskGuidePhase.created,
        OnboardingTaskGuidePhase.invite,
        OnboardingTaskGuidePhase.created,
      ]) {
        expect(advance(phase, recording: true), isEmpty, reason: phase.name);
      }
    });

    test('a recording saved after a typed note still earns the aha once the '
        'first title lands', () {
      advance(OnboardingTaskGuidePhase.thinking);
      advance(OnboardingTaskGuidePhase.listening);

      expect(advance(OnboardingTaskGuidePhase.created, recording: true), [
        OnboardingEventName.realAha,
      ]);
    });
  });
}
