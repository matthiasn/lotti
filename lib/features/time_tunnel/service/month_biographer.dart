import 'package:clock/clock.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/agents/model/agent_reply_surface.dart';
import 'package:lotti/features/agents/query/query_source_access.dart';
import 'package:lotti/features/agents/service/agent_service.dart';
import 'package:lotti/features/agents/state/agent_chat_projection.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/repository/one_shot_text_generation.dart';
import 'package:lotti/features/ai/util/forced_tool_choice.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/time_tunnel/logic/month_biographer_prompt.dart';
import 'package:lotti/features/time_tunnel/logic/month_facts.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_month.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:uuid/uuid.dart';

/// The agent that holds the conversation about [month], the same on every
/// device.
String monthBiographerId(DateTime month) =>
    '${AgentKinds.biographerAgent}:${tunnelMonthKey(month)}';

/// Marks the biographer's questions among its replies.
const monthQuestionOperation = 'question';

/// Why the biographer did not answer.
enum MonthBiographerProblem {
  /// No model is set up.
  noModel,

  /// The chapter, or what may be told of the month, changed meanwhile.
  changed,

  /// The call or the storing failed.
  failed,
}

class MonthBiographerException implements Exception {
  const new(this.problem, {this.messageId, this.cause});

  final MonthBiographerProblem problem;

  /// The user's turn that has no answer yet, once it is stored.
  final String? messageId;
  final Object? cause;
}

/// What the app adds to a reply in the user's language: what they can tap to
/// answer, and a word beside a chapter that came without one.
typedef MonthBiographerWords = ({
  String languageCode,
  String monthName,
  String writeNow,
  String shorter,
  String ready,
});

/// What may be told of a month: the lines, the conversation so far, the seconds
/// tracked in each category, and all that these are made of (`open`).
typedef _Known = ({
  List<String> facts,
  List<String> notes,
  Set<String> open,
  Map<String, int> time,
  List<MonthTurn> turns,
});

/// Helps the user write the chapter of a month (ADR 0223): it asks a few
/// questions, writes a short text from the answers, and changes that the way
/// they ask.
///
/// Only the user starts it: no wake, and one call for each thing they say. The
/// conversation is the log of an agent of its own, the chapter a document whose
/// versions are kept, and the user is the one who confirms it.
class MonthBiographer {
  new({
    required this._agents,
    required this._repository,
    required this._sync,
    required this._documents,
    required this._journal,
    required this._access,
    required this._timeOf,
    required this._inference,
    required this._resolveProfile,
    required this._logger,
    required this._onChanged,
  });

  final AgentService _agents;
  final AgentRepository _repository;
  final AgentSyncService _sync;
  final TaskDocumentRepository _documents;
  final JournalDb _journal;
  final QuerySourceAccess _access;

  /// The seconds of each category in a month, without private entries.
  final Future<Map<String, int>> Function(DateTime month) _timeOf;
  final CloudInferenceRepository _inference;
  final Future<ResolvedProfile?> Function() _resolveProfile;
  final DomainLogger _logger;
  final void Function(String agentId) _onChanged;

  static const _uuid = Uuid();

  /// How far back it looks for earlier chapters, and how many it reads.
  static const _earlierMonths = 12;
  static const _earlierChapters = 3;

  /// Asks the first question about [month], unless something was said or
  /// written already. Words of the user that were left without an answer, as
  /// when the app was closed, get theirs.
  Future<void> open(TunnelMonth month, MonthBiographerWords words) async {
    final agentId = await _agentOf(month.month);
    final last = (await loadAgentChatMessages(
      _repository,
      agentId,
    )).lastOrNull;
    if (last?.role == AgentChatRole.user) {
      return answer(month, last!.id, words);
    }
    if (last != null || await _chapterOf(month.month) != null) return;
    await _answer(month, words, replyId: _derived('$agentId:opening'));
  }

