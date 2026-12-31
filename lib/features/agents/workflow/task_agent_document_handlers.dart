part of 'task_agent_strategy.dart';

/// The document tools of [TaskAgentStrategy] (ADR 0167): reading a
/// document's text, validating and writing a version of one, and queueing a
/// proposed document for the user to generate — the only way the agent
/// creates one (ADR 0187, ADR 0189).
extension TaskAgentDocumentHandlers on TaskAgentStrategy {
  /// Answers `read_document` with the text of the version the document
  /// shows, as the user's data. A document the task does not hold, or a
  /// read that fails, answers with a sentence, and the wake goes on.
  Future<void> _handleReadDocument(
    Map<String, dynamic> args,
    String callId,
    ConversationManager manager,
  ) async {
    const tool = TaskAgentToolNames.readDocument;
    final rawId = args['documentId'];
    final documentId = rawId is String ? rawId.trim() : '';
    final read = readTaskDocument;
    String? errorMessage;
    String? response;
    if (read == null) {
      errorMessage = 'Error: $tool is not available.';
    } else if (documentId.isEmpty) {
      errorMessage =
          'Error: "documentId" is required, as listed in the Documents '
          'section.';
    } else {
      try {
        final text = await read(documentId);
        if (text == null) {
          errorMessage =
              'Error: this task holds no document `$documentId`. Use an id '
              'the Documents section lists.';
        } else {
          final skillId = text.skillId;
          // The user's version of the skill, as it reads now.
          final skill = skillId == null
              ? null
              : await documentSkills?.find(skillId);
          final page = _pages.read(
            scope: '$tool/$documentId/${text.summary.versionId}',
            text: renderTaskDocumentText(text, skill: skill?.skill),
            cursor: args['cursor'],
          );
          // Only a complete read of the same version authorizes a write.
          if (page.complete) {
            _readDocumentVersions[documentId] = text.summary.versionId;
          } else {
            _readDocumentVersions.remove(documentId);
          }
          if (page.text == ToolResultPager.unavailable) {
            errorMessage = page.text;
          } else {
            response = page.text;
          }
        }
      } catch (error, stackTrace) {
        _domainLogger.error(
          LogDomain.agentWorkflow,
          error,
          stackTrace: stackTrace,
          subDomain: 'TaskAgentStrategy',
          message: 'Failed to read a task document',
        );
        errorMessage = 'Error: the document could not be read right now.';
      }
    }
    manager.addToolResponse(
      toolCallId: callId,
      response: errorMessage ?? response!,
    );
    await _recordToolResultMessage(toolName: tool, errorMessage: errorMessage);
  }

  /// Validates a `write_document_version` and writes it (ADR 0167).
  ///
  /// The version is written at once, as the agent's: the user reads it on
  /// the document and goes back through its history if it is not wanted.
  /// What stands in for a confirmation is checked here, fail-closed:
  ///
  /// - the text is there, and the call names a document the wake's
  ///   Documents section listed — a new document is proposed instead;
  /// - a document that has text was read in this wake, so the new version
  ///   starts from what the document says now, not from nothing;
  /// - the version it is written over is the one that read returned (the
  ///   listed one for a document without text) — never taken from the model
  ///   — so the write lands only while the document still shows it, and an
  ///   edit the user made meanwhile is never replaced;
  /// - one version per document in a wake.
  ///
  /// A refused write, a stale one included, tells the agent what to do next;
  /// a stale one has to be read again first.
  Future<void> _handleWriteDocumentVersion(
    Map<String, dynamic> args,
    String callId,
    ConversationManager manager,
  ) async {
    const tool = TaskAgentToolNames.writeDocumentVersion;
    Future<void> refuse(String message) async {
      await _recordActionMessage(toolName: tool, args: args);
      manager.addToolResponse(toolCallId: callId, response: message);
      await _recordToolResultMessage(toolName: tool, errorMessage: message);
    }

    final markdown = args['markdown'];
    if (markdown is! String || markdown.trim().isEmpty) {
      return refuse(
        'ERROR: $tool requires the complete "markdown" of the version. '
        'Nothing was written.',
      );
    }
    final rawSummary = args['changeSummary'];
    final changeSummary = rawSummary is String ? rawSummary.trim() : '';
    final rawId = args['documentId'];
    final documentId = rawId is String ? rawId.trim() : '';
    if (documentId.isEmpty) {
      return refuse(
        'ERROR: $tool only writes a new version of a document the '
        'Documents section lists, by its "documentId". You never create a '
        'document: call ${TaskAgentToolNames.proposeDocument} with the '
        '"newTitle", the "request" and the writing skill that fits, and the '
        'user starts the writing. Nothing was written.',
      );
    }
    final document = taskDocuments
        .where((candidate) => candidate.id == documentId)
        .firstOrNull;
    if (document == null) {
      return refuse(
        'ERROR: this task holds no document `$documentId`. Use an id the '
        'Documents section lists, or call '
        '${TaskAgentToolNames.proposeDocument} for a new one. Nothing was '
        'written.',
      );
    }
    final writtenKey = 'id:$documentId';
    if (_writtenDocuments.contains(writtenKey)) {
      return refuse(
        'ERROR: you already wrote a version of '
        '${jsonEncode(document.title)} in this wake. Nothing was written.',
      );
    }
    final wasRead = _readDocumentVersions.containsKey(documentId);
    if (!wasRead && document.versionId != null) {
      return refuse(
        'ERROR: call ${TaskAgentToolNames.readDocument} for '
        '`$documentId` first, then write the new version from its text, '
        'keeping what the user did not ask to change. Nothing was '
        'written.',
      );
    }
    final baseVersionId = wasRead
        ? _readDocumentVersions[documentId]
        : document.versionId;
    final canonicalArgs = <String, dynamic>{
      'documentId': documentId,
      'baseVersionId': ?baseVersionId,
      'markdown': markdown,
      'changeSummary': changeSummary,
      'modelId': ?profile?.thinkingModelId,
    };

    // The executor enforces the category policy and records the call and
    // its result.
    final result = await executor.execute(
      toolName: tool,
      args: canonicalArgs,
      targetEntityId: taskId,
      resolveCategoryId: resolveCategoryId,
      executeHandler: () => executeToolHandler(tool, canonicalArgs, manager),
      readVectorClock: readVectorClock,
    );
    manager.addToolResponse(toolCallId: callId, response: result.output);
    if (result.success) {
      _writtenDocuments.add(writtenKey);
      _recordSuccessfulMutation(
        tool,
        // Not the text: the report's editor needs only what was written.
        {...canonicalArgs}
          ..remove('markdown')
          ..remove('modelId'),
      );
    } else {
      // Whatever was read is no longer known to be what the document shows.
      _readDocumentVersions.remove(documentId);
    }
  }

