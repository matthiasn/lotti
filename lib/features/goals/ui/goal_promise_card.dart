import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_item.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/state/goal_promise_providers.dart';
import 'package:lotti/features/goals/ui/goal_promise_sheet.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';

/// *Your promise*: what the user does when the goal gets hard (ADR 0195) —
/// the situation, then the answer to it in the heavier weight — with how
/// often it was kept this week and the one button that says it was kept
/// today. Without a promise the card invites one.
///
/// A kept promise is its own fact: it fills no slot of the goal's week.
class GoalPromiseCard extends ConsumerWidget {
  const new({required this.agentId, required this.editable, super.key});

  final String agentId;

  /// False on a dormant goal: its promise still reads, but nothing is
  /// written.
  final bool editable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    // `.value` keeps the promise on screen while the habits are re-read.
    final loaded = ref.watch(goalPromiseProvider(agentId));
    final promise = loaded.value;
    if (!loaded.hasValue || (promise == null && !editable)) {
      return const SizedBox.shrink();
    }
    // A private goal's promise is hidden with its other private entries,
    // and the invitation with it: adding one would rewrite the hidden one.
    if (promise != null &&
        promise.private &&
        !(ref.watch(configFlagProvider(privateFlag)).value ?? false)) {
      return const SizedBox.shrink();
    }
    void edit() => showGoalPromiseSheet(
      context: context,
      ref: ref,
      agentId: agentId,
      promise: promise,
    );
    final body = tokens.typography.styles.body;
    final inset = DesignSystemListItem.contentInset(
      tokens,
      DesignSystemListItemSize.medium,
    );

    // The card owns the gap above it, so a card that renders nothing leaves
    // no hole in the page's stack.
    return Padding(
      padding: EdgeInsets.only(top: tokens.spacing.cardItemSpacing),
      child: DesignSystemSectionCard(
        key: const ValueKey('goal-promise-card'),
        // The same header band as the next-step card above it.
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: inset),
              height: DesignSystemSectionCard.titleRowHeight(context),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      messages.goalPromiseTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.typography.styles.subtitle.subtitle2
                          .copyWith(color: tokens.colors.text.highEmphasis),
                    ),
                  ),
                  if (editable && promise != null)
                    DesignSystemIconAction(
                      key: const ValueKey('goal-promise-edit'),
                      onPressed: edit,
                      tooltip: messages.goalPromiseEdit,
                      icon: LottiIcons.edit,
                      tone: tokens.colors.interactive.enabled,
                    ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.only(
                left: inset,
                right: inset,
                bottom: tokens.spacing.step4,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (promise == null) ...[
                    Text(
                      messages.goalPromiseEmpty,
                      style: body.bodySmall.copyWith(
                        color: tokens.colors.text.mediumEmphasis,
                      ),
                    ),
                    SizedBox(height: tokens.spacing.step4),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: DesignSystemButton(
                        key: const ValueKey('goal-promise-add'),
                        label: messages.goalPromiseAdd,
                        leadingIcon: LottiIcons.addCircled,
                        variant: DesignSystemButtonVariant.secondary,
                        onPressed: edit,
                      ),
                    ),
                  ] else ...[
                    Text(
                      promise.cue ?? '',
                      key: const ValueKey('goal-promise-when'),
                      style: body.bodySmall.copyWith(
                        color: tokens.colors.text.mediumEmphasis,
                      ),
                    ),
                    Text(
                      promise.name,
                      key: const ValueKey('goal-promise-then'),
                      style: tokens.typography.styles.subtitle.subtitle1
                          .copyWith(
                            color: tokens.colors.text.highEmphasis,
                          ),
                    ),
                    _Kept(
                      agentId: agentId,
                      promise: promise,
                      editable: editable,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// How often the promise was kept this week, and today's button.
class _Kept extends ConsumerStatefulWidget {
  const new({
    required this.agentId,
    required this.promise,
    required this.editable,
  });

  final String agentId;
  final HabitDefinition promise;
  final bool editable;

  @override
  ConsumerState<_Kept> createState() => _KeptState();
}

class _KeptState extends ConsumerState<_Kept> {
  var _saving = false;

  Future<void> _record(HabitCompletionType outcome) async {
    setState(() => _saving = true);
    bool saved;
    try {
      saved = await ref
          .read(goalHabitCompletionServiceProvider)
          .record(
            agentId: widget.agentId,
            habitId: widget.promise.id,
            day: GoalWindow.dayUtc(clock.now()),
            outcome: outcome,
          );
    } on Object {
      saved = false;
    }
    if (!mounted) return;
    if (saved) {
      ref.invalidate(goalPromiseKeptProvider(widget.promise.id));
    } else {
      context.showToast(
        tone: DesignSystemToastTone.error,
        title: context.messages.saveFailedRetry,
      );
    }
    setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final kept = ref.watch(goalPromiseKeptProvider(widget.promise.id)).value;
    if (kept == null) return const SizedBox.shrink();
    final count = kept.thisWeek > 0
        ? Text(
            messages.goalPromiseKeptCount(kept.thisWeek),
            key: const ValueKey('goal-promise-kept-count'),
            style: tokens.typography.styles.body.bodySmall.copyWith(
              color: tokens.colors.text.mediumEmphasis,
            ),
          )
        : null;
    if (count == null && !widget.editable) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(top: tokens.spacing.step4),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: tokens.spacing.step4,
        runSpacing: tokens.spacing.step3,
        children: [
          ?count,
          if (widget.editable && kept.today)
            DesignSystemButton(
              key: const ValueKey('goal-promise-undo'),
              label: messages.designSystemUndoLabel,
              semanticsLabel:
                  '${messages.goalPromiseKeptToday}. '
                  '${messages.designSystemUndoLabel}',
              variant: DesignSystemButtonVariant.tertiary,
              isLoading: _saving,
              onPressed: _saving
                  ? null
                  : () => _record(HabitCompletionType.open),
            ),
          if (widget.editable && !kept.today)
            DesignSystemButton(
              key: const ValueKey('goal-promise-keep'),
              label: messages.goalPromiseKeep,
              leadingIcon: LottiIcons.confirm,
              variant: DesignSystemButtonVariant.secondary,
              isLoading: _saving,
              onPressed: _saving
                  ? null
                  : () => _record(HabitCompletionType.success),
            ),
        ],
      ),
    );
  }
}
