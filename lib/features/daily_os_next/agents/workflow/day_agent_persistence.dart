part of 'day_agent_workflow.dart';

/// Write-only persistence helpers of [DayAgentWorkflow]: messages,
/// thoughts, observations, and token usage.
extension DayAgentPersistence on DayAgentWorkflow {
  Future<void> _persistUserMessage({
    required String agentId,
    required String threadId,
    required String runKey,
    required String userMessage,
    required DateTime now,
    required String payloadId,
    required String messageId,
    WakeMemoryView? memoryView,
  }) async {
    try {
      // ADR 0020 v2 prompt records: when the read flipped, the `<day_log>`
      // section is a pure function of the synced event log — store the payload
      // WITHOUT the whole section plus the reconstruction marker. The day log
      // is multi-line, so we splice on the section boundaries (not a single
      // line) and re-render it between the tags on reconstruction
      // (`day-log-section` wrap).
      var content = <String, Object?>{'text': userMessage};
      if (memoryView != null && memoryView.useCompactedLog) {
        final sectionStart = userMessage.indexOf(dayLogSectionOpenMarker);
        if (sectionStart >= 0) {
          final closeStart = userMessage.indexOf(
            dayLogSectionCloseMarker,
            sectionStart + dayLogSectionOpenMarker.length,
          );
          if (closeStart > sectionStart) {
            final tailStart = closeStart + dayLogSectionCloseMarker.length;
            content = encodePromptRecord(
              // The whole `<day_log>…</day_log>` section is derivable, so head
              // ends just before it and tail begins just after it.
              head: userMessage.substring(0, sectionStart),
              tail: userMessage.substring(tailStart),
              summaryId: memoryView.activeSummaryId,
              until: memoryView.lastEventPosition,
              wrap: promptRecordWrapDayLogSection,
            );
          }
        }
      }
      await syncService.upsertEntity(
        AgentDomainEntity.agentMessagePayload(
          id: payloadId,
          agentId: agentId,
          createdAt: now,
          vectorClock: null,
          content: content,
        ),
      );
      await syncService.upsertEntity(
        AgentDomainEntity.agentMessage(
          id: messageId,
          agentId: agentId,
          threadId: threadId,
          kind: AgentMessageKind.user,
          createdAt: now,
          vectorClock: null,
          contentEntryId: payloadId,
          metadata: AgentMessageMetadata(runKey: runKey),
        ),
      );
    } catch (e, s) {
      logError(
        'failed to persist day-agent user message',
        error: e,
        stackTrace: s,
      );
    }
  }

  Future<void> _persistThought({
    required String agentId,
    required String threadId,
    required String runKey,
    required String? thoughtText,
    required DateTime now,
  }) async {
    if (thoughtText == null || thoughtText.trim().isEmpty) return;
    final payloadId = workflowUuid.v4();
    await syncService.upsertEntity(
      AgentDomainEntity.agentMessagePayload(
        id: payloadId,
        agentId: agentId,
        createdAt: now,
        vectorClock: null,
        content: <String, Object?>{'text': thoughtText.trim()},
      ),
    );
    await syncService.upsertEntity(
      AgentDomainEntity.agentMessage(
        id: workflowUuid.v4(),
        agentId: agentId,
        threadId: threadId,
        kind: AgentMessageKind.thought,
        createdAt: now,
        vectorClock: null,
        contentEntryId: payloadId,
        metadata: AgentMessageMetadata(runKey: runKey),
      ),
    );
  }

  /// Lazily resolves a deferred capture event's inline content (its transcript)
  /// by capture id — invoked by the compactor only for the post-cutoff tail it
  /// renders, so folded captures never reload their transcript. Returns null
  /// when the capture is missing/not a capture (the event is then dropped).
  Future<Map<String, Object?>?> _resolveCaptureContent(
    String captureId,
  ) async {
    final entity = await agentRepository.getEntity(captureId);
    if (entity is! CaptureEntity) return null;
    return captureInlineContent(entity.transcript);
  }

  /// Writes the planner's answer in the day's planning chat as the
  /// `reply_to_user` row the chat shows, answering the wake's first chat
  /// turn: its words, and the surface that draws them with the tasks the
  /// wake made and the replies it offers to tap. Ids are derived from the
  /// run, so a retried write lands once.
  Future<void> _persistChatReply({
    required String agentId,
    required String threadId,
    required String runKey,
    required DailyOsPlannerWakeContext wakeContext,
    required DayChatReply? reply,
    required DateTime now,
  }) async {
    if (reply == null || !wakeContext.isChatWake) return;
    final payloadId = dayChatReplyId(agentId, runKey, 'reply-payload');
    final replyId = dayChatReplyId(agentId, runKey, 'reply');
    final text = sanitizeAgentReportText(reply.text, stripBareIds: true);
    await syncService.upsertEntity(
      AgentDomainEntity.agentMessagePayload(
        id: payloadId,
        agentId: agentId,
        createdAt: now,
        vectorClock: null,
        content: <String, Object?>{
          'text': text,
          'surface': dayChatReplySurface(replyId, text, reply),
        },
      ),
    );
    await syncService.upsertEntity(
      AgentDomainEntity.agentMessage(
        id: replyId,
        agentId: agentId,
        threadId: threadId,
        kind: AgentMessageKind.action,
        createdAt: now,
        vectorClock: null,
        contentEntryId: payloadId,
        metadata: AgentMessageMetadata(
          runKey: runKey,
          toolName: AgentConversationToolNames.replyToUser,
          operationId: wakeContext.chatMessageIds.first,
        ),
      ),
    );
  }
}

/// A stable id for the [part] of the day-chat reply that run [runKey] of
/// [agentId] writes.
String dayChatReplyId(String agentId, String runKey, String part) =>
    workflowUuid.v5(
      Namespace.url.value,
      'lotti://day-agent/$agentId/$runKey/$part',
    );
