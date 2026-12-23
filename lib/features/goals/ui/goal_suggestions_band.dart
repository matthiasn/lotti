import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/state/unified_suggestion_providers.dart';
import 'package:lotti/features/agents/tools/agent_tool_executor.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/proposal_row_part.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/proposals_section_part.dart';
import 'package:lotti/features/design_system/components/motion/size_fade_collapse.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_habit_matching.dart';
import 'package:lotti/features/goals/model/goal_habit_proposal.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_habit_proposal_providers.dart';
import 'package:lotti/features/goals/ui/goal_habit_proposal_details.dart';
import 'package:lotti/features/goals/ui/goal_habit_sheet.dart';
import 'package:lotti/features/goals/workflow/goal_agent_contract.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:material_ui/material_ui.dart';

/// What the coach proposes — a habit check-off for a day the user named (ADR
/// 0201), a next step, a revision — inside its card, in the task card's
/// grammar: `ProposalsSection` with a `ProposalRow` per pending item. Swipe
/// or tap ✓ to confirm, ✕ to dismiss, *Confirm all* when there are several,
/// and, while the read is expanded, the history of what was decided.
///
/// Rows confirm and dismiss through the goal confirmation service, which
/// applies them with `GoalToolDispatcher`. Each row runs its own resolve
/// beat, toasts and refresh, as on a task, and stays mounted until its exit
/// ends, however soon the ledger drops it.
class GoalSuggestionsBand extends ConsumerStatefulWidget {
  const new({
    required this.agentId,
    this.showHistory = false,
    super.key,
  });

  final String agentId;

  /// Whether the resolved history shows: with the full read, as the task
  /// card shows it only with the full report.
  final bool showHistory;

  @override
  ConsumerState<GoalSuggestionsBand> createState() =>
      _GoalSuggestionsBandState();
}

class _GoalSuggestionsBandState extends ConsumerState<GoalSuggestionsBand> {
  final _resolving = <String, PendingSuggestion>{};
  final _removed = <String>{};
  final _confirmed = <String>{};

  /// What the user chose on a habit's sheet, by row, until it is confirmed.
  final _choices = <String, GoalHabitProposal>{};
  bool _sectionVisible = false;
  bool _confirmAllBusy = false;
  bool _historyOpen = false;

  static String _key(PendingSuggestion row) =>
      '${row.changeSet.id}:${row.itemIndex}';

  void _start(PendingSuggestion row) {
    setState(() => _resolving[_key(row)] = row);
  }

  void _end(PendingSuggestion row, {required bool removed}) {
    if (!mounted) return;
    setState(() {
      _resolving.remove(_key(row));
      if (removed) _removed.add(_key(row));
    });
  }

  Future<ToolExecutionResult> _confirm(PendingSuggestion row) => ref
      .read(goalChangeSetConfirmationServiceProvider)
      .confirmItem(
        row.changeSet,
        row.itemIndex,
        choices: _choices[_key(row)]?.toChoices(),
      );

  static GoalHabitProposal? _habitOf(PendingSuggestion row) =>
      row.item.toolName == GoalAgentToolNames.proposeGoalHabit
      ? GoalHabitProposal.fromArgs(row.item.args)
      : null;

  /// Whether [row] is a habit much like one the user has, so only they can
  /// say whether it is that one. Compared on the device.
  Future<bool> _needsChoice(PendingSuggestion row) async {
    final habit = _habitOf(row);
    if (habit == null ||
        habit.habitId != null ||
        _choices.containsKey(_key(row))) {
      return false;
    }
    return goalHabitNeedsChoice(
      await ref.read(goalHabitMatchesProvider(goalHabitQuestion(habit)).future),
    );
  }

  /// Opens the habit's sheet; true once the user is done with it, with what
  /// they left kept for the confirmation.
  Future<bool> _review(PendingSuggestion row, GoalHabitProposal habit) async {
    var saved = false;
    await showGoalHabitSheet(
      context,
      habit: habit,
      saveLabel: context.messages.goalHabitAdd,
      onSave: (left) {
        saved = true;
        _choices[_key(row)] = left;
      },
    );
    return saved;
  }

