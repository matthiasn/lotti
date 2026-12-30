part of 'task_agent_strategy.dart';

/// The calls whose text the user reads. A turn that chose the wrong language
/// wrote these in it too.
const Set<String> _writtenForTheUser = {
  TaskAgentToolNames.setTaskTitle,
  TaskAgentToolNames.updateReport,
  TaskAgentToolNames.addMultipleChecklistItems,
  TaskAgentToolNames.updateChecklistItems,
  TaskAgentToolNames.createFollowUpTask,
  TaskAgentToolNames.createTaskProject,
  TaskAgentToolNames.createTimeEntry,
  TaskAgentToolNames.updateTimeEntry,
};

/// Checks the first language of a task against the user's words.
extension TaskAgentLanguageCheck on TaskAgentStrategy {
  /// What to send back of [toolCalls], by tool name and language code, or null
  /// when the turn's language may stand.
  ///
  /// Read before any call of the turn runs: the title is applied and the report
  /// accepted at once, and neither can be written a second time. A choice is
  /// sent back once. Repeated in a later turn it stands, since the user may
  /// have asked for that language; repeated in the same turn it is a duplicate,
  /// made before the model saw the answer.
  Future<_LanguageObjection?> _objectionToTurn(List<ToolCall> toolCalls) async {
    final codes = {
      for (final call in toolCalls)
        if (resolveTaskAgentToolAlias(call.function.name) ==
            TaskAgentToolNames.setTaskLanguage)
          ?_languageCodeOf(call),
    }.difference(_questionedLanguages);
    if (codes.isEmpty ||
        resolveTaskWords == null ||
        _usedDeferredTools.contains(TaskAgentToolNames.setTaskLanguage) ||
        !await _shouldAutoApplyInitialField((s) => s.languageCode)) {
      return null;
    }
    final TaskWords words;
    try {
      words = await resolveTaskWords!();
    } catch (_) {
      // Unread words prove nothing against the choice.
      return null;
    }
    final answers = {for (final code in codes) code: ?words.objectionTo(code)};
    if (answers.isEmpty) return null;
    _questionedLanguages.addAll(answers.keys);
    if (!words.isEmpty) {
      // A title from an earlier turn may be in that language as well. Written
      // again, it becomes a proposal.
      _usedDeferredTools.remove(TaskAgentToolNames.setTaskTitle);
    }
    return _LanguageObjection(answers, holdsText: !words.isEmpty);
  }

  String? _languageCodeOf(ToolCall call) {
    try {
      final args = TaskAgentStrategy.parseToolArguments(
        call.function.arguments,
      );
      return _LanguageObjection.codeIn(args);
    } catch (_) {
      // The loop answers malformed arguments.
      return null;
    }
  }
}

class _LanguageObjection {
  new(this._answers, {required this.holdsText});

  /// Why a language is not set, by its code.
  final Map<String, String> _answers;

  /// Whether the text written along with it goes back too.
  final bool holdsText;

  static String? codeIn(Map<String, dynamic> args) =>
      switch (args['languageCode']) {
        final String code => code.trim().toLowerCase(),
        _ => null,
      };

  /// The answer to a call that is sent back, or null when it may run.
  String? answerTo(String toolName, Map<String, dynamic> args) {
    if (toolName == TaskAgentToolNames.setTaskLanguage) {
      return _answers[codeIn(args)];
    }
    if (!holdsText || !_writtenForTheUser.contains(toolName)) return null;
    return 'Not done: it came with a language that is not the one of the '
        "user's words. Send it again, written in the language that the answer "
        'to set_task_language names.';
  }
}
