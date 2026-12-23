import 'package:intl/intl.dart';
import 'package:lotti/classes/directed_relation.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/tools/event_tool_definitions.dart';
import 'package:lotti/features/agents/tools/project_tool_definitions.dart';
import 'package:lotti/features/agents/ui/time_entry_labels.dart';
import 'package:lotti/features/ai/backfill/inference_backfill.dart';
import 'package:lotti/features/ai/functions/task_due_date_handler.dart'
    show isValidDueDateWireValue;
import 'package:lotti/l10n/app_localizations.dart';

/// Rebuilds a proposal's display text in the reader's language from the tool
/// call that produced it.
///
/// `ChangeItem.humanSummary` is generated headlessly during an agent wake,
/// where no `BuildContext` and no locale exist, and is then **persisted into a
/// synced entity** — so it is English on every device forever, and cannot be
/// retranslated in place without rewriting history on every peer. It also
/// backs `ChangeItem.displayDuplicateKey` and the retraction matcher, so its
/// value must stay stable regardless of who is reading.
///
/// The fix is therefore to re-derive the sentence at render time from
/// `toolName` + `args`, which *are* structured data, and to keep the persisted
/// string as the fallback. Returns `null` when the tool has no shape here, or
/// when the args cannot identify the proposal's *subject* (a link with no
/// readable target, a checklist item with no title) — the caller then shows
/// the persisted English rather than nothing.
///
/// A missing or malformed *value* inside a known shape does **not** return
/// `null`: it degrades exactly as the wake-time generator degrades — `?` for
/// an absent status, the verbatim string for an unparseable timestamp —
/// because the persisted summary was built from these same args and carries
/// the identical degradation in English. Falling back would recover no
/// information; it would only surrender the translation. The one exception is
/// a non-numeric estimate: the estimate sentence is an ICU plural, and no
/// language can conjugate "minutes" around a value that is not a number, so
/// that case alone falls back to the persisted summary.
///
/// Values with an enumerable wire vocabulary — task status, task priority,
/// project status — render through the same localized labels the rest of the
/// UI uses for them, normalized the way their apply-path handlers normalize
/// them. A value outside the vocabulary passes through verbatim: what the
/// model actually asked for is still evidence, and the row must not hide it.
///
/// Every shape is a whole sentence from the ARB catalog. Nothing is assembled
/// from fragments in Dart, because word order, case and agreement differ by
/// language: see [knowledge/conventions/localization.md].
String? localizedChangeSummary(
  AppLocalizations messages,
  String toolName,
  Map<String, dynamic> args,
) => switch (toolName) {
  TaskAgentToolNames.assignTaskLabel when args['labelName'] is String =>
    messages.agentSummaryAssignLabel(args['labelName'] as String),
  TaskAgentToolNames.setTaskTitle => messages.agentSummarySetTitle(
    _string(args['title'], fallback: '?'),
  ),
  TaskAgentToolNames.updateTaskEstimate => _estimate(messages, args['minutes']),
  TaskAgentToolNames.updateTaskDueDate => messages.agentSummarySetDueDate(
    _dueDate(messages, args['dueDate']),
  ),
  TaskAgentToolNames.updateTaskPriority => messages.agentSummarySetPriority(
    _priority(messages, args['priority']),
  ),
  TaskAgentToolNames.setTaskStatus => messages.agentSummarySetStatus(
    _status(messages, args['status']),
  ),
  TaskAgentToolNames.setTaskLanguage => messages.agentSummarySetLanguage(
    _string(args['languageCode'], fallback: '?'),
  ),
  TaskAgentToolNames.createFollowUpTask => _followUp(messages, args),
  TaskAgentToolNames.linkTask => _link(messages, args),
  TaskAgentToolNames.setTaskProject => _project(messages, args),
  TaskAgentToolNames.createTaskProject => _createProject(messages, args),
  TaskAgentToolNames.linkPullRequest => _pullRequest(messages, args),
  TaskAgentToolNames.writeDocumentVersion ||
  TaskAgentToolNames.proposeDocument => _document(messages, args),
  TaskAgentToolNames.createTimeEntry => _createTimeEntry(messages, args),
  // The retired running-timer update carried only `summary` (plus a
  // `timerId` this sentence never names), so a proposal persisted under it
  // reads exactly like the text revision it became.
  TaskAgentToolNames.updateTimeEntry ||
  TaskAgentToolNames.updateRunningTimer => _updateTimeEntry(messages, args),

  // The literal spelling, not GoalAgentToolNames: `features/agents`
  // must not import goals (the plug-in direction the arch test pins).
  'propose_goal_revision' ||
  'propose_goal_revision_v2' => _goalRevision(messages, args),
  'propose_goal_next_step' => messages.goalNextStepProposalSummary(
    _string(args['title'], fallback: '?'),
  ),
  'propose_goal_habit_done' => messages.goalHabitDoneProposalSummary(
    _string(args['title'], fallback: '?'),
    _proposedDay(messages, args['day']),
  ),

  'propose_goal_habit' => [
    _string(args['title'], fallback: '?'),
    ?switch (args['perWeek']) {
      7 => messages.goalHabitEveryDay,
      final int count => messages.goalSetupTimesPerWeek(count),
      _ => null,
    },
    if (args['days'] case final List<dynamic> days when days.isNotEmpty)
      messages.goalHabitDaysDone(days.length),
  ].join(' · '),

  ProjectAgentToolNames.recommendNextSteps => _recommendNextSteps(
    messages,
    args,
  ),
  ProjectAgentToolNames.updateProjectStatus =>
    messages.agentSummaryUpdateProjectStatus(
      localizedProjectStatus(messages, args['status']),
    ),
  'create_and_link_task' => _string(args['title'], fallback: '?'),
  ProjectAgentToolNames.createTask => messages.agentSummaryCreateTask(
    _string(args['title'], fallback: '?'),
  ),

  EventAgentToolNames.suggestFollowUpTask => _suggestFollowUp(messages, args),
  EventAgentToolNames.suggestPerson => _suggestPerson(messages, args),
  // The note itself is the row's detail; the sentence says what confirming
  // does with it.
  EventAgentToolNames.suggestNote => messages.agentSummarySuggestNote,
  EventAgentToolNames.suggestEventDuration => _suggestEventTime(messages, args),

  // Batch tools reach the row already exploded into singular items, each
  // carrying the model's own element as its args.
  TaskAgentToolNames.addChecklistItem => _addChecklistItem(messages, args),
  TaskAgentToolNames.updateChecklistItem => _updateChecklistItem(
    messages,
    args,
  ),
  TaskAgentToolNames.migrateChecklistItem => _migrateChecklistItem(
    messages,
    args,
  ),

  _ when InferenceBackfillKind.fromToolName(toolName) != null => _backfill(
    messages,
    InferenceBackfillKind.fromToolName(toolName)!,
    args['capturedAt'],
    inEvent: args[inferenceBackfillInEventArg] == true,
  ),

  _ => null,
};

