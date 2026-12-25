import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/agents/state/agent_chat_projection.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_document_editor.dart';
import 'package:lotti/features/documents/ui/task_document_history.dart';
import 'package:lotti/features/time_tunnel/service/month_biographer.dart';
import 'package:lotti/features/time_tunnel/state/month_biographer_providers.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_moment_opening.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_month_view.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/modal/confirmation_modal.dart';
import 'package:material_ui/material_ui.dart';

/// The chapter of a month on its page (ADR 0223). Before there is one, the
/// biographer offers to talk about the month.
class TunnelMonthChapterSection extends ConsumerWidget {
  const new({required this.month, required this.onTalk, super.key});

  final DateTime month;

  /// Opens the conversation. Null while it is open.
  final VoidCallback? onTalk;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(monthChapterProvider(month));
    // An offer that turns into a chapter a frame later is noise.
    if (!async.hasValue) return const SizedBox.shrink();
    final chapter = async.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.designTokens.spacing.step3,
      children: [
        TunnelMonthHeading(
          context.messages.timeTunnelChapter(_monthAlone(context, month)),
        ),
        if (chapter == null)
          _Offer(month: month, onTalk: onTalk)
        else
          MonthChapterView(month: month, chapter: chapter, onTalk: onTalk),
      ],
    );
  }
}

/// [month] without its year, inside a sentence.
String _monthAlone(BuildContext context, DateTime month) => DateFormat(
  'LLLL',
  Localizations.localeOf(context).toString(),
).format(month);

class _Offer extends ConsumerWidget {
  const new({required this.month, required this.onTalk});

  final DateTime month;
  final VoidCallback? onTalk;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final hasBegun =
        ref
            .watch(agentChatProjectionProvider(monthBiographerId(month)))
            .value
            ?.isNotEmpty ??
        false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.spacing.step3,
      children: [
        Text(
          messages.timeTunnelChapterOffer(_monthAlone(context, month)),
          style: tokens.typography.styles.body.bodyMedium.copyWith(
            color: tokens.colors.text.highEmphasis,
          ),
        ),
        Wrap(
          spacing: tokens.spacing.step3,
          runSpacing: tokens.spacing.step3,
          children: [
            DesignSystemButton(
              key: const ValueKey('monthChapterTalk'),
              label: hasBegun
                  ? messages.timeTunnelChapterGoOn
                  : messages.timeTunnelChapterTalk,
              leadingIcon: LottiIcons.chat,
              variant: DesignSystemButtonVariant.secondary,
              onPressed: onTalk,
            ),
            DesignSystemButton(
              key: const ValueKey('monthChapterWrite'),
              label: messages.eventReportWriteByHand,
              variant: DesignSystemButtonVariant.quiet,
              onPressed: () => _write(context, ref),
            ),
          ],
        ),
      ],
    );
  }

  /// Opens an empty chapter in the editor. It is stored with its first text.
  void _write(BuildContext context, WidgetRef ref) {
    final documents = ref.read(taskDocumentRepositoryProvider);
    final title = tunnelMonthName(context, month);
    final monthId = tunnelMonthNotesId(month);
    showTaskDocumentEditor(
      context,
      taskId: monthId,
      document: null,
      title: context.messages.timeTunnelChapterEdit,
      newTitle: title,
      create: () => documents.createChapter(monthId: monthId, title: title),
    ).ignore();
  }
}

/// A chapter in full, whether it is confirmed, and what can be done with it.
/// It looks the same on the page of its month and in the conversation.
class MonthChapterView extends ConsumerWidget {
  const new({
    required this.month,
    required this.chapter,
    required this.onTalk,
    super.key,
  });

  final DateTime month;
  final MonthChapter chapter;

