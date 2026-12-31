import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/query/query_chat_store.dart';
import 'package:lotti/features/agents/query/query_source_access.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/state/task_document_source_provider.dart';
import 'package:lotti/features/agents/time_entry_datetime.dart';
import 'package:lotti/features/agents/tools/agent_tool_executor.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/tools/change_effect.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/document_proposal_card.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/proposal_row_widgets_part.dart';
import 'package:lotti/features/agents/ui/localized_change_summary.dart';
import 'package:lotti/features/agents/ui/query/document_chat_slots.dart';
import 'package:lotti/features/agents/workflow/proposed_document_handler.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/labels/state/labels_list_controller.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/utils/device_datetime.dart';
import 'package:material_ui/material_ui.dart';

/// A chat-owned proposal stays inert until the user decides. With more than
/// one change, each row takes its own confirm/reject and the set-level
/// buttons resolve whatever is still pending. Completed items remain visible
/// and are never repeated when retrying a set.
///
/// A document version is the exception (ADR 0167): the chat writes it as
/// soon as the answer is saved, so its row normally arrives applied. While
/// that write runs ([applying]) the buttons wait; one that failed stays
/// pending and is applied from here like any other change.
///
/// A proposed document shows its review card instead of a row: only that
/// card's Generate writes it, never a set-level Accept (ADR 0190).
class QueryActionReview extends ConsumerStatefulWidget {
  const new({
    required this.chatKey,
    required this.chatId,
    required this.answer,
    this.approved,
    this.access,
    this.canApply = true,
    this.applying = false,
    this.isLatest = false,
    super.key,
  });

  final QueryChatKey chatKey;
  final String chatId;
  final QueryChatAnswer answer;
  final bool? approved;
  final QueryAccessSnapshot? access;
  final bool canApply;

  /// The chat is still writing this answer's document versions.
  final bool applying;

  /// Whether this is the last thing the chat said.
  final bool isLatest;

  /// What heads an answer holding [actions] in the chat, in place of the
  /// model's own text: "Proposed changes" — or nothing when every one is a
  /// document, whose row says itself what was done.
  static String heading(AppLocalizations messages, List<ChangeItem> actions) =>
      actions.every(
        (item) =>
            item.toolName == TaskAgentToolNames.writeDocumentVersion ||
            item.toolName == TaskAgentToolNames.proposeDocument,
      )
      ? ''
      : messages.queryActionsReview;

  @override
  ConsumerState<QueryActionReview> createState() => _QueryActionReviewState();
}

class _QueryActionReviewState extends ConsumerState<QueryActionReview> {
  bool _busy = false;
  bool _failed = false;
  bool? _decision;

  Future<void> _resolve(bool approved) => _run(() async {
    final results = await ref
        .read(queryChatActionServiceProvider)
        .resolve(
          agentId: widget.chatKey.agentId,
          chatId: widget.chatId,
          questionId: widget.answer.questionId,
          approved: approved,
        );
    if (mounted) _decision = approved;
    return results.any((r) => !r.success);
  });

  Future<void> _resolveItem(int index, {required bool approved}) =>
      _run(() async {
        final result = await ref
            .read(queryChatActionServiceProvider)
            .resolveItem(
              agentId: widget.chatKey.agentId,
              chatId: widget.chatId,
              questionId: widget.answer.questionId,
              itemIndex: index,
              approved: approved,
            );
        return result != null && !result.success;
      });

