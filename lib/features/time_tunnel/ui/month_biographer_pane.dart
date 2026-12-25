import 'package:a2ui_flutter/a2ui_flutter.dart';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/state/agent_chat_projection.dart';
import 'package:lotti/features/agents/ui/a2ui/agent_reply_catalog.dart';
import 'package:lotti/features/agents/ui/a2ui/agent_reply_surfaces.dart';
import 'package:lotti/features/agents/ui/chat/agent_chat_view.dart';
import 'package:lotti/features/agents/ui/chat/agent_turn_failure_label.dart';
import 'package:lotti/features/ai/state/subject_dictation_providers.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_month.dart';
import 'package:lotti/features/time_tunnel/service/month_biographer.dart';
import 'package:lotti/features/time_tunnel/state/month_biographer_providers.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_moment_opening.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_month_chapter_section.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';

/// The conversation about one month with the biographer (ADR 0223), in the
/// app's own chat. Opening it is what lets the biographer begin. The chapter
/// stands under the reply that wrote it, to be confirmed there.
class MonthBiographerPane extends ConsumerStatefulWidget {
  const new({
    required this.month,
    required this.isBeside,
    required this.onClose,
    super.key,
  });

  final TunnelMonth month;

  /// Whether the page of the month stands beside this and shows the chapter.
  /// Otherwise this covers the page, and shows the chapter itself.
  final bool isBeside;
  final VoidCallback onClose;

  @override
  ConsumerState<MonthBiographerPane> createState() =>
      _MonthBiographerPaneState();
}

class _MonthBiographerPaneState extends ConsumerState<MonthBiographerPane> {
  TunnelMonth get _month => widget.month;

  MonthBiographerController get _controller => ref.read(
    monthBiographerControllerProvider(_month.month).notifier,
  );

  @override
  void initState() {
    super.initState();
    // A provider cannot change while this is built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.open(_month, _words).ignore();
    });
  }

  MonthBiographerWords get _words {
    final messages = context.messages;
    return (
      languageCode: Localizations.localeOf(context).languageCode,
      monthName: tunnelMonthName(context, _month.month),
      writeNow: messages.timeTunnelBiographerWriteNow,
      shorter: messages.timeTunnelBiographerShorter,
      ready: messages.timeTunnelBiographerReady,
    );
  }

  void _send(String text) => _controller.send(_month, text, _words).ignore();

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final agentId = monthBiographerId(_month.month);
    final composer = ref.watch(monthBiographerControllerProvider(_month.month));
    final chapter = ref.watch(monthChapterProvider(_month.month)).value;
    final thread =
        ref.watch(agentChatProjectionProvider(agentId)).value ??
        const <AgentChatMessage>[];
    final latestReplyId = thread
        .lastWhereOrNull((it) => it.role == AgentChatRole.agent)
        ?.id;
    final failure = composer.failure;
    final locale = MaterialLocalizations.of(context);
    final close = IconButton(
      key: const ValueKey('monthBiographerClose'),
      tooltip: widget.isBeside
          ? locale.closeButtonTooltip
          : locale.backButtonTooltip,
      icon: Icon(widget.isBeside ? LottiIcons.close : LottiIcons.chevronLeft),
      onPressed: widget.onClose,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(
            start: widget.isBeside
                ? tokens.spacing.step5
                : tokens.spacing.step2,
            end: widget.isBeside ? tokens.spacing.step2 : tokens.spacing.step5,
          ),
          child: Row(
            children: [
              if (!widget.isBeside) close,
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    messages.timeTunnelBiographerTitle(
                      tunnelMonthName(context, _month.month),
                    ),
                    style: tokens.typography.styles.subtitle.subtitle2.copyWith(
                      color: tokens.colors.text.highEmphasis,
                    ),
                  ),
                ),
              ),
              if (widget.isBeside) close,
            ],
          ),
        ),
        Expanded(
          child: AgentReplySurfaces(
            catalogs: [agentReplyCatalog],
            surfaces: {for (final it in thread) it.id: ?it.surface},
            logger: ref.watch(domainLoggerProvider),
            onQuickReply: _send,
            child: AgentChatView(
              agentId: agentId,
              agentName: messages.timeTunnelBiographer,
              conversationId: agentId,
              conversational: true,
              voiceFirst: true,
              resolveTranscriptionTarget: ref.watch(
                settingsDefaultDictationTargetProvider,
              ),
              contentMaxWidth: kProseMeasureWidth,
              draft: composer.draft,
              isSending: composer.isSending,
              onDraftChanged: _controller.updateDraft,
              onSend: () => _send(composer.draft),
              onRetry: () => _controller.retry(_month, _words).ignore(),
              hasFailedTurn: failure != null,
              failedTurnLabel: switch (failure?.problem) {
                MonthBiographerProblem.noModel =>
                  messages.timeTunnelBiographerNoModel,
                MonthBiographerProblem.changed =>
                  messages.timeTunnelBiographerChanged,
                _ =>
                  agentTurnFailureLabel(messages, failure?.cause) ??
                      messages.eventReportFailed,
              },
              emptyMessage: chapter == null
                  ? ''
                  : messages.timeTunnelBiographerEmpty,
              composerHint: messages.timeTunnelBiographerHint,
              sendingLabel: messages.timeTunnelBiographerBusy,
              replyBodyBuilder: (context, message, prose) =>
                  switch (AgentReplySurfaces.surfaceOf(context, message.id)) {
                    null => null,
                    final surface => AgentReplyScope(
                      surface: surface,
                      prose: prose,
                      canReply:
                          !composer.isSending && message.id == latestReplyId,
                      // Only once, with the text as it reads now.
                      proposal: (id) =>
                          !widget.isBeside &&
                              message.id == latestReplyId &&
                              chapter?.document.id == id
                          ? DesignSystemSectionCard(
                              child: MonthChapterView(
                                month: _month.month,
                                chapter: chapter!,
                                onTalk: null,
                              ),
                            )
                          : const SizedBox.shrink(),
                      child: A2uiSurface(
                        key: ObjectKey(surface),
                        surface: surface,
                      ),
                    ),
                  },
            ),
          ),
        ),
      ],
    );
  }
}