/// The sentence for a backfill suggestion, naming the entry by when it was
/// captured — fifteen photos waiting for analysis are otherwise fifteen
/// identical rows — and the context the run is framed by: the task, or the
/// event when [inEvent].
String _backfill(
  AppLocalizations messages,
  InferenceBackfillKind kind,
  Object? capturedAt, {
  required bool inEvent,
}) {
  final parsed = capturedAt is String ? DateTime.tryParse(capturedAt) : null;
  final date = parsed == null
      ? '?'
      : DateFormat.yMMMd(messages.localeName).add_jm().format(parsed);
  return switch ((kind, inEvent)) {
    (InferenceBackfillKind.imageAnalysis, false) =>
      messages.agentSummaryBackfillImageAnalysis(date),
    (InferenceBackfillKind.imageAnalysis, true) =>
      messages.agentSummaryBackfillImageAnalysisEvent(date),
    (InferenceBackfillKind.transcription, false) =>
      messages.agentSummaryBackfillTranscription(date),
    (InferenceBackfillKind.transcription, true) =>
      messages.agentSummaryBackfillTranscriptionEvent(date),
    (InferenceBackfillKind.audioSummary, false) =>
      messages.agentSummaryBackfillAudioSummary(date),
    (InferenceBackfillKind.audioSummary, true) =>
      messages.agentSummaryBackfillAudioSummaryEvent(date),
  };
}

