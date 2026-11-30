import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_item.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/documents/state/document_review_providers.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_document_labels.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/relative_age_label.dart';
import 'package:lotti/widgets/markdown/agent_markdown_view.dart';
import 'package:lotti/widgets/markdown/markdown_title.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:material_ui/material_ui.dart';

/// Keys the tests find the history's controls by.
abstract final class TaskDocumentHistoryKeys {
  static Key row(String versionId) => Key('task-document-version-$versionId');
  static const restore = Key('task-document-version-restore');
  static const review = Key('task-document-version-review');
  static const current = Key('task-document-version-current');
  static const back = Key('task-document-history-back');
  static const openVersion = Key('task-document-history-open-version');
}

/// Opens the history of the document [key] names: every version, newest
/// first, the current one marked. Opening one shows its text in the same
/// sheet, and an older one can be restored from there.
Future<void> showTaskDocumentHistory(
  BuildContext context,
  TaskDocumentKey key,
) => ModalUtils.showSinglePageModal<void>(
  context: context,
  title: context.messages.taskDocumentsHistory,
  builder: (_) => TaskDocumentHistory(documentKey: key),
);

/// The versions of a document, and — once one is opened — that version's
/// text, both in the one History sheet: opening a row replaces the list
/// with the version ([TaskDocumentVersionView]) under a line that names it
/// and leads back to the list, so nothing is stacked over the sheet and
/// every way out of a version is one step.
///
/// The list is newest first: each version's number, who wrote it and how
/// long ago, the one the document shows marked as current. It follows the
/// document, so a restore — or a version that lands by sync — joins it at
/// the top without a reload, and a version that goes away while open gives
/// its place back to the list.
class TaskDocumentHistory extends ConsumerStatefulWidget {
  const TaskDocumentHistory({required this.documentKey, super.key});

  final TaskDocumentKey documentKey;

  @override
  ConsumerState<TaskDocumentHistory> createState() =>
      _TaskDocumentHistoryState();
}

class _TaskDocumentHistoryState extends ConsumerState<TaskDocumentHistory> {
  /// The version on show in place of the list; null while the list is.
  String? _openId;

