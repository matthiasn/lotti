import 'dart:convert';

import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/database/logging_types.dart';
import 'package:lotti/features/agents/model/observation_record.dart';
import 'package:lotti/features/agents/service/suggestion_retraction_service.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/agents/tools/event_language_handler.dart';
import 'package:lotti/features/agents/tools/event_tool_definitions.dart';
import 'package:lotti/features/agents/workflow/agent_message_recording.dart';
import 'package:lotti/features/agents/workflow/agent_observations.dart';
import 'package:lotti/features/agents/workflow/agent_tool_arg_parsing.dart';
import 'package:lotti/features/agents/workflow/episode_paragraph.dart';
import 'package:lotti/features/agents/workflow/event_duration_evidence.dart';
import 'package:lotti/features/agents/workflow/event_people_directory.dart';
import 'package:lotti/features/ai/conversation/conversation_manager.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:openai_dart/openai_dart.dart';

/// [ConversationStrategy] implementation for the Event Agent.
///
/// Five tools are handled immediately and locally:
/// - `update_report` — accumulates the event recap (oneLiner / tldr /
///   content, and the episode).
/// - `record_observations` — accumulates private observation notes.
/// - `list_people` and `list_event_people` — answer from the
///   [EventPeopleDirectory] [loadPeople] reads, once per wake: everyone the
///   user keeps, or the names of the people with the event.
/// - `set_event_language` — [setLanguage] fills the event's empty language
///   from its voice memos (`EventLanguageHandler`), and tells the model the
///   language that stands.
///
/// Four tools are **deferred** (accumulated for user accept/reject, not
/// applied in-conversation) — see [eventDeferredTools]; each is surfaced as a
/// pending change set and applied by `EventToolDispatcher` only on accept:
/// - `suggest_follow_up_task` — refused when its title (case and spacing
///   aside) is that of a task already linked to the event, a follow-up
///   awaiting the user or dismissed ([loadFollowUpTitles]), or one queued
///   earlier in the wake, so a replayed wake never hands the user the same
///   task twice.
/// - `suggest_person` — checked against the directory before it is queued:
///   an id the directory does not know, or a person already with the event,
///   already suggested or dismissed, is refused back to the model, so no
///   such row ever reaches the user. A queued suggestion carries the
///   person's name for the row.
/// - `suggest_note` — a note of what happened, for the user to add to the
///   event's timeline; an empty one, a second in the same wake, or one while
///   an earlier wake's note still awaits the user ([hasPendingNote]) is
///   refused.
/// - `suggest_event_duration` — when the event started and ended, checked
///   against its recordings and photos ([loadDurationEvidence]); one that
///   passes replaces the pending one.
///
/// There is deliberately no rating/cover tool — those are human-only. Each
/// message is persisted to `agent.sqlite` as an [AgentMessageEntity], mirroring
/// `ProjectAgentStrategy`.
class EventAgentStrategy extends ConversationStrategy
    with AgentMessageRecording {
  new({
    required this.syncService,
    required this.domainLogger,
    required this.agentId,
    required this.threadId,
    required this.runKey,
    required this.loadPeople,
    required this.setLanguage,
    required this.hasPendingNote,
    required this.loadFollowUpTitles,
    required this.loadDurationEvidence,
    required this.tookPlace,
    required this.hadEpisode,
  });

  /// Whether the event has started and was not called off. One that has not
  /// is no episode yet, whatever the model wrote.
  final bool tookPlace;

  /// Whether the recap before this wake had an episode. The model is asked
  /// once more when the new one lost it.
  final bool hadEpisode;

  /// Reads what a suggested event time is checked against, each time one is
  /// made.
  final Future<EventDurationEvidence> Function() loadDurationEvidence;

  /// The titles a follow-up must not repeat: the event's linked tasks, and
  /// the follow-ups this agent proposed that await the user or were
  /// dismissed (`EventAgentWorkflow.followUpTitles`). Read at most once per
  /// wake, the first time a follow-up is suggested.
  final Future<Set<String>> Function() loadFollowUpTitles;

  /// Whether a note this agent suggested for the event earlier still awaits
  /// the user — the limit of one note holds across wakes, not only within
  /// one (`EventAgentWorkflow.hasPendingNote`).
  final Future<bool> Function() hasPendingNote;

  /// Reads who the user keeps and where each stands for this event. Called
  /// at most once per wake, the first time a people tool needs it.
  final Future<EventPeopleDirectory> Function() loadPeople;

  /// Sets the event's language from its voice memos, answering what the
  /// model is told (`EventLanguageHandler.handle`).
  final Future<EventLanguageResult> Function(String languageCode) setLanguage;

  /// Sync-aware write service for persisting messages.
  @override
  final AgentSyncService syncService;

  /// Structured logger for argument-parsing and persistence failures.
  @override
  final DomainLogger domainLogger;

  /// The agent's stable ID.
  @override
  final String agentId;

  /// The conversation thread ID for the current wake.
  @override
  final String threadId;

  /// The run key for the current wake cycle.
  @override
  final String runKey;

  String? _reportContent;
  String? _reportTldr;
  String? _reportOneLiner;
  String? _reportEpisode;
  bool _askedForEpisode = false;

  /// Whether a turn was added after a valid report, only for its episode.
  bool get askedForEpisode => _askedForEpisode;

  /// Whether the report at hand lacks one that the report before had.
  bool _lostEpisode = false;
  String? _finalResponse;
  final _observations = <ObservationRecord>[];
  final _deferredItems = <Map<String, dynamic>>[];
  Future<EventPeopleDirectory>? _people;

  /// People suggested earlier in this wake — not yet in the directory, which
  /// was read before them.
  final _suggestedThisWake = <String>{};

  Future<Set<String>>? _followUpTitles;

  /// Follow-up titles queued earlier in this wake, normalized.
  final _followUpsThisWake = <String>{};

  /// Whether a note was suggested in this wake: one is the most a recap
  /// should hand the user to read.
  var _noteSuggested = false;

  var _durationSuggested = false;
  var _supersededItems = const <StagedRetraction>[];

  @override
  Future<ConversationAction> processToolCalls({
    required List<ToolCall> toolCalls,
    required ConversationManager manager,
  }) async {
    // Persist the assistant message that requested tool calls.
    await recordAssistantMessage();

    for (final call in toolCalls) {
      final toolName = call.function.name;

      Map<String, dynamic> args;
      try {
        args = parseAgentToolArguments(call.function.arguments);
      } catch (e) {
        final rawBytes = utf8.encode(call.function.arguments).length;
        // Malformed arguments are a routine model hiccup, answered with a
        // rejection below — not an app fault for the error log.
        domainLogger.log(
          LogDomain.agentWorkflow,
          'Failed to parse tool call arguments for $toolName '
          '(rawBytes=$rawBytes, errorType=${e.runtimeType})',
          subDomain: 'EventAgentStrategy',
          level: InsightLevel.warn,
        );
        final errorMsg =
            'Error: invalid arguments format — expected a JSON object. '
            'Detail: ${e.runtimeType}';
        manager.addToolResponse(toolCallId: call.id, response: errorMsg);
        await recordToolResultMessage(
          toolName: toolName,
          errorMessage: errorMsg,
        );
        continue;
      }

      await recordActionMessage(toolName: toolName);

      if (toolName == EventAgentToolNames.updateReport) {
        await _handleUpdateReport(args, call.id, manager);
        continue;
      }

      if (toolName == EventAgentToolNames.recordObservations) {
        await _handleRecordObservations(args, call.id, manager);
        continue;
      }

      if (toolName == EventAgentToolNames.listPeople ||
          toolName == EventAgentToolNames.listEventPeople) {
        await _handleListPeople(toolName, args, call.id, manager);
        continue;
      }

      if (toolName == EventAgentToolNames.suggestFollowUpTask) {
        await _handleSuggestFollowUp(args, call.id, manager);
        continue;
      }

      if (toolName == EventAgentToolNames.suggestPerson) {
        await _handleSuggestPerson(args, call.id, manager);
        continue;
      }

      if (toolName == EventAgentToolNames.setEventLanguage) {
        await _handleSetLanguage(args, call.id, manager);
        continue;
      }

      if (toolName == EventAgentToolNames.suggestNote) {
        await _handleSuggestNote(args, call.id, manager);
        continue;
      }

      if (toolName == EventAgentToolNames.suggestEventDuration) {
        await _handleSuggestDuration(args, call.id, manager);
        continue;
      }

      // Unknown tool — tell the LLM.
      final errorMsg = 'Error: unknown tool "$toolName".';
      manager.addToolResponse(toolCallId: call.id, response: errorMsg);
      await recordToolResultMessage(
        toolName: toolName,
        errorMessage: errorMsg,
      );
    }

    return ConversationAction.continueConversation;
  }

  @override
  bool shouldContinue(ConversationManager manager) {
    return manager.canContinue();
  }

  @override
  String? getContinuationPrompt(ConversationManager manager) {
    if (_lostEpisode && !_askedForEpisode) {
      _askedForEpisode = true;
      return episodeMissingPrompt;
    }
    if (_reportContent != null) return null;
    return 'Continue. If you have finished the recap, call `update_report` '
        'with the full updated event recap.';
  }

  /// Called by the workflow after the conversation loop finishes.
  void recordFinalResponse(String? content) {
    if (content != null && content.isNotEmpty) {
      _finalResponse = content;
    }
  }

  /// Returns the final assistant text response for thought persistence.
  String? get finalResponse => _finalResponse;

  /// Extracts the recap content published via `update_report`.
  String extractReportContent() => _reportContent ?? '';

  /// Extracts the TLDR published via `update_report`.
  String? extractReportTldr() => _reportTldr;

  /// Extracts the one-liner published via `update_report`.
  String? extractReportOneLiner() => _reportOneLiner;

  /// The paragraph the event is remembered by, or null when none was given or
  /// the event did not take place.
  String? extractReportEpisode() => _reportEpisode;

  /// Returns observations accumulated from `record_observations` calls.
  List<ObservationRecord> extractObservations() =>
      List.unmodifiable(_observations);

  /// Returns deferred tool items accumulated during the conversation, for
  /// persistence as a pending change set the user can accept or reject.
  List<Map<String, dynamic>> extractDeferredItems() =>
      List.unmodifiable(_deferredItems);

  /// Pending suggestions this wake's proposals replace, for the workflow to
  /// retract in the transaction that stores the proposals.
  List<StagedRetraction> extractSupersededItems() => _supersededItems;

  // ── Report handling ────────────────────────────────────────────────────────

  Future<void> _handleUpdateReport(
    Map<String, dynamic> args,
    String callId,
    ConversationManager manager,
  ) async {
    final contentValue = args[EventAgentReportToolArgs.content];
    final content = contentValue is String ? contentValue.trim() : '';
    final tldrValue = args[EventAgentReportToolArgs.tldr];
    final tldr = tldrValue is String ? tldrValue.trim() : '';
    final oneLinerValue = args[EventAgentReportToolArgs.oneLiner];
    final oneLiner = oneLinerValue is String ? oneLinerValue.trim() : '';

    final validations = [
      (
        content.isEmpty,
        'Error: "content" field is required and must not be empty.',
      ),
      (
        tldr.isEmpty,
        'Error: "tldr" field is required and must not be empty.',
      ),
      (
        oneLiner.isEmpty,
        'Error: "oneLiner" field is required and must not be empty.',
      ),
    ];

    for (final (failed, errorMsg) in validations) {
      if (failed) {
        await _rejectToolCall(
          callId: callId,
          toolName: EventAgentToolNames.updateReport,
          errorMsg: errorMsg,
          manager: manager,
        );
        return;
      }
    }

    _reportContent = content;
    _reportTldr = tldr;
    _reportOneLiner = oneLiner;
    _reportEpisode = tookPlace
        ? episodeFrom(args[EventAgentReportToolArgs.episode])
        : null;

    _lostEpisode = hadEpisode && tookPlace && _reportEpisode == null;
    manager.addToolResponse(
      toolCallId: callId,
      response: 'Recap updated successfully.',
    );
    await recordToolResultMessage(
      toolName: EventAgentToolNames.updateReport,
    );
  }

  // ── Observation handling ───────────────────────────────────────────────────

  Future<void> _handleRecordObservations(
    Map<String, dynamic> args,
    String callId,
    ConversationManager manager,
  ) async {
    final (:records, :error) = parseRecordObservations(args);
    if (error != null) {
      await _rejectToolCall(
        callId: callId,
        toolName: EventAgentToolNames.recordObservations,
        errorMsg: error,
        manager: manager,
      );
      return;
    }
    _observations.addAll(records);
    final accepted = records.length;

    manager.addToolResponse(
      toolCallId: callId,
      response: 'Recorded $accepted observation(s).',
    );
    await recordToolResultMessage(
      toolName: EventAgentToolNames.recordObservations,
    );
  }

  // ── Error helpers ──────────────────────────────────────────────────────────

  // ── People ─────────────────────────────────────────────────────────────────

  Future<EventPeopleDirectory> _directory() => _people ??= loadPeople();

  Future<void> _handleListPeople(
    String toolName,
    Map<String, dynamic> args,
    String callId,
    ConversationManager manager,
  ) async {
    final EventPeopleDirectory people;
    try {
      people = await _directory();
    } catch (e) {
      // A failed read is retried on the next call rather than cached.
      _people = null;
      await _rejectToolCall(
        callId: callId,
        toolName: toolName,
        errorMsg: 'Error: the people could not be read (${e.runtimeType}).',
        manager: manager,
      );
      return;
    }
    final query = args[EventAgentPersonToolArgs.query];
    manager.addToolResponse(
      toolCallId: callId,
      response: toolName == EventAgentToolNames.listEventPeople
          ? people.renderWithEvent()
          : people.render(query: query is String ? query : null),
    );
    await recordToolResultMessage(toolName: toolName);
  }

  // ── Follow-up tasks ────────────────────────────────────────────────────────

  /// [title] as follow-ups are compared: case and runs of spacing aside.
  static String normalizeFollowUpTitle(String title) =>
      title.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  Future<void> _handleSuggestFollowUp(
    Map<String, dynamic> args,
    String callId,
    ConversationManager manager,
  ) async {
    Future<void> refuse(String errorMsg) => _rejectToolCall(
      callId: callId,
      toolName: EventAgentToolNames.suggestFollowUpTask,
      errorMsg: errorMsg,
      manager: manager,
    );

    final value = args['title'];
    final title = value is String ? value.trim() : '';
    if (title.isEmpty) {
      await refuse('Error: "title" is required and must not be empty.');
      return;
    }
    final key = normalizeFollowUpTitle(title);
    if (_followUpsThisWake.contains(key)) {
      await refuse(
        'Not suggested: "$title" was already suggested in this '
        'wake.',
      );
      return;
    }
    final Set<String> known;
    try {
      known = await (_followUpTitles ??= loadFollowUpTitles());
    } catch (e) {
      // As with a note: a duplicate the user may accept twice is worse than
      // a follow-up not suggested this wake. A failed read is retried.
      _followUpTitles = null;
      await refuse(
        "Error: the event's tasks and earlier follow-ups could not be read "
        '(${e.runtimeType}).',
      );
      return;
    }
    if (known.contains(key)) {
      await refuse(
        'Not suggested: "$title" is already a task of this event, awaits '
        'the user, or was dismissed — do not suggest it again.',
      );
      return;
    }

    _followUpsThisWake.add(key);
    _deferredItems.add({
      'toolName': EventAgentToolNames.suggestFollowUpTask,
      'args': {...args, 'title': title},
    });
    manager.addToolResponse(
      toolCallId: callId,
      response: 'Queued the follow-up "$title" for user review.',
    );
    await recordToolResultMessage(
      toolName: EventAgentToolNames.suggestFollowUpTask,
    );
  }

  Future<void> _handleSuggestPerson(
    Map<String, dynamic> args,
    String callId,
    ConversationManager manager,
  ) async {
    Future<void> refuse(String errorMsg) => _rejectToolCall(
      callId: callId,
      toolName: EventAgentToolNames.suggestPerson,
      errorMsg: errorMsg,
      manager: manager,
    );

    final idValue = args[EventAgentPersonToolArgs.personId];
    final personId = idValue is String ? idValue.trim() : '';
    if (personId.isEmpty) {
      await refuse(
        'Error: "personId" is required — use an id from '
        '`list_people`.',
      );
      return;
    }

    final EventPeopleDirectory people;
    try {
      people = await _directory();
    } catch (e) {
      _people = null;
      await refuse('Error: the people could not be read (${e.runtimeType}).');
      return;
    }

    final person = people.byId(personId);
    if (person == null) {
      await refuse(
        'Error: no person has the id "$personId" — use an id '
        'exactly as `list_people` gave it.',
      );
      return;
    }
    final refusal = _suggestedThisWake.contains(personId)
        ? 'already suggested in this wake'
        : switch (people.standingOf(personId)) {
            EventPersonStanding.withEvent => 'already with this event',
            EventPersonStanding.suggested =>
              'already suggested, awaiting the user',
            EventPersonStanding.dismissed =>
              'dismissed by the user for this event — do not suggest again',
            EventPersonStanding.open => null,
          };
    if (refusal != null) {
      await refuse('Not suggested: ${person.name} is $refusal.');
      return;
    }

    _suggestedThisWake.add(personId);
    _deferredItems.add({
      'toolName': EventAgentToolNames.suggestPerson,
      'args': {
        ...args,
        EventAgentPersonToolArgs.personId: personId,
        EventAgentPersonToolArgs.personName: person.name,
      },
    });
    manager.addToolResponse(
      toolCallId: callId,
      response: 'Queued the suggestion to add ${person.name} for user review.',
    );
    await recordToolResultMessage(toolName: EventAgentToolNames.suggestPerson);
  }

  // ── Language ───────────────────────────────────────────────────────────────

  Future<void> _handleSetLanguage(
    Map<String, dynamic> args,
    String callId,
    ConversationManager manager,
  ) async {
    final value = args[EventAgentLanguageToolArgs.languageCode];
    final EventLanguageResult result;
    try {
      result = await setLanguage(value is String ? value : '');
    } catch (e) {
      await _rejectToolCall(
        callId: callId,
        toolName: EventAgentToolNames.setEventLanguage,
        errorMsg: 'Error: the language could not be set (${e.runtimeType}).',
        manager: manager,
      );
      return;
    }
    if (!result.success) {
      await _rejectToolCall(
        callId: callId,
        toolName: EventAgentToolNames.setEventLanguage,
        errorMsg: result.message,
        manager: manager,
      );
      return;
    }
    manager.addToolResponse(toolCallId: callId, response: result.message);
    await recordToolResultMessage(
      toolName: EventAgentToolNames.setEventLanguage,
    );
  }

  // ── Notes ──────────────────────────────────────────────────────────────────

  Future<void> _handleSuggestNote(
    Map<String, dynamic> args,
    String callId,
    ConversationManager manager,
  ) async {
    final value = args[EventAgentNoteToolArgs.text];
    final text = value is String ? value.trim() : '';
    final refusal = text.isEmpty
        ? 'Error: "text" is required and must not be empty.'
        : _noteSuggested
        ? 'Not suggested: a note was already suggested in this wake.'
        : await _pendingNoteRefusal();
    if (refusal != null) {
      await _rejectToolCall(
        callId: callId,
        toolName: EventAgentToolNames.suggestNote,
        errorMsg: refusal,
        manager: manager,
      );
      return;
    }
    _noteSuggested = true;
    _deferredItems.add({
      'toolName': EventAgentToolNames.suggestNote,
      'args': {EventAgentNoteToolArgs.text: text},
    });
    manager.addToolResponse(
      toolCallId: callId,
      response: 'Queued the note for user review.',
    );
    await recordToolResultMessage(toolName: EventAgentToolNames.suggestNote);
  }

  /// The refusal for a note while an earlier one awaits the user, or null.
  /// A failed read refuses too: a second note the user may accept twice is
  /// worse than one not suggested this wake.
  Future<String?> _pendingNoteRefusal() async {
    try {
      return await hasPendingNote()
          ? 'Not suggested: a note for this event already awaits the user.'
          : null;
    } catch (e) {
      return 'Error: the pending suggestions could not be read '
          '(${e.runtimeType}).';
    }
  }

  // ── Duration ───────────────────────────────────────────────────────────────

  Future<void> _handleSuggestDuration(
    Map<String, dynamic> args,
    String callId,
    ConversationManager manager,
  ) async {
    Future<void> refuse(String errorMsg) => _rejectToolCall(
      callId: callId,
      toolName: EventAgentToolNames.suggestEventDuration,
      errorMsg: errorMsg,
      manager: manager,
    );

    if (_durationSuggested) {
      await refuse('Not suggested: a time was already suggested in this wake.');
      return;
    }
    final EventDurationEvidence evidence;
    try {
      evidence = await loadDurationEvidence();
    } catch (e) {
      await refuse(
        "Error: the event's recordings and photos could not be read "
        '(${e.runtimeType}).',
      );
      return;
    }
    final (args: queued, :refusal) = evidence.assess(args);
    if (queued == null) {
      await refuse(refusal!);
      return;
    }

    _durationSuggested = true;
    _supersededItems = evidence.pendingItems;
    _deferredItems.add({
      'toolName': EventAgentToolNames.suggestEventDuration,
      'args': queued,
    });
    manager.addToolResponse(
      toolCallId: callId,
      response: 'Queued the time for user review.',
    );
    await recordToolResultMessage(
      toolName: EventAgentToolNames.suggestEventDuration,
    );
  }

  Future<void> _rejectToolCall({
    required String callId,
    required String toolName,
    required String errorMsg,
    required ConversationManager manager,
  }) async {
    manager.addToolResponse(toolCallId: callId, response: errorMsg);
    await recordToolResultMessage(toolName: toolName, errorMessage: errorMsg);
  }
}
