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

/// Turns what one guided task goes through into the funnel events it
/// stands for, each at most once.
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

  /// Whether the task had a title when it was last looked at — null before
  /// the first look.
  bool? _hadTitle;

  /// The events the task's state stands for, given what was seen before.
  ///
  /// [hasTitle] is the task's own, whatever the [phase]: a title can arrive
  /// while a take runs, when the phase still reads as listening.
  /// [hasRecording] is whether a saved recording is on the task — null
  /// while that is not known yet, when nothing is counted and, a title
  /// seen to land under a running take aside, nothing is marked as seen, so
  /// the answer can still count once it is there.
  List<OnboardingEventName> advance(
    OnboardingTaskGuidePhase phase, {
    required bool hasTitle,
    required bool? hasRecording,
  }) {
    final arrived = hasTitle && _hadTitle == false;
    _hadTitle = hasTitle;
    if (hasRecording == null) {
      // One thing is known even so: a title seen to arrive while a take
      // runs was not made from that take, so the recording it saves must
      // not pass for the words coming back. A title that was already there
      // says nothing of the kind — it waits for the answer like any other.
      if (arrived && phase == OnboardingTaskGuidePhase.listening) {
        _titled = true;
      }
      return const [];
    }
    final hasSomething =
        hasTitle ||
        phase == OnboardingTaskGuidePhase.thinking ||
        phase == OnboardingTaskGuidePhase.created;
    if (!hasSomething) return const [];
    final events = <OnboardingEventName>[];
    if (!_captured) {
      _captured = true;
      events
        ..add(
          hasRecording
              ? OnboardingEventName.firstAudioCaptured
              : OnboardingEventName.typedCaptureUsed,
        )
        ..add(OnboardingEventName.makeTaskTapped);
    }
    if (hasTitle && !_titled) {
      _titled = true;
      if (hasRecording) events.add(OnboardingEventName.realAha);
    }
    return events;
  }
}