/// The localized sentence for one directed task relationship, with [target]
/// as its object.
///
/// Mirrors `directedRelationLabel` in `relationship_type_selector.dart`, but
/// resolves a whole sentence rather than the standalone phrase that reads as a
/// dropdown option: "Blocks" cannot be dropped into the middle of a sentence,
/// in English or anywhere else.
String localizedRelationSentence(
  AppLocalizations messages,
  DirectedRelation relation,
  String target,
) => switch ((relation.type, relation.inverse)) {
  (EntryLinkType.blocks, false) => messages.linkSummaryBlocksPrimary(target),
  (EntryLinkType.blocks, true) => messages.linkSummaryBlocksInverse(target),
  (EntryLinkType.followsUp, false) => messages.linkSummaryFollowsUpPrimary(
    target,
  ),
  (EntryLinkType.followsUp, true) => messages.linkSummaryFollowsUpInverse(
    target,
  ),
  (EntryLinkType.duplicates, false) => messages.linkSummaryDuplicatesPrimary(
    target,
  ),
  (EntryLinkType.duplicates, true) => messages.linkSummaryDuplicatesInverse(
    target,
  ),
  (EntryLinkType.fixes, false) => messages.linkSummaryFixesPrimary(target),
  (EntryLinkType.fixes, true) => messages.linkSummaryFixesInverse(target),
  (EntryLinkType.supersedes, false) => messages.linkSummarySupersedesPrimary(
    target,
  ),
  (EntryLinkType.supersedes, true) => messages.linkSummarySupersedesInverse(
    target,
  ),
  // `basic` is symmetric, so it has no primary/inverse reading. `rating` and
  // `project` are not task relationships and cannot reach a link proposal.
  _ => messages.linkSummaryBasic(target),
};

String? _addChecklistItem(
  AppLocalizations messages,
  Map<String, dynamic> args,
) {
  final title = args['title'];
  if (title is! String || title.isEmpty) return null;
  return messages.agentSummaryAddItem(title);
}

/// A checklist update reads as its verb — archive, restore, check, uncheck.
///
/// Returns `null` unless the element carries its own `title`. For an update
/// addressed purely by id the title was resolved from the database during the
/// wake and never stored in `args`, so it survives only in the persisted
/// summary; falling back to that English string beats rendering a bare id.
String? _updateChecklistItem(
  AppLocalizations messages,
  Map<String, dynamic> args,
) {
  final title = args['title'];
  if (title is! String || title.isEmpty) return null;

  final isArchived = args['isArchived'];
  if (isArchived is bool) {
    return isArchived
        ? messages.agentSummaryArchiveItem(title)
        : messages.agentSummaryRestoreItem(title);
  }
  final isChecked = args['isChecked'];
  if (isChecked is bool) {
    return isChecked
        ? messages.agentSummaryCheckItem(title)
        : messages.agentSummaryUncheckItem(title);
  }
  // Neither flag set: the proposal is a rename, and the new title is right
  // here in the args.
  return messages.agentSummaryUpdateItem(title);
}

/// A checklist item moving to a freshly created follow-up task.
///
/// `migrate_checklist_items` requires `title` on every element precisely so it
/// can be displayed, so this is reconstructible where an id-only update is not.
String? _migrateChecklistItem(
  AppLocalizations messages,
  Map<String, dynamic> args,
) {
  final title = args['title'];
  if (title is! String || title.isEmpty) return null;
  return messages.agentSummaryMigrateItem(title);
}

/// A task status rendered through the same localized labels the task header
/// and status selector use.
///
/// The tool value is wire vocabulary (`IN PROGRESS`, `ON HOLD`), normalized
/// the way `TaskStatusHandler` normalizes it. Left raw it kept the row
/// half-English — `Status auf IN PROGRESS setzen` — in an otherwise translated
/// sentence. A value outside the vocabulary passes through verbatim: what the
/// model actually asked for is still evidence, and the proposal row must not
/// hide it.
String _status(AppLocalizations messages, Object? raw) {
  if (raw == null) return '?';
  final text = raw.toString();
  return switch (text.trim().toUpperCase()) {
    'OPEN' => messages.taskStatusOpen,
    'GROOMED' => messages.taskStatusGroomed,
    'IN PROGRESS' => messages.taskStatusInProgress,
    'BLOCKED' => messages.taskStatusBlocked,
    'ON HOLD' => messages.taskStatusOnHold,
    'DONE' => messages.taskStatusDone,
    'REJECTED' => messages.taskStatusRejected,
    _ => text,
  };
}

