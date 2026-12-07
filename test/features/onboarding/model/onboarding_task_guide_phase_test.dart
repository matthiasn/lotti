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

    test('an empty task and a running take count nothing yet', () {
      expect(funnel.advance(OnboardingTaskGuidePhase.invite), isEmpty);
      expect(funnel.advance(OnboardingTaskGuidePhase.listening), isEmpty);
    });

    test('a spoken task counts the voice capture, then the aha at its '
        'title', () {
      funnel
        ..advance(OnboardingTaskGuidePhase.invite)
        ..advance(OnboardingTaskGuidePhase.listening);

      expect(funnel.advance(OnboardingTaskGuidePhase.thinking), [
        OnboardingEventName.firstAudioCaptured,
        OnboardingEventName.makeTaskTapped,
      ]);
      expect(funnel.advance(OnboardingTaskGuidePhase.created), [
        OnboardingEventName.realAha,
      ]);
    });

    test('a spoken task whose title lands before the guide sees it think '
        'counts the capture and the aha together', () {
      funnel.advance(OnboardingTaskGuidePhase.listening);

      expect(funnel.advance(OnboardingTaskGuidePhase.created), [
        OnboardingEventName.firstAudioCaptured,
        OnboardingEventName.makeTaskTapped,
        OnboardingEventName.realAha,
      ]);
    });

    test('a typed note counts as a typed capture, and its title is not the '
        'aha', () {
      expect(funnel.advance(OnboardingTaskGuidePhase.thinking), [
        OnboardingEventName.typedCaptureUsed,
        OnboardingEventName.makeTaskTapped,
      ]);
      expect(funnel.advance(OnboardingTaskGuidePhase.created), isEmpty);
    });

    test('a typed title alone counts as a typed capture and no aha', () {
      expect(funnel.advance(OnboardingTaskGuidePhase.created), [
        OnboardingEventName.typedCaptureUsed,
        OnboardingEventName.makeTaskTapped,
      ]);
    });

    test('nothing is counted twice, whatever the task does next', () {
      final first = [
        ...funnel.advance(OnboardingTaskGuidePhase.listening),
        ...funnel.advance(OnboardingTaskGuidePhase.thinking),
        ...funnel.advance(OnboardingTaskGuidePhase.created),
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
        expect(funnel.advance(phase), isEmpty, reason: phase.name);
      }
    });

    test('a take started after a typed capture still earns the aha once the '
        'title lands', () {
      funnel
        ..advance(OnboardingTaskGuidePhase.thinking)
        ..advance(OnboardingTaskGuidePhase.listening);

      expect(funnel.advance(OnboardingTaskGuidePhase.created), [
        OnboardingEventName.realAha,
      ]);
    });
  });
}