  /// Sends [text] and returns once it is answered. Throws a
  /// [MonthBiographerException] when it is not.
  Future<void> say(
    TunnelMonth month,
    String text,
    MonthBiographerWords words,
  ) async {
    final said = text.trim();
    if (said.isEmpty) return;
    final agentId = await _agentOf(month.month);
    final messageId = _uuid.v4();
    await _store(
      agentId: agentId,
      messageId: messageId,
      kind: AgentMessageKind.user,
      content: {'text': said},
    );
    await answer(month, messageId, words);
  }

  /// Answers the stored turn [messageId]. Again after a failure, too.
  Future<void> answer(
    TunnelMonth month,
    String messageId,
    MonthBiographerWords words,
  ) => _answer(
    month,
    words,
    replyId: _derived('$messageId:reply'),
    messageId: messageId,
  );

  Future<void> _answer(
    TunnelMonth month,
    MonthBiographerWords words, {
    required String replyId,
    String? messageId,
  }) async {
    Never fail(MonthBiographerProblem problem, [Object? cause]) =>
        throw MonthBiographerException(
          problem,
          messageId: messageId,
          cause: cause,
        );
    try {
      final agentId = monthBiographerId(month.month);
      if (await _repository.getEntity(replyId) != null) return;
      final profile = await _resolveProfile();
      if (profile == null) fail(MonthBiographerProblem.noModel);

      final chat = await loadAgentChatMessages(_repository, agentId);
      final chapter = await _chapterOf(month.month);
      final isOpening = messageId == null;
      final known = await _knownOf(month, chat, withWords: isOpening);
      final asked = chat.where(
        (it) => it.operationId == monthQuestionOperation,
      );
      final mayAsk =
          isOpening ||
          asked.length < monthQuestionLimit &&
              chat.lastOrNull?.text != words.writeNow;
      final turns = known.turns;
      final text = chapter?.version.data.markdown;
      final prompt = monthBiographerPrompt(
        month: _nameOf(month.month),
        languageCode: words.languageCode,
        facts: known.facts,
        notes: known.notes,
        earlier: await _earlierThan(month.month),
        chapter: text,
        turns: turns,
      );
      Future<MonthBiographerAnswer?> ask(
        String prompt, {
        required bool mayAsk,
      }) => _ask(
        profile,
        prompt,
        mayAsk: mayAsk,
        mayWrite: !isOpening,
        hasChapter: chapter != null,
      );
      // A call takes a while: something of the month can be private or gone by
      // then, or the user wrote themselves. Its answer is void then, and nothing
      // is sent again. Less time in a category is an entry that was closed.
      Future<void> check() async {
        final now = await _knownOf(month, chat, withWords: false);
        final shown = await _chapterOf(month.month);
        if (!now.open.containsAll(known.open) ||
            !now.notes.toSet().containsAll(known.notes) ||
            known.time.entries.any(
              (it) => (now.time[it.key] ?? 0) < it.value,
            ) ||
            shown?.version.id != chapter?.version.id ||
            shown?.document.data.closing != chapter?.document.data.closing) {
          fail(MonthBiographerProblem.changed);
        }
      }

      var answer = await ask(prompt, mayAsk: mayAsk);
      await check();
      final limit = monthChapterLimit(
        notes: known.notes,
        chapter: text,
        turns: turns,
      );
      if (answer?.chapter case final written?
          when isMonthChapterTooLong(written, limit)) {
        final again = await ask(
          '$prompt\n\n${monthChapterTooLong(written, limit)}',
          mayAsk: false,
        );
        await check();
        answer = again?.chapter == null ? answer : again;
      }
      if (answer == null) fail(MonthBiographerProblem.failed);

      var chapterId = chapter?.document.id;
      if (answer.chapter case final written?) {
        final (:status, :documentId) = await _write(
          month.month,
          written,
          words,
          over: chapter,
          // Written over another version it is another one, too.
          input: '$replyId:chapter:${chapter?.version.id}',
          modelId: profile.thinkingModelId,
        );
        switch (status) {
          case TaskDocumentWriteStatus.written:
            chapterId = documentId;
          case TaskDocumentWriteStatus.stale || TaskDocumentWriteStatus.missing:
            fail(MonthBiographerProblem.changed);
          case TaskDocumentWriteStatus.failed:
            fail(MonthBiographerProblem.failed);
        }
      }
      final question = answer.question;
      final reply =
          question ?? (answer.reply.isEmpty ? words.ready : answer.reply);
      await _store(
        agentId: agentId,
        messageId: replyId,
        kind: AgentMessageKind.action,
        toolName: AgentConversationToolNames.replyToUser,
        operationId: question == null ? messageId : monthQuestionOperation,
        content: {
          'text': reply,
          'told': known.open.toList(),
          'surface': AgentReplySurface.compose(
            surfaceId: replyId,
            text: reply,
            // Shown with what decides it: the user confirms it, or not.
            proposalIds: [if (question == null) ?chapterId],
            quickReplies: [
              if (question == null)
                words.shorter
              else if (!isOpening || known.notes.isNotEmpty)
                words.writeNow,
            ],
          ).message,
        },
      );
    } on MonthBiographerException {
      rethrow;
    } on Object catch (error, stackTrace) {
      _logger.error(
        LogDomain.ai,
        error,
        message: 'The biographer could not answer',
        stackTrace: stackTrace,
        subDomain: 'monthBiographer',
      );
      fail(MonthBiographerProblem.failed, error);
    }
  }