/// A task priority rendered through the same localized labels the task
/// header and priority selector use.
///
/// The tool vocabulary is `P0`–`P3`, accepted exactly as
/// `TaskPriorityHandler.parsePriority` accepts it. Left raw it kept the code
/// in an otherwise translated sentence, even though accepting the proposal
/// sets a priority the task UI displays as Urgent/High/Medium/Low. A value
/// outside the vocabulary passes through verbatim.
String _priority(AppLocalizations messages, Object? raw) {
  if (raw == null) return '?';
  final text = raw.toString();
  return switch (text.trim().toUpperCase()) {
    'P0' => messages.taskPriorityUrgent,
    'P1' => messages.taskPriorityHigh,
    'P2' => messages.taskPriorityMedium,
    'P3' => messages.taskPriorityLow,
    _ => text,
  };
}

/// A project status rendered through the labels the project status chips use.
///
/// The tool accepts aliases (`blocked`, `hold`, `done`, …) that the apply
/// path collapses into the six `ProjectStatus` variants, so displaying the
/// raw value could describe a different status than accepting the proposal
/// sets — `blocked` actually becomes On Hold. [canonicalProjectStatus] is the
/// same normalization the dispatcher applies; a value outside the vocabulary
/// passes through verbatim.
String localizedProjectStatus(AppLocalizations messages, Object? raw) {
  if (raw == null) return '?';
  final text = raw.toString();
  return switch (canonicalProjectStatus(text)) {
    'open' => messages.projectStatusOpen,
    'active' => messages.projectStatusActive,
    'monitoring' => messages.projectStatusMonitoring,
    'on_hold' => messages.projectStatusOnHold,
    'completed' => messages.projectStatusCompleted,
    'archived' => messages.projectStatusArchived,
    _ => text,
  };
}

/// The estimate sentence, or `null` when `minutes` is not a number.
///
/// The sentence is an ICU plural ("1 minute" / "45 minutes"), so it can only
/// be built around an actual number. A non-numeric value cannot fill a plural
/// slot in any language, and the persisted summary already shows the same
/// malformed value in English — so this is the one malformed-value case that
/// falls back rather than degrading in place.
String? _estimate(AppLocalizations messages, Object? raw) {
  final minutes = raw is num ? raw.toInt() : int.tryParse('$raw');
  if (minutes == null) return null;
  return messages.agentSummarySetEstimate(minutes);
}

/// A due date rendered the way the rest of the task UI renders one.
///
/// The tool argument is a `YYYY-MM-DD` wire string, validated with the same
/// [isValidDueDateWireValue] check `TaskDueDateHandler` applies before
/// writing. Anything else — including a parseable-but-datetime value like
/// `2026-08-01T12:00:00`, which the handler rejects — passes through verbatim
/// rather than being formatted: prettifying it would describe a date the
/// proposal cannot actually set, and the model's malformed value is still
/// evidence of what it asked for.
String _dueDate(AppLocalizations messages, Object? raw) {
  if (raw == null) return '?';
  final text = raw.toString();
  if (!isValidDueDateWireValue(text)) return text;
  return DateFormat.yMMMd(messages.localeName).format(DateTime.parse(text));
}

/// A proposal's `YYYY-MM-DD` day with its weekday, so the day the user is
/// asked about cannot be mistaken for another.
String _proposedDay(AppLocalizations messages, Object? raw) {
  final day = raw is String ? DateTime.tryParse(raw) : null;
  return day == null
      ? '?'
      : DateFormat.MMMMEEEEd(messages.localeName).format(day);
}

String? _followUp(AppLocalizations messages, Map<String, dynamic> args) {
  final title = _string(args['title'], fallback: '?');
  final raw = args['relation'];
  final relation = raw is String ? DirectedRelation.fromWireName(raw) : null;
  if (relation == null) return messages.agentSummaryCreateFollowUp(title);
  return messages.agentSummaryCreateFollowUpRelated(
    title,
    localizedNewTaskRelationSentence(messages, relation),
  );
}

