import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/features/onboarding/model/onboarding_task_guide_phase.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/speech/state/recorder_state.dart';

/// The phase a guided first task is in, by its id: read from the task, what
/// is linked under it and the recorder.
///
/// "Something on the task" is what the task page itself counts as content: a
/// checklist, body text, or a linked entry such as the recording — not a
/// linked task, which the page shows in a section of its own. A task that
/// has not loaded yet reads as empty, as its page does.
final ProviderFamily<OnboardingTaskGuidePhase, String>
onboardingTaskGuidePhaseProvider = Provider.autoDispose
    .family<OnboardingTaskGuidePhase, String>((ref, taskId) {
      final entry = ref.watch(entryControllerProvider(taskId)).value?.entry;
      final task = entry is Task ? entry : null;
      final recording = ref.watch(
        audioRecorderControllerProvider.select(
          (state) => state.isActiveSessionFor(taskId),
        ),
      );
      final hasContent =
          (task?.data.checklistIds ?? const <String>[]).isNotEmpty ||
          (task?.entryText?.plainText.trim() ?? '').isNotEmpty ||
          ref.watch(hasNonTaskLinkedEntriesProvider(taskId));
      return onboardingTaskGuidePhase(
        recording: recording,
        hasTitle: ref.watch(onboardingTaskHasTitleProvider(taskId)),
        hasContent: hasContent,
      );
    }, name: 'onboardingTaskGuidePhaseProvider');

/// Whether a guided first task has a title, by its id — whatever else is
/// going on: a take running over it hides the title from the phase.
final ProviderFamily<bool, String> onboardingTaskHasTitleProvider = Provider
    .autoDispose
    .family<bool, String>((ref, taskId) {
      final entry = ref.watch(entryControllerProvider(taskId)).value?.entry;
      return entry is Task && entry.data.title.trim().isNotEmpty;
    }, name: 'onboardingTaskHasTitleProvider');

/// Whether a saved recording is linked under a guided first task, by its
/// id: what tells a spoken first task from a typed one. Null while that is
/// not known — the links, or an entry they point at, are still loading — so
/// a page that has just come back never reads "none" off an empty list.
final ProviderFamily<bool?, String> onboardingTaskHasRecordingProvider =
    Provider.autoDispose.family<bool?, String>((ref, taskId) {
      final links = ref.watch(linkedEntriesControllerProvider(taskId)).value;
      if (links == null) return null;
      var pending = false;
      for (final link in links) {
        final linked = ref.watch(entryControllerProvider(link.toId));
        if (linked.value?.entry is JournalAudio) return true;
        if (!linked.hasValue && !linked.hasError) pending = true;
      }
      return pending ? null : false;
    }, name: 'onboardingTaskHasRecordingProvider');

/// The funnel bookkeeping of a guided first task, by its id. Kept for the
/// session rather than with the guide's widget: the task page comes and goes
/// as the user navigates, and what was already counted must not be counted
/// again when it returns.
final ProviderFamily<OnboardingTaskGuideFunnel, String>
onboardingTaskGuideFunnelProvider =
    Provider.family<OnboardingTaskGuideFunnel, String>(
      (ref, taskId) => OnboardingTaskGuideFunnel(),
      name: 'onboardingTaskGuideFunnelProvider',
    );
