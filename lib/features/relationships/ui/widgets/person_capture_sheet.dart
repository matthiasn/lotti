import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/ai/ui/animation/ai_running_animation.dart';
import 'package:lotti/features/design_system/components/action_modal/ds_action_modal.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_modal_action_bar.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/relationships/model/person_capture.dart';
import 'package:lotti/features/relationships/model/person_capture_flow.dart';
import 'package:lotti/features/relationships/model/person_name.dart';
import 'package:lotti/features/relationships/repository/person_timeline_repository.dart';
import 'package:lotti/features/relationships/service/check_in_transcription_service.dart';
import 'package:lotti/features/relationships/state/person_capture_providers.dart';
import 'package:lotti/features/relationships/state/unsorted_capture_providers.dart';
import 'package:lotti/features/relationships/ui/widgets/check_in_detail_view.dart';
import 'package:lotti/features/relationships/ui/widgets/check_in_inline_recorder.dart';
import 'package:lotti/features/relationships/ui/widgets/check_in_speech_state.dart';
import 'package:lotti/features/relationships/ui/widgets/person_capture_review.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:material_ui/material_ui.dart';

/// Opens *Speak about Pip* (plan 2026-10-15, *Speak your mind*): the
/// recorder, then — once the recording is saved as a voice note on the
/// person's timeline — its words, then what they sort into, for the user to
/// review and file.
///
/// With [recordedAudioId] it opens on a take the person page's bar just
/// saved, and goes on from there: the timeline, the words, the sort. With
/// [sortAgain] it opens on a voice note already recorded and heard — *Sort
/// this* on its timeline row — and goes straight to sorting its words.
Future<void> showPersonCaptureSheet({
  required BuildContext context,
  required RelationshipEntry person,
  String? recordedAudioId,
  ({String audioId, String transcript})? sortAgain,
}) async {
  final recorder = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(audioRecorderControllerProvider.notifier);
  try {
    await DsActionModal.show<void>(
      context: context,
      title: context.messages.relationshipCaptureTitle(person.shortName),
      builder: (sheetContext) => PersonCaptureFlowView(
        person: person,
        recordedAudioId: recordedAudioId,
        sortAgain: sortAgain,
      ),
    );
  } finally {
    // The recorder hides the recording strip while it is up; a sheet gone
    // mid-take hands the take to the strip, for it to be stopped there.
    if (sortAgain == null && recordedAudioId == null) {
      recorder.setInlineHostVisible(visible: false);
    }
  }
}

/// The sheet's body: one capture, from the recorder to the filing, driven
/// by [personCaptureNext].
class PersonCaptureFlowView extends ConsumerStatefulWidget {
  const PersonCaptureFlowView({
    required this.person,
    this.recordedAudioId,
    this.sortAgain,
    super.key,
  });

  final RelationshipEntry person;

  /// A take already saved — by the person page's bar — to go on from.
  final String? recordedAudioId;
  final ({String audioId, String transcript})? sortAgain;

  @override
  ConsumerState<PersonCaptureFlowView> createState() =>
      _PersonCaptureFlowViewState();
}

class _PersonCaptureFlowViewState extends ConsumerState<PersonCaptureFlowView> {
  late PersonCapturePhase _phase;
  CheckInTranscriptWait? _wait;
  CheckInSpeechFailureKind? _failure;

  /// The recording was saved but could not be put on the timeline: the
  /// capture stops there, rather than sort and file what the person's page
  /// would never show.
  var _notPlaced = false;
  String? _error;
  var _filing = false;