  /// The review card of the proposed document at [index], decided as its
  /// own item through the chat's confirmation, with what the user chose.
  ///
  /// One writing call runs per proposal at a time, in this app
  /// ([proposedDocumentsWritingProvider]). Before Generate the attempt is
  /// recorded on this device; a first Generate clears it once its call
  /// settles without a saved draft. An app dying in the call leaves it, and
  /// the item claimed: the card then comes back ([interrupted]) to store the
  /// saved draft without a new call, or to warn that a call may already have
  /// run — it never starts one itself — and stays until it is written or
  /// dismissed.
  Widget _proposalCard(
    ChangeItem item,
    int index, {
    required bool interrupted,
  }) {
    final service = ref.read(queryChatActionServiceProvider);
    final drafts = ref.read(proposedDocumentDraftsProvider);
    final writing = ref.read(proposedDocumentsWritingProvider.notifier);
    final taskId = widget.chatKey.scope.id;
    final effectKey = item.effectKeyIn(
      QueryChatStore.actionSetId(widget.answer.questionId),
      index,
    );
    void refresh() {
      if (!mounted) return;
      ref
        ..invalidate(
          queryActionChangeSetProvider((
            agentId: widget.chatKey.agentId,
            questionId: widget.answer.questionId,
          )),
        )
        ..invalidate(proposedDocumentRecoveryProvider(effectKey));
    }

    Future<ToolExecutionResult> generate(Map<String, dynamic>? choices) =>
        _proposal(index, () async {
          if (!writing.begin(effectKey)) {
            return const ToolExecutionResult(success: false, output: 'busy');
          }
          // Released however the rest ends, a failing settings store
          // included, so a later Generate is never refused as busy.
          try {
            if (await drafts.read(effectKey) == null) {
              await drafts.markOutcomeUnknown(effectKey);
            }
            try {
              if (interrupted) {
                // Claimed already: this finishes the write itself.
                return await applyProposedDocument(
                  source: ref.read(taskDocumentSourceProvider),
                  generator: ref.read(taskDocumentGeneratorProvider),
                  drafts: drafts,
                  journalDb: ref.read(journalDbProvider),
                  taskId: taskId,
                  args: choices == null
                      ? item.args
                      : AgentToolRegistry.withChoices(
                          item.toolName,
                          item.args,
                          choices,
                        ),
                  effect: ChangeEffect(key: effectKey),
                );
              }
              return await service.resolveItem(
                    agentId: widget.chatKey.agentId,
                    chatId: widget.chatId,
                    questionId: widget.answer.questionId,
                    itemIndex: index,
                    approved: true,
                    choices: choices,
                  ) ??
                  const ToolExecutionResult(success: false, output: 'busy');
            } finally {
              // A first Generate that settled with no draft saved has nothing
              // left to finish: a failure restored its item to pending. A
              // recovered one keeps its record until it is written.
              if (!interrupted && await drafts.read(effectKey) == null) {
                await drafts.clear(effectKey);
              }
            }
          } finally {
            writing.end(effectKey);
            refresh();
          }
        });

    final tokens = context.designTokens;
    final card = DocumentProposalCard.decidedBy(
      key: ValueKey('chat-proposal-${widget.answer.questionId}-$index'),
      item: item,
      taskId: taskId,
      effectKey: effectKey,
      onGenerate: (_, choices) async => _proposingElsewhere(index)
          ? const ToolExecutionResult(success: false, output: 'busy')
          : generate(choices),
      onDismiss: (_) async {
        if (_proposingElsewhere(index)) return false;
        return _proposal(index, () async {
          if (interrupted) {
            // Its item stays claimed; the device records the dismissal.
            await drafts.dismiss(effectKey);
          } else {
            await service.resolveItem(
              agentId: widget.chatKey.agentId,
              chatId: widget.chatId,
              questionId: widget.answer.questionId,
              itemIndex: index,
              approved: false,
            );
          }
          refresh();
          return true;
        });
      },
    );
    return Container(
      padding: EdgeInsets.all(tokens.spacing.step4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(tokens.radii.m),
        border: Border.all(color: tokens.colors.decorative.level01),
      ),
      child: card,
    );
  }

  /// The document that [item] wrote or changed, for the documents feature to
  /// show; null while it has not, or when it was dismissed.
  Widget? _written(ChangeItem item, int index) =>
      (item.toolName == TaskAgentToolNames.writeDocumentVersion ||
              item.toolName == TaskAgentToolNames.proposeDocument) &&
          item.status == ChangeItemStatus.confirmed &&
          _recovery(item, index) != ProposedDocumentRecovery.dismissed
      ? ref
            .watch(documentChatSlotsProvider)
            ?.written(
              taskId: widget.chatKey.scope.id,
              item: item,
              effectKey: item.effectKeyIn(
                QueryChatStore.actionSetId(widget.answer.questionId),
                index,
              ),
              isLatest: widget.isLatest,
            )
      : null;

  /// What the claimed proposed document at [index] still needs here.
  ProposedDocumentRecovery _recovery(ChangeItem item, int index) =>
      item.toolName == TaskAgentToolNames.proposeDocument &&
          item.status == ChangeItemStatus.confirmed
      ? ref
                .watch(
                  proposedDocumentRecoveryProvider(
                    item.effectKeyIn(
                      QueryChatStore.actionSetId(widget.answer.questionId),
                      index,
                    ),
                  ),
                )
                .value ??
            ProposedDocumentRecovery.none
      : ProposedDocumentRecovery.none;

  /// Proposals whose Generate or Dismiss is running. Each keeps its card
  /// until it settles, though its item is claimed at once, and the rest of
  /// the review waits for it.
  final Set<int> _proposing = {};

  /// Whether a decision other than the proposal at [index] is running.
  bool _proposingElsewhere(int index) =>
      _busy || _proposing.any((other) => other != index);