/// The relation clause of a *create follow-up* proposal, referring to the
/// task being created.
///
/// The follow-up does not exist yet, so [localizedRelationSentence] has no
/// title to name it — and no single word can be substituted into its
/// `{target}` slot either. That slot is a direct object in some templates and
/// a prepositional object in others, and languages with case decline the two
/// differently: Romanian needs the clitic `o` where `blochează ea` is
/// ungrammatical, German needs dative `ihr` after `von` where `sie` is
/// accusative. So these are their own whole sentences per catalog, with "the
/// new task" declined in place — never a fragment assembled in Dart.
String localizedNewTaskRelationSentence(
  AppLocalizations messages,
  DirectedRelation relation,
) => switch ((relation.type, relation.inverse)) {
  (EntryLinkType.blocks, false) => messages.linkSummaryNewTaskBlocksPrimary,
  (EntryLinkType.blocks, true) => messages.linkSummaryNewTaskBlocksInverse,
  (EntryLinkType.followsUp, false) =>
    messages.linkSummaryNewTaskFollowsUpPrimary,
  (EntryLinkType.followsUp, true) =>
    messages.linkSummaryNewTaskFollowsUpInverse,
  (EntryLinkType.duplicates, false) =>
    messages.linkSummaryNewTaskDuplicatesPrimary,
  (EntryLinkType.duplicates, true) =>
    messages.linkSummaryNewTaskDuplicatesInverse,
  (EntryLinkType.fixes, false) => messages.linkSummaryNewTaskFixesPrimary,
  (EntryLinkType.fixes, true) => messages.linkSummaryNewTaskFixesInverse,
  (EntryLinkType.supersedes, false) =>
    messages.linkSummaryNewTaskSupersedesPrimary,
  (EntryLinkType.supersedes, true) =>
    messages.linkSummaryNewTaskSupersedesInverse,
  // `basic` is symmetric; `rating` and `project` cannot reach a proposal.
  _ => messages.linkSummaryNewTaskBasic,
};

/// A task-relationship proposal, but **only** when a readable target title
/// travels in the args.
///
/// `task_agent_change_handlers.dart` canonicalizes these args down to
/// `relation` + `targetTaskId` on purpose, so formatting-only repeats of the
/// same link share a fingerprint. The resolved target *title* therefore lives
/// only in the persisted summary. Substituting the id would turn
/// `This task blocks "Ship the migration"` into `This task blocks "task-1"`,
/// so a missing title falls back to the persisted English instead: a readable
/// sentence in the wrong language beats an opaque id in the right one.
///
/// Widening the canonical args to carry the title is not a display-only
/// change — it would alter `ChangeItem.fingerprint` and so cross-wake dedup.
/// The proposal row instead looks the title up by id at render time
/// (`proposalTaskTitleProvider`) and passes it in its display args, so the
/// English fallback only shows until that lookup answers.
String? _link(AppLocalizations messages, Map<String, dynamic> args) {
  final raw = args['relation'];
  final relation = raw is String ? DirectedRelation.fromWireName(raw) : null;
  final target = args['targetTitle'];
  if (relation == null || target is! String || target.isEmpty) return null;
  return localizedRelationSentence(messages, relation, '"$target"');
}

/// A project proposal names its project by title. One queued without a title
/// (its lookup failed) has no readable subject, so it keeps its persisted
/// summary.
String? _project(AppLocalizations messages, Map<String, dynamic> args) {
  final title = args['projectTitle'];
  if (title is! String || title.trim().isEmpty) return null;
  return messages.agentSummarySetProject(title.trim());
}

/// A new project's proposal names the project it creates. One without a
/// title has no readable subject, so it keeps its persisted summary.
String? _createProject(AppLocalizations messages, Map<String, dynamic> args) {
  final title = args['title'];
  if (title is! String || title.trim().isEmpty) return null;
  return messages.agentSummaryCreateProject(title.trim());
}

/// A pull request proposal names its pull request by number and title. One
/// without a number has no readable subject, so it keeps its persisted
/// summary.
String? _pullRequest(AppLocalizations messages, Map<String, dynamic> args) {
  final number = args['number'];
  if (number is! int) return null;
  final title = args['title'];
  return messages.agentSummaryLinkPullRequest(
    '$number',
    title is String ? title.trim() : '',
  );
}