  @override
  void initState() {
    super.initState();
    final again = widget.sortAgain;
    final recorded = widget.recordedAudioId;
    if (again == null) {
      _phase = const PersonCaptureRecording();
      if (recorded != null) {
        // Recorded already: the sheet takes it from the save on, and never
        // stands its own recorder up.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _onRecorded(recorded, Duration.zero);
        });
      }
    } else {
      _phase = personCaptureNext(
        PersonCaptureVoiceNote(again.audioId, PersonCaptureKept.closed),
        PersonCaptureSortAgain(again.audioId, again.transcript),
      );
      // Each step handles its own failures, so nothing is lost by not
      // awaiting it here.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _sort();
      });
    }
  }

  @override
  void dispose() {
    // Leaving stops listening, not the work: a transcript still being
    // written lands on the voice note, where the timeline shows it.
    _wait?.cancel();
    super.dispose();
  }

  void _go(PersonCaptureEvent event) {
    if (!mounted) return;
    setState(() => _phase = personCaptureNext(_phase, event));
    // An ending the user saw answers the person page's offer to sort the
    // voice note; words that never came or a failed sort leave it asking.
    final ended = switch (_phase) {
      PersonCaptureFiled(:final audioId) => audioId,
      PersonCaptureVoiceNote(:final audioId, :final reason)
          when reason != PersonCaptureKept.noWords &&
              reason != PersonCaptureKept.sortFailed =>
        audioId,
      _ => null,
    };
    if (ended != null) {
      // Not awaited: the notifier logs its own failures and never throws.
      ref.read(unsortedCapturesProvider.notifier).remove(ended);
    }
    if (_phase case PersonCaptureDiscarded() || PersonCaptureFiled()) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _onRecorded(String audioId, Duration _) async {
    final transcription = ref.read(checkInTranscriptionServiceProvider);
    final placed = await placePersonCapture(
      timeline: ref.read(personTimelineRepositoryProvider),
      unsorted: ref.read(unsortedCapturesProvider.notifier),
      logger: ref.read(domainLoggerProvider),
      personId: widget.person.meta.id,
      audioId: audioId,
    );
    if (!placed) {
      if (!mounted) return;
      setState(() => _notPlaced = true);
      _go(PersonCaptureSaved(audioId, canTranscribe: false));
      return;
    }
    bool canTranscribe;
    try {
      canTranscribe = await transcription.canTranscribe(
        relationshipId: widget.person.meta.id,
      );
    } catch (error, stackTrace) {
      // A probe that fails is a transcriber that is not there: the capture
      // stays the voice note it already is.
      _log(error, stackTrace);
      canTranscribe = false;
    }
    _go(PersonCaptureSaved(audioId, canTranscribe: canTranscribe));
    if (_phase is! PersonCaptureTranscribing) return;
    final wait = _wait = transcription.transcribe(
      audioEntryId: audioId,
      relationshipId: widget.person.meta.id,
    );
    _go(PersonCaptureHeard(await wait.result));
    if (_phase is PersonCaptureSorting) await _sort();
  }

  Future<void> _sort() async {
    final phase = _phase;
    if (phase is! PersonCaptureSorting) return;
    final timeline = ref.read(personTimelineRepositoryProvider);
    final sort = await ref
        .read(personCaptureSorterProvider)
        .sort(
          person: widget.person,
          transcript: phase.transcript,
          now: clock.now(),
        );
    // The one line the sort wrote is the voice note's label on the timeline,
    // whatever the review does next: saved before it opens.
    final summary = sort.summary;
    final modelId = sort.modelId;
    if (summary != null && modelId != null) {
      try {
        await timeline.saveRecordingSummary(
          audioId: phase.audioId,
          summary: summary,
          modelId: modelId,
          categoryId: widget.person.meta.categoryId,
        );
      } catch (error, stackTrace) {
        _log(error, stackTrace);
      }
    }
    _go(PersonCaptureSortedAs(sort));
  }

  Future<void> _file(PersonCaptureReview review) async {
    final failed = context.messages.relationshipCaptureFileFailed;
    final unsorted = ref.read(unsortedCapturesProvider.notifier);
    setState(() {
      _filing = true;
      _error = null;
    });
    List<PersonCaptureItem> remaining;
    try {
      remaining = await ref
          .read(personCaptureFilerProvider)
          .file(
            person: widget.person,
            audioId: review.audioId,
            items: review.accepted,
            now: clock.now(),
          );
    } catch (error, stackTrace) {
      // Whatever went wrong, the sheet leaves its filing state: nothing is
      // known to be filed, so everything stays in review.
      _log(error, stackTrace);
      remaining = review.accepted;
    }
    // Something was filed: a later re-sort of the whole recording would
    // propose it again and file it twice, so the person page stops offering
    // one. What is left stays in this review.
    if (remaining.length < review.accepted.length) {
      await unsorted.remove(review.audioId);
    }
    if (!mounted) return;
    setState(() {
      _filing = false;
      if (remaining.isNotEmpty) _error = failed;
    });
    _go(PersonCaptureFiledItems(remaining: remaining));
  }

  void _log(Object error, [StackTrace? stackTrace]) => ref
      .read(domainLoggerProvider)
      .error(
        LogDomain.general,
        error,
        stackTrace: stackTrace,
        subDomain: 'PersonCaptureSheet',
        message: 'a step of a person capture failed',
      );

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final failure = _failure;
    final body = switch (_phase) {
      _ when _notPlaced => _Ending(
        text: messages.relationshipCaptureNotPlaced(widget.person.shortName),
      ),
      _ when failure != null => _Ending(
        text: checkInRecordingFailureCopy(messages, failure).$2,
        title: checkInRecordingFailureCopy(messages, failure).$1,
      ),
      // A take the bar saved is being put on the timeline.
      PersonCaptureRecording() when widget.recordedAudioId != null => _Working(
        key: const ValueKey('person-capture-listening'),
        text: messages.relationshipCaptureListening,
      ),
      PersonCaptureRecording() => _Recording(
        person: widget.person,
        onRecorded: _onRecorded,
        onDiscarded: () => _go(const PersonCaptureThrownAway()),
        onFailed: (kind) => setState(() => _failure = kind),
      ),
      PersonCaptureTranscribing() => _Working(
        key: const ValueKey('person-capture-listening'),
        text: messages.relationshipCaptureListening,
      ),
      PersonCaptureSorting() => _Working(
        key: const ValueKey('person-capture-sorting'),
        text: messages.relationshipCaptureSorting,
      ),
      final PersonCaptureReview review => PersonCaptureReviewView(
        review: review,
        now: clock.now(),
        enabled: !_filing,
        error: _error,
        onToggle: (index) => _go(PersonCaptureToggled(index)),
        onEdit: (index, item) => _go(PersonCaptureEdited(index, item)),
      ),
      PersonCaptureVoiceNote(:final reason) => _Ending(
        text: _keptCopy(context, reason),
      ),
      // Both close the sheet as they arrive.
      PersonCaptureDiscarded() || PersonCaptureFiled() => const SizedBox(),
    };
    final review = _phase is PersonCaptureReview
        ? _phase as PersonCaptureReview
        : null;
    final actions = switch (_phase) {
      PersonCaptureRecording() when failure == null => null,
      _ when review != null => DesignSystemModalActionBar(
        primary: DesignSystemButton(
          key: const ValueKey('person-capture-file'),
          label: messages.relationshipCaptureFile(review.accepted.length),
          size: DesignSystemButtonSize.large,
          fullWidth: true,
          onPressed: _filing || review.accepted.isEmpty
              ? null
              : () => _file(review),
        ),
        secondary: [
          DesignSystemButton(
            key: const ValueKey('person-capture-keep'),
            label: messages.relationshipCaptureKeepVoiceNote,
            variant: DesignSystemButtonVariant.quiet,
            onPressed: _filing
                ? null
                : () {
                    _go(const PersonCaptureClosed());
                    Navigator.of(context).pop();
                  },
          ),
        ],
      ),
      _ => DesignSystemModalActionBar(
        primary: DesignSystemButton(
          key: const ValueKey('person-capture-done'),
          label: messages.doneButton,
          size: DesignSystemButtonSize.large,
          fullWidth: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
    };
    // Recording, the recorder's own Stop and Discard are the ways out; a
    // filing in flight holds the sheet until it lands.
    return PopScope(
      canPop:
          !(_phase is PersonCaptureRecording && failure == null) && !_filing,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          body,
          if (actions != null) ...[
            SizedBox(height: tokens.spacing.step5),
            actions,
          ],
        ],
      ),
    );
  }

  String _keptCopy(BuildContext context, PersonCaptureKept reason) {
    final messages = context.messages;
    return switch (reason) {
      PersonCaptureKept.noTranscriber =>
        messages.relationshipCaptureKeptNoTranscriber,
      PersonCaptureKept.noWords => messages.relationshipCaptureKeptNoWords,
      PersonCaptureKept.noSorter => messages.relationshipCaptureKeptNoSorter,
      PersonCaptureKept.sortFailed =>
        messages.relationshipCaptureKeptSortFailed,
      PersonCaptureKept.nothingToFile ||
      PersonCaptureKept.closed => messages.relationshipCaptureKeptNothingToFile,
    };
  }
}

