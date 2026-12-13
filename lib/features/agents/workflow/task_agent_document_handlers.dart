part of 'task_agent_strategy.dart';

/// The document tools of [TaskAgentStrategy] (ADR 0167): reading a
/// document's text, validating and writing a version of one, and queueing a
/// proposed document for the user to generate (ADR 0187).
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
  /// - the text is there, and the call names either a document the wake's
  ///   Documents section listed or a title for a new one;
  /// - a document that has text was read in this wake, so the new version
  ///   starts from what the document says now, not from nothing;
  /// - the version it is written over is the one that read returned (the
  ///   listed one for a document without text) — never taken from the model
  ///   — so the write lands only while the document still shows it, and an
  ///   edit the user made meanwhile is never replaced;
  /// - one version per document in a wake, and one new document per title.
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
    final rawTitle = args['newTitle'];
    final documentId = rawId is String ? rawId.trim() : '';
    final newTitle = rawTitle is String ? rawTitle.trim() : '';
    if (documentId.isEmpty == newTitle.isEmpty) {
      return refuse(
        'ERROR: give either "documentId" of a document the Documents '
        'section lists, or "newTitle" for a new document — one of them. '
        'Nothing was written.',
      );
    }

    final String writtenKey;
    final Map<String, dynamic> canonicalArgs;
    if (documentId.isNotEmpty) {
      final document = taskDocuments
          .where((candidate) => candidate.id == documentId)
          .firstOrNull;
      if (document == null) {
        return refuse(
          'ERROR: this task holds no document `$documentId`. Use an id the '
          'Documents section lists, or "newTitle" to create one. Nothing '
          'was written.',
        );
      }
      writtenKey = 'id:$documentId';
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
      canonicalArgs = {
        'documentId': documentId,
        'baseVersionId': ?baseVersionId,
        'markdown': markdown,
        'changeSummary': changeSummary,
      };
    } else {
      writtenKey = 'title:${newTitle.toLowerCase()}';
      if (_writtenDocuments.contains(writtenKey)) {
        return refuse(
          'ERROR: you already created ${jsonEncode(newTitle)} in this '
          'wake. Nothing was written.',
        );
      }
      canonicalArgs = {
        'newTitle': newTitle,
        'markdown': markdown,
        'changeSummary': changeSummary,
      };
    }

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
        {...canonicalArgs}..remove('markdown'),
      );
    } else {
      // Whatever was read is no longer known to be what the document shows.
      _readDocumentVersions.remove(documentId);
    }
  }

  /// Creates a document for `write_document_with_skill`: a dedicated call
  /// writes it with the writing skill the agent chose from the wake's list,
  /// from the agent's request and the full task context, and it is stored at
  /// once as a new document of the task that carries the skill and a summary
  /// of its text (ADR 0185, ADR 0186).
  ///
  /// Refused before anything is paid for when an argument is missing, the
  /// skill is not in the library, a document of that title was created in
  /// this wake already, or no model can write it — the skill's own model is
  /// gone, or it names none and the profile has no high-end model. The agent
  /// tells the user then, rather than writing the text itself. A failed
  /// model call is refused too, and not retried: another attempt would be
  /// another charge.
  Future<void> _handleWriteDocumentWithSkill(
    Map<String, dynamic> args,
    String callId,
    ConversationManager manager,
  ) async {
    const tool = TaskAgentToolNames.writeDocumentWithSkill;
    Future<void> refuse(String message) async {
      await _recordActionMessage(toolName: tool, args: args);
      manager.addToolResponse(toolCallId: callId, response: message);
      await _recordToolResultMessage(toolName: tool, errorMessage: message);
    }

    String argument(String key) =>
        args[key] is String ? (args[key] as String).trim() : '';
    final skillId = argument('skillId');
    final newTitle = argument('newTitle');
    final request = argument('request');
    if (skillId.isEmpty || newTitle.isEmpty || request.isEmpty) {
      return refuse(
        'ERROR: $tool requires "skillId", "newTitle" and "request". Nothing '
        'was written.',
      );
    }
    final writtenKey = 'title:${newTitle.toLowerCase()}';
    if (_writtenDocuments.contains(writtenKey)) {
      return refuse(
        'ERROR: you already created ${jsonEncode(newTitle)} in this wake. '
        'Nothing was written.',
      );
    }
    final runner = skillRunner;
    final library = documentSkills;
    final resolved = profile;
    if (runner == null || library == null || resolved == null) {
      return refuse('ERROR: $tool is not configured. Nothing was written.');
    }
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
      return refuse(
        'ERROR: the writing skills could not be read right now. Do not write '
        'the document yourself and do not try again in this wake; tell the '
        'user in your report. Nothing was written.',
      );
    }
    if (skill == null) {
      return refuse(
        'ERROR: there is no writing skill `$skillId`. Use an id from the '
        'writing skills listed under Documents. Nothing was written.',
      );
    }

    // The version's id is known before the call, so its cost is attributed
    // to the version it pays for.
    final effectKey = 'document-write:${const Uuid().v4()}';
    final versionId = MetadataService.deterministicId(
      ChangeEffect(key: effectKey).entityInput(taskDocumentVersionEffectRole),
    );
    final SkillDocumentDraft draft;
    try {
      draft = await runner.generateTaskDocument(
        skill: skill.skill,
        profile: resolved,
        taskId: taskId,
        request: request,
        output: AiArtifactReference(
          type: AiArtifactType.journalEntry,
          id: versionId,
        ),
      );
    } on DocumentModelUnavailable catch (unavailable) {
      final name = jsonEncode(skill.skill.name);
      final why = switch (unavailable.problem) {
        DocumentModelProblem.noHighEndModel =>
          "the writing skill $name names no model, and this task's inference "
              'profile has no high-end thinking model to write it with',
        DocumentModelProblem.assignedModelUnavailable =>
          'the model the writing skill $name writes with is not available on '
              'this device',
      };
      return refuse(
        'ERROR: $why. Do not write the document yourself: call '
        '${TaskAgentToolNames.proposeDocument} with the same "skillId", '
        '"newTitle" and "request", so the user can choose a model and start '
        'the writing. Nothing was written.',
      );
    } catch (error, stackTrace) {
      _domainLogger.error(
        LogDomain.agentWorkflow,
        error,
        stackTrace: stackTrace,
        subDomain: 'TaskAgentStrategy',
        message: 'Failed to write a document with a skill',
      );
      return refuse(
        'ERROR: the document could not be written: the call that writes it '
        'failed. Do not try again in this wake; tell the user in your '
        'report. Nothing was written.',
      );
    }

    final canonicalArgs = <String, dynamic>{
      'newTitle': newTitle,
      'markdown': draft.markdown,
      'summary': ?draft.summary,
      'oneLiner': ?draft.oneLiner,
      'skillId': skill.id,
      'skillRevision': documentSkillRevision(skill.skill),
      'sources': [for (final source in draft.sources) source.name],
      'effectKey': effectKey,
    };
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
        {...canonicalArgs}..remove('markdown'),
      );
    }
  }

  /// Queues a document for the user to review before a writing skill writes
  /// it. A named skill must be one the library holds; none leaves the choice
  /// to the user. The wake's profile is stamped on the proposal, so Generate
  /// defaults to the model this task's profile names (ADR 0187).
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
      return 'Skipped: $addRedundancy';
    }
    _domainLogger.log(
      LogDomain.agentWorkflow,
      'Deferred tool $tool to change set '
      '(${csBuilder.items.length} items total)',
      subDomain: 'TaskAgentStrategy',
    );
    return 'OK — the document is proposed: the user reviews the skill and '
        'model and starts the writing. Do NOT call $tool again, and do not '
        'write the document yourself.${_remainingDeferredToolHint(tool)}';
  }
}
