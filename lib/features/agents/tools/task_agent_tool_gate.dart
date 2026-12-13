import 'package:lotti/features/agents/tools/agent_tool_registry.dart';

/// Facts about a wake that decide which tools can legitimately be called.
///
/// Each field answers one question the app can settle on its own, without
/// spending an inference turn asking the model what it intends to do.
class TaskAgentWakeFacts {
  /// Every fact defaults to permissive.
  ///
  /// Deliberate: a caller that has not been taught to compute a fact gets the
  /// tool, so adding a gate can never silently remove a capability from a wake
  /// that was not updated. A gate has to be asked for.
  const new({
    this.hasChecklistItems = true,
    this.hasTimeRecords = true,
    this.hasLabelDefinitions = true,
    this.hasOpenProposals = true,
    this.hasActiveAttentionClaims = true,
    this.hasNewerContentThanReport = true,
    this.hasCategoryProjects = true,
    this.hasPullRequestRepository = true,
    this.hasLinkedPullRequests = true,
    this.hasRelatedTaskSearch = true,
    this.hasLinkedTasks = true,
    this.hasDocumentSource = true,
    this.hasDocuments = true,
    this.hasFoldedHistory = true,
  });

  /// Every fact permissive: the tool list is exactly today's.
  ///
  /// The migration default, so gating is opt-in and a caller that has not been
  /// taught the facts yet cannot silently lose a capability.
  static const permissive = TaskAgentWakeFacts();

  /// The task has at least one checklist item to update.
  final bool hasChecklistItems;

  /// The task has time records — its running timer included — so an existing
  /// entry could be edited.
  ///
  /// A timer belonging to another task does not count: it is exposed to the
  /// prompt only as an opaque tracked range, so there is no id for the agent
  /// to update and offering the tool would invite it to invent one.
  final bool hasTimeRecords;

  /// Label definitions exist that could be assigned.
  final bool hasLabelDefinitions;

  /// The proposal ledger holds proposals still awaiting the user.
  final bool hasOpenProposals;

  /// This agent holds an active attention claim on the task.
  final bool hasActiveAttentionClaims;

  /// Something in the task or its linked entries is newer than the last report.
  ///
  /// A weak signal on purpose, and the reason `update_report` is *not* gated on
  /// "nothing worth reporting". A note that arrives saying nothing new is still
  /// newer than the report, and whether its content matters is a judgement the
  /// timestamps cannot make. This only withholds `update_report` when literally
  /// nothing has arrived since it was written.
  final bool hasNewerContentThanReport;

  /// The task's category has at least one project the task could belong to.
  ///
  /// Gates `get_category_projects` and `set_task_project`: with no project to
  /// read there is none to propose, and offering `set_task_project` would
  /// invite an invented id. `create_task_project` is not gated by it — a
  /// category with no projects is where a project the user names is most
  /// likely missing.
  final bool hasCategoryProjects;

  /// The task's pull requests can be listed: its category names a GitHub
  /// repository and this device holds a token.
  ///
  /// Gates both pull request tools: without a repository to read there is no
  /// pull request to propose, and `link_pull_request` would invite an
  /// invented number.
  final bool hasPullRequestRepository;

  /// The task links a pull request, and this device can read it again. Gates
  /// `refresh_pull_requests`.
  ///
  /// Merged ones count too: the wake's own refresh may have timed out and
  /// shown one as not refreshed, then finished in the background and stored
  /// it as merged before this fact was read. The tool is how that wake gets a
  /// current read; a merged one costs no GitHub call there.
  final bool hasLinkedPullRequests;

  /// Search by meaning can run on this device: the embedding pipeline is up
  /// and switched on.
  ///
  /// Gates `find_related_tasks`: without a search there is nothing to find.
  /// With [hasLinkedTasks] it also gates the drill-down tools, which read a
  /// task the wake has shown — a found one or a linked one.
  final bool hasRelatedTaskSearch;

  /// The wake's Linked Tasks section lists at least one task.
  ///
  /// With [hasRelatedTaskSearch], gates `get_task_tldr` and
  /// `get_task_report`: with neither a linked task nor a search there is no
  /// task they may read, and offering them would invite a guessed id.
  final bool hasLinkedTasks;