/// A proposed document version names the document: a new one by its
/// `newTitle`, a revised one by the `title` the proposal recorded.
String? _document(AppLocalizations messages, Map<String, dynamic> args) {
  final newTitle = args['newTitle'];
  if (newTitle is String && newTitle.trim().isNotEmpty) {
    return messages.agentSummaryCreateDocument(newTitle.trim());
  }
  final title = args['title'];
  if (title is! String || title.trim().isEmpty) return null;
  return messages.agentSummaryDocumentVersion(title.trim());
}

/// Presence and validity of `endTime` are separate facts, exactly as they are
/// in the apply path: an *absent* key means a running timer and renders as an
/// open range, while a *present but malformed* value renders as `?` — the
/// wake-time generator's own degradation. Collapsing the two would describe a
/// proposal the handler will reject as an invalid completed session as if it
/// were a running timer.
String _createTimeEntry(AppLocalizations messages, Map<String, dynamic> args) {
  final ends = _timeEntryEnds(messages, args);
  final start = ends.start ?? '?';
  final range = args.containsKey('endTime')
      ? _timeRangeBetween(
          messages,
          start,
          ends.end ?? '?',
          endNamesDay: ends.endNamesDay,
        )
      : messages.agentSummaryTimeRangeFrom(start);
  return messages.agentSummaryTimeEntry(range, _trimmed(args['summary']));
}

String _suggestEventTime(
  AppLocalizations messages,
  Map<String, dynamic> args,
) {
  final ends = _timeEntryEnds(messages, args);
  return messages.agentSummarySuggestEventTime(
    _timeRangeBetween(
      messages,
      ends.start ?? '?',
      ends.end ?? '?',
      endNamesDay: ends.endNamesDay,
    ),
  );
}

String _updateTimeEntry(AppLocalizations messages, Map<String, dynamic> args) {
  final ends = _timeEntryEnds(messages, args);
  final summary = _trimmed(args['summary']);

  final range = switch ((ends.start, ends.end)) {
    (final String s, final String e) => _timeRangeBetween(
      messages,
      s,
      e,
      endNamesDay: ends.endNamesDay,
    ),
    (final String s, null) => messages.agentSummaryTimeRangeFrom(s),
    (null, final String e) => messages.agentSummaryTimeRangeUntil(e),
    _ => null,
  };

  if (summary.isEmpty) {
    return range == null
        ? messages.agentSummaryUpdateTimeEntry
        : messages.agentSummaryUpdateTimeEntryRange(range);
  }
  return range == null
      ? messages.agentSummaryReviseTimeEntryText(summary)
      : messages.agentSummaryUpdateTimeEntryRangeText(range, summary);
}

/// A range between two stated ends: `09:00–12:30` tight when the end is a
/// bare time, and with a spaced dash when the end names its own day —
/// `Fri, Jul 10, 22:30 – Sat, Jul 11, 01:15` — where a tight one would read
/// `22:30–Sat` as the unit.
String _timeRangeBetween(
  AppLocalizations messages,
  String start,
  String end, {
  required bool endNamesDay,
}) => endNamesDay
    ? messages.agentSummaryTimeRangeAcrossDays(start, end)
    : messages.agentSummaryTimeRangeBetween(start, end);

String _recommendNextSteps(
  AppLocalizations messages,
  Map<String, dynamic> args,
) {
  final steps = args['steps'];
  if (steps is List && steps.isNotEmpty) {
    return messages.agentSummaryRecommendNextStepsCount(steps.length);
  }
  return messages.agentSummaryRecommendNextSteps;
}

String _suggestFollowUp(AppLocalizations messages, Map<String, dynamic> args) {
  final title = args['title'];
  return title is String && title.trim().isNotEmpty
      ? messages.agentSummaryFollowUpTask(title.trim())
      : messages.agentSummarySuggestFollowUpTask;
}

/// The sentence for a person suggestion, naming them as the strategy found
/// them when it queued the row.
String _suggestPerson(AppLocalizations messages, Map<String, dynamic> args) {
  final name = args[EventAgentPersonToolArgs.personName];
  return name is String && name.trim().isNotEmpty
      ? messages.agentSummarySuggestPerson(name.trim())
      : messages.agentSummarySuggestPersonUnnamed;
}

