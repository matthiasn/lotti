import 'package:lotti/classes/onboarding_event.dart';

/// Where the first task stands while onboarding guides it on the task page.
///
/// Read from the task and the recorder as they are — there is no pipeline of
/// its own behind it, so the guide can only ever say what the page shows.
enum OnboardingTaskGuidePhase {
  /// The task has nothing on it yet: she points at the page's own actions.
  invite,

  /// A take linked to the task is running: she listens.
  listening,

  /// Something is on the task but it has no title yet: the recording is
  /// being transcribed and its agent has not named it.
  thinking,

  /// The task has a title: it is a task like any other.
  created,
}

/// The phase a task is in. A running take outranks everything, so she never
/// talks into a recording; after that a title means the task is there,
/// content without one means it is on its way, and neither means the page
/// is still waiting for the user.
OnboardingTaskGuidePhase onboardingTaskGuidePhase({
  required bool recording,
  required bool hasTitle,
  required bool hasContent,
}) {
  if (recording) return OnboardingTaskGuidePhase.listening;
  if (hasTitle) return OnboardingTaskGuidePhase.created;
  if (hasContent) return OnboardingTaskGuidePhase.thinking;
  return OnboardingTaskGuidePhase.invite;
}

/// Turns the phases one guided task passes through into the funnel events
/// they stand for, each at most once.
///
/// Whether the task was spoken is read off the task — a saved recording
/// linked to it — not off a take having run: a take can be discarded, and
/// leaves nothing behind.
///
/// * the first content on the task is the capture:
///   [OnboardingEventName.firstAudioCaptured] when a recording is on it,
///   [OnboardingEventName.typedCaptureUsed] when none is, and
///   [OnboardingEventName.makeTaskTapped] either way;
/// * the task's first title is the marquee [OnboardingEventName.realAha]
///   when a recording is on the task by then — the words came back as a
///   task. A title that arrives on a task with no recording is a task too,
///   but not that moment, and a recording made after it earns nothing.
class OnboardingTaskGuideFunnel {
  var _captured = false;
  var _titled = false;

  /// The events [phase] stands for, given the phases seen before it and
  /// whether a saved recording is on the task ([hasRecording]).
  List<OnboardingEventName> advance(
    OnboardingTaskGuidePhase phase, {
    required bool hasRecording,
  }) {
    switch (phase) {
      case OnboardingTaskGuidePhase.invite:
      case OnboardingTaskGuidePhase.listening:
        return const [];
      case OnboardingTaskGuidePhase.thinking:
        return _capture(hasRecording: hasRecording);
      case OnboardingTaskGuidePhase.created:
        final events = _capture(hasRecording: hasRecording);
        if (!_titled) {
          _titled = true;
          if (hasRecording) events.add(OnboardingEventName.realAha);
        }
        return events;
    }
  }

  List<OnboardingEventName> _capture({required bool hasRecording}) {
    if (_captured) return [];
    _captured = true;
    return [
      if (hasRecording)
        OnboardingEventName.firstAudioCaptured
      else
        OnboardingEventName.typedCaptureUsed,
      OnboardingEventName.makeTaskTapped,
    ];
  }
}