  /// Queues a document for the user to review before a writing skill writes
  /// it. A named skill must be one the library holds; none leaves the choice
  /// to the user. The wake's profile is stamped on the proposal, so Generate
  /// defaults to the model this task's profile names (ADR 0187). A wake may
  /// queue several, one call each; the answer says so, since a model told
  /// not to call the tool again proposed the first of three and stopped.
  Future<String> _queueProposeDocumentProposal(
    ChangeSetBuilder csBuilder,
    Map<String, dynamic> args,
  ) async {
    const tool = TaskAgentToolNames.proposeDocument;
    String argument(String key) =>
        args[key] is String ? (args[key] as String).trim() : '';
    final newTitle = argument('newTitle');
    final request = argument('request');
    final skillId = argument('skillId');
    if (newTitle.isEmpty || request.isEmpty) {
      return 'ERROR: $tool requires "newTitle" and "request". No proposal '
          'was queued.';
    }
    final library = documentSkills;
    if (library == null) {
      return 'ERROR: $tool is not configured. No proposal was queued.';
    }
    if (skillId.isNotEmpty) {
      final DocumentSkill? skill;
      try {
        skill = await library.find(skillId);
      } catch (error, stackTrace) {
        _domainLogger.error(
          LogDomain.agentWorkflow,
          error,
          stackTrace: stackTrace,
          subDomain: 'TaskAgentStrategy',
          message: 'Failed to read the writing skills',
        );
        return 'ERROR: the writing skills could not be read right now. Tell '
            'the user in your report. No proposal was queued.';
      }
      if (skill == null) {
        return 'ERROR: there is no writing skill `$skillId`. Use an id the '
            'Documents section lists, or leave "skillId" out for the user to '
            'choose. No proposal was queued.';
      }
    }

    final canonicalArgs = <String, dynamic>{
      'newTitle': newTitle,
      'request': request,
      'openQuestions': ?proposedOpenQuestions(args),
      if (skillId.isNotEmpty) 'skillId': skillId,
      'profileId': ?profile?.profileId,
    };
    final addRedundancy = await csBuilder.addItem(
      toolName: tool,
      args: canonicalArgs,
      humanSummary: TaskAgentChangeHandlers._generateHumanSummary(
        tool,
        canonicalArgs,
      ),
    );
    if (addRedundancy != null) {
      return 'Skipped: $addRedundancy A second document needs a title of '
          'its own.';
    }
    _domainLogger.log(
      LogDomain.agentWorkflow,
      'Deferred tool $tool to change set '
      '(${csBuilder.items.length} items total)',
      subDomain: 'TaskAgentStrategy',
    );
    return 'OK — "$newTitle" is proposed: the user reviews the skill and '
        'model and starts the writing. Do not propose it again, and do not '
        'write the document yourself. When the user asked for more '
        'documents, call $tool once for each of the others, each under its '
        'own title.${_remainingDeferredToolHint(tool)}';
  }
}