  Future<MonthBiographerAnswer?> _ask(
    ResolvedProfile profile,
    String prompt, {
    required bool mayAsk,
    required bool mayWrite,
    required bool hasChapter,
  }) async {
    final tools = monthBiographerTools(mayAsk: mayAsk, mayWrite: mayWrite);
    final response = await _inference.generateToolCalls(
      prompt: prompt,
      systemMessage: monthBiographerSystemMessage,
      model: profile.thinkingModelId,
      provider: profile.thinkingProvider,
      temperature: 0.3,
      maxCompletionTokens: null,
      tools: tools,
      toolChoice: tools.length > 1
          ? null
          : forcedToolChoiceFor(
              modelId: profile.thinkingModelId,
              toolName: tools.single.function.name,
            ),
      attribution: const OneShotGenerationAttribution(
        workType: AiWorkType.textGeneration,
      ),
    );
    return parseMonthBiographerAnswer(
      response.toolCalls,
      response.content,
      mayAsk: mayAsk,
      mayWrite: mayWrite,
      hasChapter: hasChapter,
    );
  }

  /// What may be told of [month] now. A question was made from all of it, so
  /// one in [chat] is left out once any of that became private or quiet.
  Future<_Known> _knownOf(
    TunnelMonth month,
    List<AgentChatMessage> chat, {
    required bool withWords,
  }) async {
    final notes = await _journal.getLinkedEntities(
      tunnelMonthNotesId(month.month),
    );
    final time = await _timeOf(month.month);
    final told = {
      for (final it in chat)
        if (it.role == AgentChatRole.agent) it.id: await _toldBefore(it.id),
    };
    final ids = {
      ...monthFactIds(month),
      ...time.keys,
      for (final it in notes) it.meta.id,
    };
    final access = await _access.load({
      ...ids,
      for (final it in told.values) ...it,
    });
    bool isOpen(String id) => isOpenToBiographer(id, access);
    final sent = [
      for (final it in chat)
        if (told[it.id]?.every(isOpen) ?? true) it,
    ];
    return (
      facts: monthFacts(month, access, time: time, withWords: withWords),
      notes: monthNotes(notes, access),
      // What an earlier question knew of can come back in the next one.
      open: {
        ...ids.where(isOpen),
        for (final it in sent) ...?told[it.id],
      },
      time: time,
      turns: [
        for (final it in sent)
          (isUser: it.role == AgentChatRole.user, text: it.text),
      ],
    );
  }

  /// The ids the biographer knew about when it said [messageId].
  Future<List<String>> _toldBefore(String messageId) async =>
      switch (await _repository.getEntity('$messageId:payload')) {
        AgentMessagePayloadEntity(content: {'told': final List<Object?> ids}) =>
          ids.cast(),
        _ => const [],
      };

  Future<({TaskDocumentEntry document, TaskDocumentVersionEntry version})?>
  _chapterOf(DateTime month) async {
    final document = await _documents.chapterOf(tunnelMonthNotesId(month));
    final version = document == null
        ? null
        : await _documents.currentVersion(document);
    return version == null ? null : (document: document!, version: version);
  }