  Future<T> _proposal<T>(int index, Future<T> Function() work) async {
    setState(() => _proposing.add(index));
    try {
      return await work();
    } finally {
      if (mounted) setState(() => _proposing.remove(index));
    }
  }

  /// Runs one decision, reporting whether anything failed to apply, then
  /// refreshes the persisted set.
  Future<void> _run(Future<bool> Function() decide) async {
    if (_busy || _proposing.isNotEmpty) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      final failed = await decide();
      if (!mounted) return;
      setState(() => _failed = failed);
      ref.invalidate(
        queryActionChangeSetProvider((
          agentId: widget.chatKey.agentId,
          questionId: widget.answer.questionId,
        )),
      );
    } catch (_) {
      // Provider/handler errors may contain source text: show only app copy.
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Rebuild from executable values and live target names, never a model's
  /// description of an ID-only change. Dates are explicit, including overnight
  /// sessions; follow-up task options and simultaneous checklist edits stay visible.
  List<String> _descriptions(BuildContext context, ChangeItem item) {
    final messages = context.messages;
    final args = item.args;
    final target = widget.access?.entries[args['targetTaskId']];
    final checklist = widget.access?.entries[args['id']];
    final labelName = item.toolName == TaskAgentToolNames.assignTaskLabel
        ? ref
              .watch(labelsStreamProvider)
              .value
              ?.where(
                (label) =>
                    label.id == args['id'] &&
                    label.deletedAt == null &&
                    (label.private != true ||
                        widget.access?.showPrivate == true),
              )
              .firstOrNull
              ?.name
        : null;
    final display = <String, dynamic>{
      ...args,
      if (item.toolName == TaskAgentToolNames.assignTaskLabel)
        'labelName': labelName ?? args['id'],
      if (target is Task) 'targetTitle': target.data.title,
      if (checklist is ChecklistItem && !args.containsKey('title'))
        'title': checklist.data.title,
    };
    final lines = <String>[
      localizedChangeSummary(messages, item.toolName, display) ??
          item.humanSummary,
      // A document version carries the agent's line on what it changes.
      if (item.toolName == TaskAgentToolNames.writeDocumentVersion)
        if (args['changeSummary'] case final String summary
            when summary.trim().isNotEmpty)
          summary.trim(),
    ];
    if (item.toolName == TaskAgentToolNames.updateChecklistItem) {
      final title = display['title'];
      if (title is String) {
        lines.clear();
        if (args.containsKey('title')) {
          lines.add(messages.agentSummaryUpdateItem(title));
        }
        if (args['isChecked'] case final bool checked) {
          lines.add(
            checked
                ? messages.agentSummaryCheckItem(title)
                : messages.agentSummaryUncheckItem(title),
          );
        }
        if (args['isArchived'] case final bool archived) {
          lines.add(
            archived
                ? messages.agentSummaryArchiveItem(title)
                : messages.agentSummaryRestoreItem(title),
          );
        }
      }
    }
    final timeTarget = widget.access?.entries[args['entryId']];
    if (item.toolName == TaskAgentToolNames.updateTimeEntry &&
        timeTarget is JournalEntry) {
      String format(DateTime at) => deviceTimestampLabel(context, at);
      lines.insert(
        0,
        messages.queryActionsTarget(
          messages.agentSummaryTimeRangeBetween(
            format(timeTarget.meta.dateFrom),
            format(timeTarget.meta.dateTo),
          ),
        ),
      );
    }
    final dates = <String>[];
    for (final key in ['startTime', 'endTime']) {
      if (args[key] case final String raw) {
        final date = parseTimeEntryLocalDateTime(raw);
        if (date != null) {
          dates.add(DateFormat.yMMMd(messages.localeName).format(date));
        }
      }
    }
    if (dates.isNotEmpty) lines.add(dates.toSet().join(' – '));
    if (item.toolName == TaskAgentToolNames.createFollowUpTask) {
      if (args['description'] case final String description) {
        lines.add(description);
      }
      for (final (key, tool) in [
        ('dueDate', TaskAgentToolNames.updateTaskDueDate),
        ('priority', TaskAgentToolNames.updateTaskPriority),
      ]) {
        if (args.containsKey(key)) {
          lines.add(localizedChangeSummary(messages, tool, args)!);
        }
      }
    }
    if (item.toolName == TaskAgentToolNames.migrateChecklistItem &&
        target is Task) {
      lines.add(messages.queryActionsTarget(target.data.title));
    }
    return lines;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final decision = widget.approved ?? _decision;
    // Watched before any verdict too: a per-item decision opens the set.
    final saved = ref.watch(
      queryActionChangeSetProvider((
        agentId: widget.chatKey.agentId,
        questionId: widget.answer.questionId,
      )),
    );
    final items = saved.value?.items ?? widget.answer.proposedActions;
    final completed =
        saved.value != null &&
        items.every((item) => item.status != ChangeItemStatus.pending);
    final loading = decision == true && saved.value == null && !saved.hasError;
    final perItem = items.length > 1 && decision != false && widget.canApply;
    bool proposal(ChangeItem item) =>
        item.toolName == TaskAgentToolNames.proposeDocument;
    // Set-level buttons only while they can act: once the only pending
    // changes are status changes or proposed documents, each row's own
    // buttons, or its card, decide them.
    final setLevel =
        (items.length == 1 && !proposal(items.single)) ||
        items.any(
          (item) =>
              item.status == ChangeItemStatus.pending &&
              !AgentToolRegistry.individualConfirmTools.contains(
                item.toolName,
              ),
        );
    final busy = _busy || widget.applying || _proposing.isNotEmpty;
    return Padding(
      padding: EdgeInsets.only(
        // Unheaded, it starts the bubble itself.
        top: QueryActionReview.heading(messages, items).isEmpty
            ? 0
            : tokens.spacing.step3,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (index, item) in items.indexed)
            if (proposal(item) &&
                decision != false &&
                widget.canApply &&
                (item.status == ChangeItemStatus.pending ||
                    _proposing.contains(index) ||
                    _recovery(item, index) ==
                        ProposedDocumentRecovery.interrupted))
              Padding(
                padding: EdgeInsets.only(top: tokens.spacing.step3),
                child: _proposalCard(
                  item,
                  index,
                  interrupted:
                      item.status == ChangeItemStatus.confirmed &&
                      !_proposing.contains(index),
                ),
              )
            else if (_written(item, index) case final written?)
              Padding(
                padding: EdgeInsets.only(top: tokens.spacing.step3),
                child: written,
              )
            else
              Padding(
                padding: EdgeInsets.only(top: tokens.spacing.step3),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SelectableText(
                            _descriptions(context, item).join('\n'),
                            style: tokens.typography.styles.body.bodySmall,
                          ),
                          if (!_busy && item.status != ChangeItemStatus.pending)
                            Text(
                              item.status == ChangeItemStatus.confirmed &&
                                      _recovery(item, index) !=
                                          ProposedDocumentRecovery.dismissed
                                  ? messages.changeSetItemConfirmed
                                  : messages.changeSetItemRejected,
                              style: tokens.typography.styles.others.caption,
                            ),
                        ],
                      ),
                    ),
                    if (perItem &&
                        item.status == ChangeItemStatus.pending &&
                        !proposal(item))
                      RowActions(
                        busy: false,
                        enabled: !busy,
                        onReject: () => _resolveItem(index, approved: false),
                        onConfirm: () => _resolveItem(index, approved: true),
                      ),
                  ],
                ),
              ),
          SizedBox(height: tokens.spacing.step3),
          if (decision == false)
            Text(
              messages.aiCardProposalDismissed,
              style: tokens.typography.styles.others.caption,
            )
          else if (!completed) ...[
            // Shown even without the set-level buttons: a failed confirm on a
            // status change's own row must still say why it is still open.
            if (_failed || saved.hasError)
              Padding(
                padding: EdgeInsets.only(bottom: tokens.spacing.step2),
                child: Text(
                  messages.queryActionsIncomplete,
                  style: tokens.typography.styles.others.caption,
                ),
              ),
            if (setLevel)
              Wrap(
                spacing: tokens.spacing.step2,
                runSpacing: tokens.spacing.step2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  // Quiet Dismiss first, the way forward last: the order of
                  // the card's ✕/✓.
                  if (decision == null)
                    DesignSystemButton(
                      label: items.length > 1
                          ? messages.queryActionsDismissAll
                          : messages.queryActionsDismiss,
                      // Neutral: teal marks only the way forward.
                      variant: DesignSystemButtonVariant.quiet,
                      onPressed: busy || !widget.canApply
                          ? null
                          : () => _resolve(false),
                    ),
                  DesignSystemButton(
                    label: decision == true
                        ? messages.projectNextStepRetry
                        : items.length > 1
                        ? messages.queryActionsAcceptAll
                        : messages.queryActionsAccept,
                    isLoading: busy || loading,
                    onPressed: widget.canApply ? () => _resolve(true) : null,
                  ),
                ],
              ),
          ],
        ],
      ),
    );
  }
}