/// The recorder, and nothing else: the sheet's title says who the capture
/// is about, and the recorder is the app's one recorder.
class _Recording extends StatelessWidget {
  const _Recording({
    required this.person,
    required this.onRecorded,
    required this.onDiscarded,
    required this.onFailed,
  });

  final RelationshipEntry person;
  final void Function(String audioEntryId, Duration length) onRecorded;
  final VoidCallback onDiscarded;
  final void Function(CheckInSpeechFailureKind failure) onFailed;

  @override
  Widget build(BuildContext context) => CheckInInlineRecorder(
    linkedId: person.meta.id,
    categoryId: person.meta.categoryId,
    onRecorded: onRecorded,
    onDiscarded: onDiscarded,
    onFailed: onFailed,
  );
}

/// Work under way: the app's AI-running bars over what is running — the
/// animation a task wears while its recording is transcribed.
class _Working extends StatelessWidget {
  const _Working({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Semantics(
      liveRegion: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ExcludeSemantics(
            child: AiThinkingShaderPresence(isRunning: true),
          ),
          SizedBox(height: tokens.spacing.step3),
          Text(
            text,
            textAlign: TextAlign.center,
            style: tokens.typography.styles.body.bodySmall.copyWith(
              color: tokens.colors.text.mediumEmphasis,
            ),
          ),
        ],
      ),
    );
  }
}