  /// The chapters the user confirmed last before [month], the oldest first, as
  /// they confirmed them.
  Future<List<({String month, String text})>> _earlierThan(
    DateTime month,
  ) async {
    final found = <({String month, String text})>[];
    for (var back = 1; back <= _earlierMonths; back++) {
      final other = DateTime(month.year, month.month - back);
      final closing = (await _documents.chapterOf(
        tunnelMonthNotesId(other),
      ))?.data.closing;
      if (closing == null) continue;
      final version = await _documents.version(closing.versionId);
      if (version == null) continue;
      found.add((month: _nameOf(other), text: version.data.markdown));
      if (found.length == _earlierChapters) break;
    }
    return found.reversed.toList();
  }

  /// Stores [text] as the agent's version of the chapter, over the one it read.
  /// A confirmed one is changed too, as the user asked for that; it stays in the
  /// history as they confirmed it.
  Future<({TaskDocumentWriteStatus status, String? documentId})> _write(
    DateTime month,
    String text,
    MonthBiographerWords words, {
    required ({TaskDocumentEntry document, TaskDocumentVersionEntry version})?
    over,
    required String input,
    required String modelId,
  }) async {
    if (over != null && over.version.data.markdown == text) {
      return (
        status: TaskDocumentWriteStatus.written,
        documentId: over.document.id,
      );
    }
    final document =
        over?.document ??
        await _documents.createChapter(
          monthId: tunnelMonthNotesId(month),
          title: words.monthName,
        );
    if (document == null) {
      return (status: TaskDocumentWriteStatus.failed, documentId: null);
    }
    final result = await _documents.writeVersion(
      documentId: document.id,
      markdown: text,
      author: TaskDocumentAuthor.agent,
      baseVersionId: over?.version.id,
      overClosing: over?.document.data.closing,
      uuidV5Input: input,
      modelId: modelId,
    );
    return (status: result.status, documentId: document.id);
  }

  Future<String> _agentOf(DateTime month) async {
    final id = monthBiographerId(month);
    if (await _agents.getAgent(id) == null) {
      await _sync.runInTransaction(() async {
        if (await _agents.getAgent(id) != null) return;
        await _agents.createAgent(
          agentId: id,
          kind: AgentKinds.biographerAgent,
          displayName: 'Biographer ${tunnelMonthKey(month)}',
          config: const AgentConfig(),
        );
      });
    }
    return id;
  }

  Future<void> _store({
    required String agentId,
    required String messageId,
    required AgentMessageKind kind,
    required Map<String, Object?> content,
    String? toolName,
    String? operationId,
  }) async {
    final now = clock.now();
    final payloadId = '$messageId:payload';
    try {
      await _sync.runInTransaction(() async {
        await _sync.upsertEntity(
          AgentDomainEntity.agentMessagePayload(
            id: payloadId,
            agentId: agentId,
            createdAt: now,
            vectorClock: null,
            content: content,
          ),
        );
        await _sync.upsertEntity(
          AgentDomainEntity.agentMessage(
            id: messageId,
            agentId: agentId,
            threadId: messageId,
            kind: kind,
            createdAt: now,
            vectorClock: null,
            contentEntryId: payloadId,
            metadata: AgentMessageMetadata(
              toolName: toolName,
              operationId: operationId,
            ),
          ),
        );
      });
    } on Object catch (error, stackTrace) {
      // Stored, but not on its way to the other devices yet, which catch up.
      // Sending the words again would store them twice.
      if (await _repository.getEntity(messageId) == null) rethrow;
      _logger.error(
        LogDomain.sync,
        error,
        message: 'A turn with the biographer was stored but not sent',
        stackTrace: stackTrace,
        subDomain: 'monthBiographer',
      );
    }
    _onChanged(agentId);
  }

  static String _derived(String input) => _uuid.v5(Namespace.nil.value, input);

  /// In English, as everything else it is told.
  static String _nameOf(DateTime month) =>
      DateFormat('MMMM y', 'en_US').format(month);
}