  /// Opens the conversation. Null where it is open.
  final VoidCallback? onTalk;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final (:document, :version) = chapter;
    final isClosed = document.data.isClosed;
    final key = (taskId: tunnelMonthNotesId(month), documentId: document.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.spacing.step3,
      children: [
        SelectableText(
          version.data.markdown,
          style: tokens.typography.styles.body.bodyLarge.copyWith(
            color: tokens.colors.text.highEmphasis,
          ),
        ),
        Row(
          spacing: tokens.spacing.step2,
          children: [
            Icon(
              isClosed ? LottiIcons.verified : LottiIcons.edit,
              size: IconSizes.s,
              color: isClosed
                  ? tokens.colors.interactive.enabled
                  : tokens.colors.text.mediumEmphasis,
            ),
            Expanded(
              child: Text(
                _status(context),
                style: tokens.typography.styles.others.caption.copyWith(
                  color: tokens.colors.text.mediumEmphasis,
                ),
              ),
            ),
          ],
        ),
        Wrap(
          spacing: tokens.spacing.step3,
          runSpacing: tokens.spacing.step3,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (!isClosed)
              DesignSystemButton(
                key: const ValueKey('monthChapterConfirm'),
                label: messages.timeTunnelChapterConfirm,
                leadingIcon: LottiIcons.confirm,
                variant: onTalk == null
                    ? DesignSystemButtonVariant.primary
                    : DesignSystemButtonVariant.secondary,
                onPressed: () => _confirm(context, ref),
              ),
            if (onTalk != null)
              DesignSystemButton(
                key: const ValueKey('monthChapterTalk'),
                label: messages.timeTunnelChapterTalk,
                leadingIcon: LottiIcons.chat,
                variant: DesignSystemButtonVariant.quiet,
                onPressed: onTalk,
              ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                DesignSystemIconAction(
                  key: const ValueKey('monthChapterEdit'),
                  icon: LottiIcons.edit,
                  tooltip: messages.timeTunnelChapterEdit,
                  onPressed: () => showTaskDocumentEditor(
                    context,
                    taskId: key.taskId,
                    document: document,
                    title: messages.timeTunnelChapterEdit,
                  ).ignore(),
                ),
                DesignSystemIconAction(
                  key: const ValueKey('monthChapterHistory'),
                  icon: LottiIcons.restore,
                  tooltip: messages.taskDocumentsHistory,
                  onPressed: () =>
                      showTaskDocumentHistory(context, key).ignore(),
                ),
                DesignSystemIconAction(
                  key: const ValueKey('monthChapterDelete'),
                  icon: LottiIcons.delete,
                  tooltip: messages.deleteButton,
                  onPressed: () => _delete(context, ref),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  String _status(BuildContext context) {
    final messages = context.messages;
    final closing = chapter.document.data.closing;
    if (closing == null) return messages.eventReportDraft;
    final date = DateFormat.yMMMd(
      Localizations.localeOf(context).toString(),
    ).format(closing.closedAt.toLocal());
    return chapter.document.data.isClosed
        ? messages.timeTunnelChapterConfirmedOn(date)
        : messages.timeTunnelChapterChangedSince(date);
  }

  /// Confirms the text that is shown, and no other that came meanwhile.
  Future<void> _confirm(BuildContext context, WidgetRef ref) async {
    final status = await ref
        .read(taskDocumentRepositoryProvider)
        .close(
          documentId: chapter.document.id,
          versionId: chapter.version.id,
        );
    if (!context.mounted || status == TaskDocumentWriteStatus.written) return;
    context.showToast(
      tone: DesignSystemToastTone.error,
      title: status == TaskDocumentWriteStatus.failed
          ? context.messages.eventReportFailed
          : context.messages.timeTunnelBiographerChanged,
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final messages = context.messages;
    final documents = ref.read(taskDocumentRepositoryProvider);
    final confirmed = await showConfirmationModal(
      context: context,
      title: messages.timeTunnelChapterDeleteTitle,
      message: messages.timeTunnelChapterDeleteMessage,
      confirmLabel: messages.deleteButton,
    );
    if (!confirmed || await documents.delete(chapter.document.id)) return;
    if (!context.mounted) return;
    context.showToast(
      tone: DesignSystemToastTone.error,
      title: messages.journalDeleteFailed,
    );
  }
}
