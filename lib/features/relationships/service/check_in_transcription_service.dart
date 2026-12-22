import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/ai/helpers/profile_automation_resolver.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/services/profile_automation_service.dart';
import 'package:lotti/features/ai/services/skill_inference_runner.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/relationships/model/relationship_speech_terms.dart';
import 'package:lotti/features/relationships/repository/relationship_repository.dart';
import 'package:lotti/features/relationships/service/person_recording_summarizer.dart';
import 'package:lotti/features/relationships/state/person_capture_providers.dart';
import 'package:lotti/providers/service_providers.dart'
    show domainLoggerProvider, journalDbProvider;
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';

const _logTag = 'CheckInTranscriptionService';

/// How long a spoken check-in waits for its transcript before the sheet gives
/// up and hands the field back to the user.
///
/// Transcription is a provider round-trip over a whole recording, so this is
/// generous by design; the failure it guards against is a run that dies
/// without writing, not a slow model. The user can type in the meantime —
/// nothing here blocks the form.
const checkInTranscriptTimeout = Duration(minutes: 5);

/// A transcript wait in progress.
///
/// [result] resolves to the transcript, or `null` when the wait times out, is
/// cancelled, or the run it was waiting on never produced text. [cancel]
/// exists so a dismissed sheet stops listening immediately instead of holding
/// a database listener and re-reading on every write for the rest of the
/// timeout.
class CheckInTranscriptWait {
  new _(this.result, this._cancel);

  /// Builds a wait around a caller-supplied future, so a fake transcription
  /// service can hand the sheet something it drives directly.
  @visibleForTesting
  new forTesting({
    required this.result,
    required void Function() onCancel,
  }) : _cancel = onCancel;

  final Future<String?> result;
  final void Function() _cancel;

  void cancel() => _cancel();
}

/// Gets a transcript for a spoken check-in.
///
/// Two jobs, because they are one decision: whether anything *can* transcribe
/// for a person, and getting the words once they have spoken.
///
/// Transcribes through the transcription slot of the profile
/// [ProfileAutomationResolver.resolveTranscriptionProfile] picks for the
/// person: their agent's profile, else their own, else their category's, else
/// the device's Settings default — whichever first can transcribe. It is the
/// same rule a goal's check-ins follow, so no model is ever chosen here. Corrections are
/// proposed against the person's known terms ([relationshipKnownTerms]) plus
/// the category speech dictionary, for a name the provider misheard: by
/// sound and spelling, and — on a speech-to-text engine — by the
/// post-processing that follows every such transcription, framed by the
/// person and their briefing, which also summarizes the recording. The user
/// decides on each; until then the words stay as heard and no summary is
/// written. The words are offered once that is done. The check-in's recorder disables
/// its automatic trigger for this capture, so this explicit request owns the
/// one transcription run.
/// There is no model-discovery fallback: a person whose category and default
/// profile cannot transcribe is offered typing instead.
///
/// The check-in stays user-authored (ADR 0038): this only *offers* the words.
/// Nothing it returns is saved without the user pressing save.
class CheckInTranscriptionService {
  const new(
    this._journalDb,
    this._updateNotifications,
    this._automationResolver,
    this._runner,
    this._relationshipRepository,
    this._domainLogger, [
    this._summarizer,
  ]);

  final JournalDb _journalDb;
  final UpdateNotifications _updateNotifications;
  final ProfileAutomationResolver _automationResolver;
  final SkillInferenceRunner _runner;
  final RelationshipRepository _relationshipRepository;

  /// Receives every failure that ends or degrades a transcript wait.
  final DomainLogger _domainLogger;

  /// Gives a spoken check-in's recording its one-line summary, once its
  /// words are in; null where nothing summarizes.
  final PersonRecordingSummarizer? _summarizer;