/// Both ends of a time-entry proposal, each with its day — see
/// [timeEntryRangeLabels] for when the end repeats the day and when it does
/// not.
///
/// An end is `null` only when its argument is absent — the caller then omits
/// that end of the range. An unparseable *present* value comes back verbatim
/// instead, exactly as the wake-time generator renders it: dropping it would
/// make two different proposals read identically, and the model's malformed
/// value is still evidence of what it asked for.
({String? start, String? end, bool endNamesDay}) _timeEntryEnds(
  AppLocalizations messages,
  Map<String, dynamic> args,
) => timeEntryRangeLabels(
  messages.localeName,
  startTime: args['startTime'],
  endTime: args['endTime'],
);

String _string(Object? value, {String fallback = ''}) =>
    value?.toString() ?? fallback;

String _trimmed(Object? value) => value is String ? value.trim() : '';

/// A goal revision proposal, rebuilt from its structured `changes` map —
/// the persisted humanSummary is English whatever the locale.
String? _goalRevision(AppLocalizations messages, Map<String, dynamic> args) {
  final changes = args['changes'];
  if (changes is! Map) return null;
  // The metric identifier scopes the fields it actually BINDS: target
  // and window resolve through it by contract; cadence resolves through
  // it only when no quantitative field claimed it (a combined proposal's
  // cadence binds to the goal's habit leaf instead).
  final metricRaw = changes['metric'];
  final metric = metricRaw is String && metricRaw.trim().isNotEmpty
      ? metricRaw.trim()
      : null;
  final quantitativeChange =
      changes['targetValue'] != null || changes['period'] != null;
  String scoped(String part, {required bool binds}) => metric != null && binds
      ? '$part (${messages.agentSummaryGoalRevisionScope(metric)})'
      : part;
  final parts = <String>[
    if (changes['targetValue'] != null)
      scoped(
        messages.agentSummaryGoalRevisionTarget(
          _localizedTarget(messages, changes['targetValue']),
        ),
        binds: true,
      ),
    if (changes['period'] != null)
      scoped(
        messages.agentSummaryGoalRevisionPeriod(
          _localizedWindow(messages, '${changes['period']}'),
        ),
        binds: true,
      ),
    if (changes['cadence'] != null)
      scoped(
        messages.agentSummaryGoalRevisionCadence(
          _localizedCadence(changes['cadence']),
        ),
        binds: !quantitativeChange,
      ),
  ];
  if (parts.isEmpty) return null;
  final summary = parts.join(' · ');
  // The agent's WHY is the heart of the approval decision. Rationale is
  // model-authored content (generated, not localized — the banner-copy
  // rule); only the sentence structure around it is ours.
  final rationale = args['rationale'];
  return rationale is String && rationale.trim().isNotEmpty
      ? '$summary — ${rationale.trim()}'
      : summary;
}

/// Numeric targets follow the reader's decimal/grouping conventions
/// ("7,5" in German); a malformed value passes through verbatim.
String _localizedTarget(AppLocalizations messages, Object? value) {
  final number = value is num ? value : num.tryParse('$value');
  if (number == null) return '$value';
  // Lossless: the gate must never describe a different target than the
  // one approval persists. Fraction digits follow the value's own
  // shortest representation; exponent-notation extremes fall back to
  // that representation verbatim rather than rounding to 0.
  final plain = number.toString();
  if (plain.contains('e') || plain.contains('E')) return plain;
  final fractionDigits = plain.contains('.') ? plain.split('.').last.length : 0;
  final format = NumberFormat.decimalPattern(messages.localeName)
    ..maximumFractionDigits = fractionDigits;
  return format.format(number);
}

/// The model's window phrase ("rolling 14 days") re-rendered in the
/// reader's language; an unparseable phrase passes through verbatim —
/// still better than hiding the proposal.
String _localizedWindow(AppLocalizations messages, String phrase) =>
    switch (parseGoalWindowPhrase(phrase)) {
      GoalWindowDay() => messages.goalWindowSingleDay,
      GoalWindowRollingDays(:final count) => messages.goalWindowRollingDays(
        count,
      ),
      GoalWindowCalendarWeek() => messages.goalWindowCalendarWeek,
      GoalWindowCalendarMonth() => messages.goalWindowCalendarMonth,
      null => phrase,
    };

/// "4 times per week" → "4"; digits are locale-neutral, the surrounding
/// sentence carries the language.
String _localizedCadence(Object? cadence) =>
    parseGoalCadenceCount(cadence)?.toString() ?? '$cadence';
