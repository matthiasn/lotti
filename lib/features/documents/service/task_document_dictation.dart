import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/agents/service/subject_agent_lookup.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/state/skill_trigger_providers.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';

/// What turning a recording into a document came to.
sealed class TaskDocumentDictationOutcome {
  const TaskDocumentDictationOutcome();
}

/// The document [documentId] holds the transcript as its first version.
/// [agentWriting] says the task's agent was woken to write it up.
class TaskDocumentDictated extends TaskDocumentDictationOutcome {
  const TaskDocumentDictated({
    required this.documentId,
    required this.agentWriting,
  });

  final String documentId;
  final bool agentWriting;
}

/// The recording has no words to start a document from: transcription
/// failed, or heard nothing. The recording stays on the task.
class TaskDocumentNotTranscribed extends TaskDocumentDictationOutcome {
  const TaskDocumentNotTranscribed();
}

/// The document could not be stored. The recording stays on the task.
class TaskDocumentDictationFailed extends TaskDocumentDictationOutcome {
  const TaskDocumentDictationFailed();
}

/// Starts a task document from a recording the user made for it.
///
/// The recording is transcribed, and its transcript becomes the
/// document's first version, the user's, naming the recording
/// (`TaskDocumentVersionData.recordingId`) — so the document is there with
/// the user's words even with no agent, offline. Then the task's agent, when
/// it has one, is woken: it reads a version that names its recording as the
/// user's dictation, a request to write it up, and writes a structured
/// version over it and names the document. What it changed is the
/// document's review, and its history goes back to the dictation.
class TaskDocumentDictation {
  TaskDocumentDictation(this._ref);

  final Ref _ref;

  /// Turns recording [audioId] on task [taskId] into a document titled
  /// [title] until the agent names it.
  Future<TaskDocumentDictationOutcome> start({
    required String taskId,
    required String audioId,
    required String title,
  }) async {
    final transcript = await _transcribe(taskId: taskId, audioId: audioId);
    if (transcript == null) return const TaskDocumentNotTranscribed();

    final documentId = await _store(
      taskId: taskId,
      audioId: audioId,
      title: title,
      transcript: transcript,
    );
    if (documentId == null) return const TaskDocumentDictationFailed();
    return TaskDocumentDictated(
      documentId: documentId,
      agentWriting: await _wakeAgent(
        taskId: taskId,
        audioId: audioId,
        documentId: documentId,
      ),
    );
  }

  /// Stores a document titled [title] whose first version is [transcript],
  /// naming recording [audioId]; its id, or null when it could not be.
  Future<String?> _store({
    required String taskId,
    required String audioId,
    required String title,
    required String transcript,
  }) async {
    final repository = _ref.read(taskDocumentRepositoryProvider);
    // Kept outside the try, so a write that throws still takes it back.
    String? createdId;
    try {
      final document = await repository.create(taskId: taskId, title: title);
      if (document == null) return null;
      createdId = document.id;
      final written = await repository.writeVersion(
        documentId: document.id,
        markdown: transcript,
        author: TaskDocumentAuthor.user,
        baseVersionId: null,
        recordingId: audioId,
      );
      if (written.status == TaskDocumentWriteStatus.written) return document.id;
    } catch (error, stackTrace) {
      _log(error, stackTrace, 'Failed to store a dictated document');
    }
    // A document with no text is no use to anyone; the recording is kept.
    if (createdId != null) await _discardIfEmpty(createdId);
    return null;
  }

  /// Deletes document [documentId] while it still shows no version. One
  /// that does was written meanwhile by someone else — the user's own
  /// edit, or a device that synced one — and stays, with what they wrote;
  /// the transcript stays on the recording. A delete that fails is logged,
  /// and the empty document is left.
  Future<void> _discardIfEmpty(String documentId) async {
    final repository = _ref.read(taskDocumentRepositoryProvider);
    try {
      final document = await repository.document(documentId);
      if (document == null || document.data.current != null) return;
      await repository.delete(documentId);
    } catch (error, stackTrace) {
      _log(error, stackTrace, 'Failed to delete an empty dictated document');
    }
  }

  /// The recording's transcript, through the same skill the timeline's
  /// Retry runs; null when it failed or heard nothing.
  Future<String?> _transcribe({
    required String taskId,
    required String audioId,
  }) async {
    try {
      await _ref.read(
        triggerSkillProvider((
          entityId: audioId,
          skillId: skillTranscribeContextId,
          linkedTaskId: taskId,
          referenceImages: null,
          overrideModelId: null,
          geminiThinkingMode: null,
        )).future,
      );
      final audio = await _ref
          .read(journalDbProvider)
          .journalEntityById(audioId);
      final text = audio is JournalAudio
          ? audio.entryText?.plainText.trim()
          : '';
      return text == null || text.isEmpty ? null : text;
    } catch (error, stackTrace) {
      _log(error, stackTrace, 'Failed to transcribe a dictated document');
      return null;
    }
  }

  /// Wakes the task's agent to write the dictation up; whether one was
  /// woken. The user asked for it by recording, so the wake is the user's
  /// own, made whatever the task's automatic-updates switch says — but an
  /// agent the user paused stays paused, and the dictation stands.
  Future<bool> _wakeAgent({
    required String taskId,
    required String audioId,
    required String documentId,
  }) async {
    try {
      final agent = await _ref.read(subjectAgentResolverProvider)(taskId);
      if (agent == null ||
          agent.kind != AgentKinds.taskAgent ||
          agent.lifecycle != AgentLifecycle.active) {
        return false;
      }
      _ref
          .read(wakeOrchestratorProvider)
          .enqueueManualWake(
            agentId: agent.agentId,
            reason: WakeReason.transcriptionComplete.name,
            triggerTokens: {taskId, audioId, documentId},
            initiator: WakeInitiator.user,
          );
      return true;
    } catch (error, stackTrace) {
      _log(error, stackTrace, 'Failed to wake the agent for a dictation');
      return false;
    }
  }

  void _log(Object error, StackTrace stackTrace, String message) => _ref
      .read(domainLoggerProvider)
      .error(
        LogDomain.general,
        error,
        stackTrace: stackTrace,
        subDomain: 'TaskDocumentDictation',
        message: message,
      );
}

/// The app's [TaskDocumentDictation].
final Provider<TaskDocumentDictation> taskDocumentDictationProvider =
    Provider<TaskDocumentDictation>(
      TaskDocumentDictation.new,
      name: 'taskDocumentDictationProvider',
    );
