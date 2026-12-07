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
/// * the first content on the task is the capture:
///   [OnboardingEventName.firstAudioCaptured] when a take ran first,
///   [OnboardingEventName.typedCaptureUsed] when it was typed, and
///   [OnboardingEventName.makeTaskTapped] either way;
/// * a title on a task that was spoken is the marquee
///   [OnboardingEventName.realAha] — the words came back as a task. A title
///   the user typed is a task too, but not that moment.
class OnboardingTaskGuideFunnel {
  var _spoke = false;
  var _captured = false;
  var _landed = false;

  /// The events [phase] stands for, given the phases seen before it.
  List<OnboardingEventName> advance(OnboardingTaskGuidePhase phase) {
    switch (phase) {
      case OnboardingTaskGuidePhase.invite:
        return const [];
      case OnboardingTaskGuidePhase.listening:
        _spoke = true;
        return const [];
      case OnboardingTaskGuidePhase.thinking:
        return _capture();
      case OnboardingTaskGuidePhase.created:
        final events = _capture();
        if (_spoke && !_landed) {
          _landed = true;
          events.add(OnboardingEventName.realAha);
        }
        return events;
    }
  }

  List<OnboardingEventName> _capture() {
    if (_captured) return [];
    _captured = true;
    return [
      if (_spoke)
        OnboardingEventName.firstAudioCaptured
      else
        OnboardingEventName.typedCaptureUsed,
      OnboardingEventName.makeTaskTapped,
    ];
  }
}