  /// Whether anything can transcribe for the person [relationshipId]: their
  /// agent's, their own, their category's or the Settings default profile
  /// owns a transcription slot.
  Future<bool> canTranscribe({required String relationshipId}) async =>
      await _resolveProfile(relationshipId) != null;

  /// The profile that transcribes for the person [relationshipId]: their
  /// agent's, their own, their category's, else the Settings default —
  /// whichever first owns a transcription slot. A person whose category
  /// cannot be read resolves as filed under no category, so the default
  /// still transcribes.
  Future<ResolvedProfile?> _resolveProfile(String relationshipId) async =>
      (await _resolve(relationshipId)).profile;

  /// [_resolveProfile] with the category it was resolved for, which the
  /// run path logs beside the profile it transcribes through.
  Future<({ResolvedProfile? profile, String? categoryId})> _resolve(
    String relationshipId,
  ) async {
    final categoryId = await _categoryOf(relationshipId);
    return (
      profile: await _automationResolver.resolveTranscriptionProfile(
        subjectId: relationshipId,
        categoryId: categoryId,
      ),
      categoryId: categoryId,
    );
  }

  /// The category the person [relationshipId] is filed under, or null when
  /// they have none or cannot be read. A failed read costs only the
  /// category's profile, never the transcript.
  Future<String?> _categoryOf(String relationshipId) async {
    try {
      final person = await _journalDb.journalEntityById(relationshipId);
      return person?.meta.categoryId;
    } catch (exception, stackTrace) {
      _domainLogger.error(
        LogDomain.speech,
        exception,
        stackTrace: stackTrace,
        subDomain: _logTag,
        message:
            'Could not read the category of '
            '${DomainLogger.sanitizeId(relationshipId)}',
      );
      return null;
    }
  }

  /// Starts one explicit request about the person [relationshipId] and
  /// answers with [audioEntryId]'s words once that run has returned.
  ///
  /// It answers from the finished run, not from the first text that lands:
  /// the corrections a speech-to-text transcript is asked about are proposed
  /// after its words are written, by the summary call (ADR 0168). No profile that can transcribe, inference errors, and a run
  /// that left no words end the wait promptly.
  ///
  /// With [summarize] — a check-in's recording — the words, once in, are
  /// also given a one-line summary (`PersonRecordingSummarizer`), which the
  /// check-in's timeline row leads with. A capture leaves it off: its sort
  /// writes that line itself.
  CheckInTranscriptWait transcribe({
    required String audioEntryId,
    required String relationshipId,
    Duration timeout = checkInTranscriptTimeout,
    bool summarize = false,
  }) {
    final completer = Completer<String?>();
    void finish(String? transcript) {
      if (!completer.isCompleted) completer.complete(transcript);
    }

    final deadline = Timer(timeout, () => finish(null));
    unawaited(
      _runTranscription(
        audioEntryId: audioEntryId,
        relationshipId: relationshipId,
        onFailure: () => finish(null),
        onTranscript: finish,
        summarize: summarize,
      ),
    );
    return CheckInTranscriptWait._(
      completer.future.whenComplete(deadline.cancel),
      () => finish(null),
    );
  }

  /// Waits for [audioEntryId]'s transcript **without** asking for one — for
  /// a recording whose request is already running, such as a take put back
  /// by *Undo*, where a second request would run inference twice. It cannot
  /// see that run end, so it answers with the first words that land.
  CheckInTranscriptWait watch({
    required String audioEntryId,
    Duration timeout = checkInTranscriptTimeout,
  }) => _awaitTranscript(audioEntryId, timeout: timeout);

  /// The person's known terms, or none when they cannot be read. A missing
  /// list costs only the correction, never the transcript.
  Future<List<String>> _knownTerms(String relationshipId) async {
    try {
      final person = await _journalDb.journalEntityById(relationshipId);
      if (person is! RelationshipEntry) return const [];
      return relationshipKnownTerms(
        person: person,
        people: await _journalDb.getRelationships(),
      );
    } catch (exception, stackTrace) {
      _domainLogger.error(
        LogDomain.speech,
        exception,
        stackTrace: stackTrace,
        subDomain: _logTag,
        message:
            'Could not read known terms for '
            '${DomainLogger.sanitizeId(relationshipId)}',
      );
      return const [];
    }
  }