  @override
  Widget build(BuildContext context) {
    final documentKey = widget.documentKey;
    final messages = context.messages;
    final tokens = context.designTokens;
    final versions =
        ref.watch(taskDocumentVersionsProvider(documentKey)).value ?? const [];
    final currentId = ref
        .watch(taskDocumentProvider(documentKey))
        ?.data
        .current
        ?.id;
    final now = clock.now();
    final open = versions.where((version) => version.id == _openId).firstOrNull;

    if (open != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              DesignSystemIconAction(
                key: TaskDocumentHistoryKeys.back,
                icon: LottiIcons.back,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => setState(() => _openId = null),
              ),
              SizedBox(width: tokens.spacing.step2),
              Expanded(
                child: Text(
                  taskDocumentVersionLine(messages, open, now: now),
                  key: TaskDocumentHistoryKeys.openVersion,
                  style: tokens.typography.styles.subtitle.subtitle2.copyWith(
                    color: tokens.colors.text.highEmphasis,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: tokens.spacing.step3),
          Padding(
            // On the list rows' text edge, so list and version share one.
            padding: EdgeInsets.symmetric(
              horizontal: DesignSystemListItem.contentInset(
                tokens,
                DesignSystemListItemSize.small,
              ),
            ),
            child: TaskDocumentVersionView(
              documentKey: documentKey,
              version: open,
              isCurrent: open.id == currentId,
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final version in versions)
          DesignSystemListItem(
            key: TaskDocumentHistoryKeys.row(version.id),
            onTap: () => setState(() => _openId = version.id),
            borderRadius: BorderRadius.circular(tokens.radii.m),
            // Which and when lead; who wrote it is the line under them.
            title:
                '${messages.taskDocumentsVersion(version.data.number)} · '
                '${relativeAgeOrDateLabel(messages, at: version.meta.createdAt, now: now)}',
            subtitle: taskDocumentAuthorship(messages, version),
            subtitleEmphasis: tokens.colors.text.mediumEmphasis,
            // Who and when wrap rather than lose the date beside a pill.
            subtitleMaxLines: 2,
            size: DesignSystemListItemSize.small,
            // The version on show is marked, not just named in the title.
            trailing: version.id == currentId
                ? DsPill(
                    key: TaskDocumentHistoryKeys.current,
                    variant: DsPillVariant.outline,
                    shape: DsPillShape.tag,
                    color: tokens.colors.text.mediumEmphasis,
                    label: messages.taskDocumentsCurrent,
                  )
                : null,
            // Last on every row, so the chevrons line up.
            trailingExtra: Icon(
              LottiIcons.chevronRight,
              size: IconSizes.m,
              color: tokens.colors.text.mediumEmphasis,
            ),
          ),
      ],
    );
  }
}

/// One version's text, and — for an older one — Restore, which writes that
/// text as the next version by the user (`TaskDocumentRepository.restore`),
/// over the version the document shows now. A version that landed meanwhile
/// refuses the restore, and the user is told to look again.
///
/// A version written over another offers "Review changes", which lays the
/// two side by side on the document page ([documentReviewOpenProvider]).
/// Both close the History sheet this view is shown in, onto the page.
class TaskDocumentVersionView extends ConsumerWidget {
  const TaskDocumentVersionView({
    required this.documentKey,
    required this.version,
    required this.isCurrent,
    super.key,
  });

  final TaskDocumentKey documentKey;
  final TaskDocumentVersionEntry version;
  final bool isCurrent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;

    Future<void> restore() async {
      final document = ref.read(taskDocumentProvider(documentKey));
      final result = await ref
          .read(taskDocumentRepositoryProvider)
          .restore(
            versionId: version.id,
            baseVersionId: document?.data.current?.id,
          );
      if (!context.mounted) return;
      final written = result.status == TaskDocumentWriteStatus.written;
      context.showToast(
        tone: written
            ? DesignSystemToastTone.success
            : DesignSystemToastTone.error,
        title: switch (result.status) {
          TaskDocumentWriteStatus.written => messages.taskDocumentsRestored,
          TaskDocumentWriteStatus.stale => messages.taskDocumentsRestoreStale,
          TaskDocumentWriteStatus.missing ||
          TaskDocumentWriteStatus.failed => messages.saveFailedRetry,
        },
        duration: const Duration(seconds: 3),
      );
      // Onto the page, which now shows the restored text and its provenance.
      if (written) Navigator.of(context).pop();
    }

    void review() {
      ref.read(documentReviewOpenProvider(documentKey.taskId).notifier).open((
        taskId: documentKey.taskId,
        documentId: documentKey.documentId,
        versionId: version.id,
      ));
      // Onto the page, which now shows the review.
      Navigator.of(context).pop();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AgentMarkdownView(
          withoutRepeatedTitle(
            version.data.markdown,
            ref.watch(taskDocumentProvider(documentKey))?.data.title,
          ),
          style: tokens.typography.styles.body.bodyMedium.copyWith(
            color: tokens.colors.text.highEmphasis,
          ),
        ),
        if (!isCurrent || version.data.baseVersionId != null) ...[
          SizedBox(height: tokens.spacing.step5),
          Align(
            alignment: Alignment.centerRight,
            child: Wrap(
              spacing: tokens.spacing.step2,
              runSpacing: tokens.spacing.step2,
              alignment: WrapAlignment.end,
              children: [
                if (version.data.baseVersionId != null)
                  DesignSystemButton(
                    key: TaskDocumentHistoryKeys.review,
                    label: messages.documentReviewOpen,
                    leadingIcon: LottiIcons.compare,
                    variant: DesignSystemButtonVariant.tertiary,
                    onPressed: review,
                  ),
                if (!isCurrent)
                  DesignSystemButton(
                    key: TaskDocumentHistoryKeys.restore,
                    label: messages.taskDocumentsRestore,
                    leadingIcon: LottiIcons.restore,
                    onPressed: restore,
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
