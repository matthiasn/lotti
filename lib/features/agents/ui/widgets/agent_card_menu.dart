import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/ui/agent_surface_menu.dart';
import 'package:lotti/features/agents/ui/query/query_ask_button.dart';
import 'package:lotti/features/agents/ui/wake_countdown_state.dart';
import 'package:lotti/features/agents/ui/widgets/agent_card_status_pill.dart';
import 'package:lotti/features/design_system/components/context_menus/design_system_context_menu.dart';
import 'package:lotti/features/design_system/components/ds_quiet_ink.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/themes/theme.dart' show numericBadgeFontFeatures;
import 'package:lotti/utils/relative_age_label.dart';
import 'package:material_ui/material_ui.dart';

/// The overflow button in an agent card's top trailing corner and the menu it
/// opens: under the summary's age, asking about the subject where a chat
/// exists, updating now, skipping the update already scheduled, and the
/// agent's details.
///
/// The menu is where a scheduled run says when it comes. Where the run can be
/// skipped the time left stands on that row, elsewhere on *Update now*.
///
/// Renders nothing when there would be nothing in it.
class AgentCardMenu extends ConsumerWidget {
  const new({
    this.freshness,
    this.skip,
    this.askScope,
    this.onOpenDetails,
    super.key,
  });

  final AgentCardFreshness? freshness;

  /// Skips the scheduled update; null while none is scheduled or it cannot be
  /// skipped.
  final VoidCallback? skip;

  /// What *Ask about this …* asks about; null where there is no chat.
  final QueryScope? askScope;
  final VoidCallback? onOpenDetails;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = context.messages;
    final askScope = this.askScope;
    final canAsk = askScope != null && ref.watch(queryChatEnabledProvider);
    if (!canAsk && freshness == null && onOpenDetails == null) {
      return const SizedBox.shrink();
    }

    void open(BuildContext anchor) {
      final now = clock.now();
      final freshness = this.freshness;
      final updatedAt = freshness?.updatedAt;
      final wakeAt = switch (freshness?.nextWakeAt) {
        final at? when at.isAfter(now) => at,
        _ => null,
      };
      final timeLeft = wakeAt == null
          ? null
          : messages.taskAgentNextUpdateInShort(
              formatCountdown(wakeAt.difference(now).inSeconds),
            );
      Widget? countdown() =>
          wakeAt == null ? null : _TimeLeft(nextWakeAt: wakeAt);
      final skips = skip != null && wakeAt != null;
      showAgentSurfaceMenu(
        anchor,
        semanticsLabel: messages.aiCardMenuTooltip,
        header: updatedAt == null
            ? null
            : messages.agentCardSummaryAge(
                relativeAgeOrDateLabel(messages, at: updatedAt, now: now),
              ),
        items: [
          if (canAsk)
            DesignSystemContextMenuItem(
              key: const ValueKey('agent-card-menu-ask'),
              icon: LottiIcons.chat,
              label: queryAskLabel(messages, askScope.kind),
              onTap: () =>
                  ref.read(queryPaneOpenProvider(askScope).notifier).open =
                      true,
            ),
          if (freshness != null)
            DesignSystemContextMenuItem(
              key: const ValueKey('agent-card-menu-update'),
              icon: LottiIcons.refresh,
              label: messages.taskAgentUpdateNow,
              onTap: freshness.isRunning ? null : freshness.onUpdate,
              trailing: skips ? null : countdown(),
              semanticsLabel: skips || timeLeft == null
                  ? null
                  : '${messages.taskAgentUpdateNow}, $timeLeft',
            ),
          if (skips)
            DesignSystemContextMenuItem(
              key: const ValueKey('agent-card-menu-skip'),
              icon: LottiIcons.skipNext,
              label: messages.agentCardSkipNextUpdate,
              onTap: skip,
              trailing: countdown(),
              semanticsLabel: '${messages.agentCardSkipNextUpdate}, $timeLeft',
            ),
          if (onOpenDetails case final onOpenDetails?)
            agentInternalsMenuItem(
              context: context,
              key: const ValueKey('agent-card-menu-details'),
              onTap: onOpenDetails,
              startsGroup: true,
            ),
        ],
      );
    }

    return Tooltip(
      message: messages.aiCardMenuTooltip,
      excludeFromSemantics: true,
      child: Builder(
        builder: (anchor) => Semantics(
          button: true,
          label: messages.aiCardMenuTooltip,
          onTap: () => open(anchor),
          excludeSemantics: true,
          child: DsQuietInk(
            focusRing: true,
            customBorder: const CircleBorder(),
            borderRadius: BorderRadius.circular(TapTargets.compact / 2),
            onTap: () => open(anchor),
            builder: (context, highlighted) {
              final ai = context.designTokens.colors.aiCard;
              return SizedBox.square(
                dimension: TapTargets.compact,
                child: Icon(
                  LottiIcons.moreVertical,
                  size: IconSizes.m,
                  color: highlighted ? ai.bodyText : ai.metaText,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// "in 0:59", counting down while the menu is open.
class _TimeLeft extends StatefulWidget {
  const new({required this.nextWakeAt});

  final DateTime nextWakeAt;

  @override
  State<_TimeLeft> createState() => _TimeLeftState();
}

class _TimeLeftState extends State<_TimeLeft>
    with WakeCountdownState<_TimeLeft> {
  @override
  DateTime get nextWakeAt => widget.nextWakeAt;

  @override
  void onCountdownExpired() {}

  @override
  Widget build(BuildContext context) => countdownSeconds <= 0
      // Due: there is no time left to say.
      ? const SizedBox.shrink()
      : Text(
          context.messages.taskAgentNextUpdateInShort(
            formatCountdown(countdownSeconds),
          ),
          style: DefaultTextStyle.of(context).style.copyWith(
            fontFeatures: numericBadgeFontFeatures,
          ),
        );
}