  /// Runs the resolved profile's transcription slot without any model
  /// fallback.
  Future<void> _runTranscription({
    required String audioEntryId,
    required String relationshipId,
    required void Function() onFailure,
    required void Function(String? transcript) onTranscript,
    required bool summarize,
  }) async {
    try {
      final (resolved, knownTerms) = await (
        _resolve(relationshipId),
        _knownTerms(relationshipId),
      ).wait;
      final profile = resolved.profile;
      final category = resolved.categoryId == null
          ? 'no category'
          : 'category ${DomainLogger.sanitizeId(resolved.categoryId!)}';
      // Which profile a check-in transcribes through, by sanitized id only:
      // the line that answers "which model heard this?" from a log export.
      _domainLogger.log(
        LogDomain.speech,
        profile == null
            ? 'no transcription profile for '
                  '${DomainLogger.sanitizeId(audioEntryId)} ($category) — '
                  'not transcribed'
            : 'transcribing ${DomainLogger.sanitizeId(audioEntryId)} through '
                  'profile ${DomainLogger.sanitizeId(profile.profileId ?? '')} '
                  '($category)',
        subDomain: _logTag,
      );
      if (profile == null) {
        onFailure();
        return;
      }
      // This is a manual request: no automated skill assignment or task id,
      // so a profile's *automated* summary skill is not started; the
      // post-processing a speech-to-text engine always gets still runs.
      var failed = false;
      await _runner.runTranscription(
        audioEntryId: audioEntryId,
        automationResult: AutomationResult(
          handled: true,
          resolvedProfile: profile,
          skill: findBuiltInSkill(skillTranscribeContextId),
        ),
        onError: (_) {
          failed = true;
          onFailure();
        },
        knownTerms: knownTerms,
      );
      // A run can end without an error and without words — the runner
      // writes nothing for an empty response — so the transcript is read
      // back rather than assumed: no words, no change to the check-in.
      final transcript = failed ? null : await _readTranscript(audioEntryId);
      onTranscript(transcript);
      if (transcript == null) return;
      // The words are evidence: when the recording already belongs to a
      // saved check-in, that check-in changed, and its briefing is stale.
      // Done here rather than in the composer, which may be long closed.
      await _relationshipRepository.touchCheckInsHolding(audioEntryId);
      // The words are in: whatever happens to their summary from here on is
      // logged on its own, never a failed transcript — the outer catch
      // would cancel a wait that has its words.
      if (summarize) await _summarize(audioEntryId, relationshipId);
    } catch (exception, stackTrace) {
      _domainLogger.error(
        LogDomain.speech,
        exception,
        stackTrace: stackTrace,
        subDomain: _logTag,
        message:
            'Requested transcription failed for '
            '${DomainLogger.sanitizeId(audioEntryId)}',
      );
      onFailure();
    }
  }

  /// Every correction proposed for [audioEntryId]'s words is decided: a
  /// check-in holding it has changed, and with [summarize] the one-line
  /// summary that waited for the decisions is written.
  Future<void> correctionsSettled({
    required String audioEntryId,
    required String relationshipId,
    required bool summarize,
  }) async {
    try {
      await _relationshipRepository.touchCheckInsHolding(audioEntryId);
    } catch (exception, stackTrace) {
      _domainLogger.error(
        LogDomain.speech,
        exception,
        stackTrace: stackTrace,
        subDomain: _logTag,
        message:
            'Could not mark the check-ins holding '
            '${DomainLogger.sanitizeId(audioEntryId)} as changed',
      );
    }
    if (summarize) await _summarize(audioEntryId, relationshipId);
  }