  /// The documents feature is wired (`TaskDocumentSource`). Gates every
  /// document tool: without it no document can be read, written or proposed.
  final bool hasDocumentSource;

  /// The task holds at least one document. Gates `read_document` and
  /// `write_document_version`, which have no id to name otherwise; a first
  /// document can only be proposed.
  final bool hasDocuments;

  /// A summary checkpoint has folded part of the agent's log, so there is
  /// history this wake does not show verbatim. Gates `search_memory`: until
  /// a fold the whole log is in the prompt, and a search could only return
  /// what the agent is already reading.
  final bool hasFoldedHistory;
}

/// The tools a wake with these [facts] may be offered.
///
/// The default is to offer a tool; a gate removes one only when the fact that
/// makes it usable is absent. Two motivations, and the second matters more:
///
/// * **Payload.** Every wake currently advertises the full registry regardless
///   of relevance, and the lean-payload probe showed Qwen3.6 27B climbing from
///   10/14 to 13/14 purely as the prompt shrank.
/// * **Hallucination surface.** A tool that cannot succeed is an invitation to
///   invent its arguments. `update_time_entry` with no time entry has no real
///   id to pass, and `resolve_attention_request` with no claim has no real
///   claim to resolve — so the model supplies one.
///
/// Tools with no precondition — `set_task_title`, `update_task_estimate`,
/// `update_task_due_date`, `update_task_priority`, `set_task_status`,
/// `set_task_language`, `add_multiple_checklist_items`, `create_follow_up_task`,
/// `link_task`, `create_task_project`, `record_observations`,
/// `request_attention`, `flag_unmet_request` — are always offered.
/// `migrate_checklist_items` is deliberately among them: it is only meaningful
/// after `create_follow_up_task`, but that happens mid-wake and the tool list is
/// fixed for the turn.
Set<String> visibleTaskAgentToolNames(TaskAgentWakeFacts facts) {
  final hidden = <String>{
    if (!facts.hasChecklistItems) TaskAgentToolNames.updateChecklistItems,
    if (!facts.hasTimeRecords) TaskAgentToolNames.updateTimeEntry,
    if (!facts.hasLabelDefinitions) TaskAgentToolNames.assignTaskLabels,
    if (!facts.hasOpenProposals) TaskAgentToolNames.retractSuggestions,
    if (!facts.hasActiveAttentionClaims)
      TaskAgentToolNames.resolveAttentionRequest,
    if (!facts.hasNewerContentThanReport) TaskAgentToolNames.updateReport,
    if (!facts.hasCategoryProjects) ...{
      TaskAgentToolNames.getCategoryProjects,
      TaskAgentToolNames.setTaskProject,
    },
    if (!facts.hasPullRequestRepository) ...{
      TaskAgentToolNames.getUnlinkedPullRequests,
      TaskAgentToolNames.linkPullRequest,
    },
    if (!facts.hasLinkedPullRequests) TaskAgentToolNames.refreshPullRequests,
    if (!facts.hasDocumentSource) ...{
      TaskAgentToolNames.readDocument,
      TaskAgentToolNames.writeDocumentVersion,
      TaskAgentToolNames.proposeDocument,
    },
    // Nothing to read or revise; a first document is proposed (ADR 0189).
    if (!facts.hasDocuments) ...{
      TaskAgentToolNames.readDocument,
      TaskAgentToolNames.writeDocumentVersion,
    },
    if (!facts.hasRelatedTaskSearch) TaskAgentToolNames.findRelatedTasks,
    if (!facts.hasFoldedHistory) TaskAgentToolNames.searchMemory,
    if (!facts.hasRelatedTaskSearch && !facts.hasLinkedTasks) ...{
      TaskAgentToolNames.getTaskTldr,
      TaskAgentToolNames.getTaskReport,
    },
  };

  return {
    for (final definition in AgentToolRegistry.taskAgentTools)
      if (!hidden.contains(definition.name)) definition.name,
  };
}