/// How a capture ended short of filing: in one plain sentence, under a
/// title when there is one.
class _Ending extends StatelessWidget {
  const _Ending({required this.text, this.title});

  final String text;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Column(
      key: const ValueKey('person-capture-ending'),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title case final title?) ...[
          Text(
            title,
            style: tokens.typography.styles.subtitle.subtitle1.copyWith(
              color: tokens.colors.text.highEmphasis,
            ),
          ),
          SizedBox(height: tokens.spacing.step2),
        ],
        Text(
          text,
          style: tokens.typography.styles.body.bodySmall.copyWith(
            color: tokens.colors.text.mediumEmphasis,
          ),
        ),
      ],
    );
  }
}

/// Puts a saved take about a person on their timeline and marks it for
/// sorting ([UnsortedCaptures]) — from here on it is a voice note on the
/// person's timeline, whatever happens to the sheet or the page, and an app
/// closed before its review leaves the person page offering the sort.
/// Returns whether it is on the timeline; failures are logged, never thrown.
Future<bool> placePersonCapture({
  required PersonTimelineRepository timeline,
  required UnsortedCaptures unsorted,
  required DomainLogger logger,
  required String personId,
  required String audioId,
}) async {
  void log(Object error, [StackTrace? stackTrace]) => logger.error(
    LogDomain.general,
    error,
    stackTrace: stackTrace,
    subDomain: 'PersonCaptureSheet',
    message: 'a step of a person capture failed',
  );
  try {
    final placed = await timeline.addToTimeline(
      personId: personId,
      entryId: audioId,
    );
    if (!placed) {
      log('the voice note could not be put on the timeline');
      return false;
    }
    await unsorted.add(audioId: audioId, relationshipId: personId);
    return true;
  } catch (error, stackTrace) {
    log(error, stackTrace);
    return false;
  }
}