  /// Gives the recording its one-line summary; not while a correction of its
  /// words is still to be decided.
  Future<void> _summarize(String audioEntryId, String relationshipId) async {
    final summarizer = _summarizer;
    if (summarizer == null) return;
    try {
      final audio = await _journalDb.journalEntityById(audioEntryId);
      if (audio is JournalAudio && audio.pendingCorrections.isNotEmpty) return;
      final transcript = await _readTranscript(audioEntryId);
      final person = await _journalDb.journalEntityById(relationshipId);
      if (transcript == null || person is! RelationshipEntry) return;
      await summarizer.summarize(
        person: person,
        audioId: audioEntryId,
        transcript: transcript,
      );
    } catch (exception, stackTrace) {
      _domainLogger.error(
        LogDomain.speech,
        exception,
        stackTrace: stackTrace,
        subDomain: _logTag,
        message: 'Could not summarize ${DomainLogger.sanitizeId(audioEntryId)}',
      );
    }
  }

  /// Watches for the transcript landing on [audioEntryId].
  ///
  /// Subscribes before the first read so a transcript that lands between the
  /// two is not missed, then re-reads on every notification carrying the entry
  /// id. Blank transcripts are treated as "not yet": the runner only writes
  /// `entryText` once it has a non-empty response, so an empty string means
  /// the audio entry's own creation notification, not a finished run.
  CheckInTranscriptWait _awaitTranscript(
    String audioEntryId, {
    required Duration timeout,
  }) {
    final completer = Completer<String?>();
    late final StreamSubscription<Set<String>> subscription;
    Timer? deadline;

    void finish(String? transcript) {
      if (completer.isCompleted) return;
      completer.complete(transcript);
    }

    Future<void> check() async {
      if (completer.isCompleted) return;
      try {
        final transcript = await _readTranscript(audioEntryId);
        if (transcript != null) finish(transcript);
      } catch (exception, stackTrace) {
        _domainLogger.error(
          LogDomain.speech,
          exception,
          stackTrace: stackTrace,
          subDomain: _logTag,
          message: 'Could not read the check-in transcript',
        );
        finish(null);
      }
    }

    subscription = _updateNotifications.updateStream.listen(
      (affectedIds) {
        if (affectedIds.contains(audioEntryId)) unawaited(check());
      },
      onError: (Object error, StackTrace stackTrace) {
        _domainLogger.error(
          LogDomain.speech,
          error,
          stackTrace: stackTrace,
          subDomain: _logTag,
          message: 'Check-in transcript notifications failed',
        );
        finish(null);
      },
      onDone: () => finish(null),
    );
    deadline = Timer(timeout, () => finish(null));

    unawaited(check());

    final result = completer.future.whenComplete(() {
      deadline?.cancel();
      // Not awaited, matching the relationships providers: the listener is
      // detached synchronously and nothing here depends on the cancel future.
      unawaited(subscription.cancel());
    });

    return CheckInTranscriptWait._(result, () => finish(null));
  }

  Future<String?> _readTranscript(String audioEntryId) async {
    final entity = await _journalDb.journalEntityById(audioEntryId);
    if (entity is! JournalAudio) return null;
    final text = entity.entryText?.plainText.trim();
    return (text == null || text.isEmpty) ? null : text;
  }
}

final checkInTranscriptionServiceProvider =
    Provider<CheckInTranscriptionService>(
      checkInTranscriptionService,
      name: 'checkInTranscriptionServiceProvider',
    );
CheckInTranscriptionService checkInTranscriptionService(Ref ref) =>
    CheckInTranscriptionService(
      ref.watch(journalDbProvider),
      ref.read(updateNotificationsProvider),
      ref.watch(profileAutomationResolverProvider),
      ref.watch(skillInferenceRunnerProvider),
      ref.watch(relationshipRepositoryProvider),
      ref.watch(domainLoggerProvider),
      ref.watch(personRecordingSummarizerProvider),
    );