  /// Confirms every open row in turn, but a habit that needs a choice, which
  /// stays for the user. Each confirmed row is pulsed so it runs
  /// its own exit, and the sweep reads top to bottom.
  Future<void> _confirmAll(List<PendingSuggestion> open) async {
    if (_confirmAllBusy || open.isEmpty) return;
    setState(() => _confirmAllBusy = true);
    final rows = <PendingSuggestion>[];
    for (final row in open) {
      if (!await _needsChoice(row)) rows.add(row);
    }
    if (!mounted) return;
    setState(() {
      for (final row in rows) {
        _resolving[_key(row)] = row;
      }
    });
    final notifier = ref.read(updateNotificationsProvider);
    final logger = ref.read(domainLoggerProvider);
    var failed = false;
    try {
      for (final row in rows) {
        final result = await _confirm(row);
        if (!mounted) return;
        failed = failed || !result.success;
        setState(() {
          if (result.success) {
            _confirmed.add(_key(row));
          } else {
            _resolving.remove(_key(row));
          }
        });
      }
      // A write that failed answers so without throwing: say it, as the
      // row's own ✓ does. The row stays for another try.
      if (failed) {
        context.showToast(
          tone: DesignSystemToastTone.error,
          title: context.messages.changeSetConfirmError,
        );
      }
    } catch (error, stackTrace) {
      // The service catches a failing dispatch itself; this is a store write
      // around it that threw. The rows it did not reach are released below.
      logger.error(
        LogDomain.agentWorkflow,
        error,
        stackTrace: stackTrace,
        subDomain: 'GoalSuggestionsBand',
        message: 'confirmAll failed',
      );
      if (mounted) {
        context.showToast(
          tone: DesignSystemToastTone.error,
          title: context.messages.changeSetConfirmError,
        );
      }
    } finally {
      notifier.notify({widget.agentId});
      if (mounted) {
        setState(() {
          _resolving.removeWhere((key, _) => !_confirmed.contains(key));
          _confirmAllBusy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final list =
        ref.watch(selfTargetedSuggestionListProvider(widget.agentId)).value ??
        const UnifiedSuggestionList.empty();
    final current = list.open;
    // Once the ledger acknowledges a removal, forget the local tombstone, so
    // a peer reopening the same item is not kept hidden here.
    final currentKeys = current.map(_key).toSet();
    _removed.removeWhere((key) => !currentKeys.contains(key));
    _confirmed.removeWhere(
      (key) => !currentKeys.contains(key) && !_resolving.containsKey(key),
    );
    final byKey = {
      for (final row in current)
        if (!_removed.contains(_key(row))) _key(row): row,
      ..._resolving,
    };
    final rows = byKey.values.toList();
    if (rows.isNotEmpty) _sectionVisible = true;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_sectionVisible)
          SizeFadeCollapse(
            onCollapsed: () {
              if (mounted) setState(() => _sectionVisible = false);
            },
            collapsed: rows.isEmpty,
            duration: ProposalMotion.collapse,
            child: ProposalsSection(
              open: rows,
              pendingCount: current.length,
              confirmAllBusy: _confirmAllBusy,
              onConfirmAll:
                  current.length > 1 && _resolving.isEmpty && !_confirmAllBusy
                  ? () => _confirmAll(current)
                  : null,
              confirmAllPulse: 0,
              rowBuilder: (row, index) => ProposalRow(
                key: ValueKey('goal-proposal-${_key(row)}'),
                suggestion: row,
                isFirst: index == 0,
                cascadeIndex: index,
                confirmAllPulse: _confirmed.contains(_key(row)) ? 1 : 0,
                pendingCount: current.length,
                settling:
                    _confirmAllBusy ||
                    (_resolving.isNotEmpty &&
                        !_resolving.containsKey(_key(row))),
                onResolveStart: _start,
                onResolveEnd: _end,
                beforeConfirm: switch (_habitOf(row)) {
                  null => null,
                  final habit =>
                    () async =>
                        !await _needsChoice(row) || await _review(row, habit),
                },
                onConfirm: () => _confirm(row),
                details: switch (_habitOf(row)) {
                  null => null,
                  final habit => GoalHabitProposalDetails(
                    habit: habit,
                    onReview: _confirmAllBusy || _resolving.isNotEmpty
                        ? null
                        : () async {
                            if (await _review(row, habit)) {
                              await _confirmAll([row]);
                            }
                          },
                  ),
                },
                onReject: () => ref
                    .read(goalChangeSetConfirmationServiceProvider)
                    .rejectItem(row.changeSet, row.itemIndex),
              ),
            ),
          ),
        if (widget.showHistory &&
            list.activity.isNotEmpty &&
            _resolving.isEmpty)
          ProposalHistorySection(
            resolved: list.activity,
            open: _historyOpen,
            onToggle: () => setState(() => _historyOpen = !_historyOpen),
          ),
      ],
    );
  }
}
