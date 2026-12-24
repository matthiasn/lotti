import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/logic/document_passages.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_document_editor.dart';
import 'package:lotti/features/documents/ui/task_document_labels.dart';
import 'package:lotti/features/events/service/chapter_writer.dart';
import 'package:lotti/features/events/state/event_chapters.dart';
import 'package:lotti/features/events/ui/pages/chapter_page.dart';
import 'package:lotti/features/events/ui/widgets/chapter_labels.dart';
import 'package:lotti/features/events/ui/widgets/event_section_header.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:material_ui/material_ui.dart';

/// The chapters about an event, on its page (ADR 0217): each with the date it
/// was sealed and its first lines, one that is still a draft last. Before the
/// first, and again once something was recorded that no sealed chapter tells,
/// it offers to write one. There is one draft at a time.
class EventChaptersSection extends ConsumerWidget {
  const new({required this.event, super.key});

  final JournalEvent event;

  static const writeKey = Key('event-chapters-write');
  static const writeByHandKey = Key('event-chapters-write-by-hand');
  static const newKey = Key('event-chapters-new');

  String get _eventId => event.meta.id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = context.messages;
    final tokens = context.designTokens;
    final chapters = ref.watch(eventChaptersProvider(_eventId));
    final material = ref.watch(eventMaterialProvider(_eventId)).value;
    final writing = ref.watch(chapterWritingProvider(_eventId));
    final hasDraft = chapters.any((it) => it.data.seal == null);

    final told = <String>{};
    for (final chapter in chapters) {
      final version = ref
          .watch(
            taskDocumentCurrentVersionProvider((
              taskId: _eventId,
              documentId: chapter.id,
            )),
          )
          .value;
      told.addAll([...?version?.data.sourceIds]);
    }
    final fresh = [
      for (final entry in material?.entries ?? const <ChapterMaterial>[])
        if (!told.contains(entry.id)) entry,
    ].length;
    // Not before the event's entries are read: an offer that turns into
    // another one a frame later is noise.
    final offers =
        material != null &&
        !hasDraft &&
        (chapters.isEmpty || fresh > 0 || writing.isWriting);

    if (chapters.isEmpty && !offers) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (chapters.isNotEmpty)
          EventSectionHeader(
            title: messages.eventChaptersTitle,
            count: chapters.length,
            trailing: hasDraft
                ? null
                : DesignSystemIconAction(
                    key: newKey,
                    icon: LottiIcons.add,
                    tooltip: messages.eventChaptersNew,
                    onPressed: () => _writeByHand(context, ref),
                  ),
          ),
        for (final chapter in chapters)
          Padding(
            key: ValueKey('event-chapter-${chapter.id}'),
            padding: EdgeInsets.only(bottom: tokens.spacing.step3),
            child: _ChapterCard(event: event, chapter: chapter),
          ),
        if (offers)
          _ChapterOffer(
            text: chapters.isNotEmpty
                ? messages.eventChaptersSinceSealed(fresh)
                : fresh > 0
                ? messages.eventChaptersOffer
                : messages.eventChaptersNothingYet,
            withheld: material.withheld,
            writing: writing,
            onWrite: fresh > 0 ? () => _write(ref) : null,
            onWriteByHand: chapters.isEmpty
                ? () => _writeByHand(context, ref)
                : null,
          ),
        SizedBox(height: tokens.spacing.step4),
      ],
    );
  }

  Future<void> _write(WidgetRef ref) async {
    final navigation = ref.read(navServiceProvider);
    final route = navigation.currentPath;
    final id = await ref
        .read(chapterWritingProvider(_eventId).notifier)
        .write();
    // Onto the draft, unless the user went somewhere else meanwhile.
    if (id != null && navigation.currentPath == route) {
      beamToNamed(chapterRoute(_eventId, id));
    }
  }

  /// Opens an empty chapter in the editor. One that is left without a text is
  /// taken away again.
  Future<void> _writeByHand(BuildContext context, WidgetRef ref) async {
    final documents = ref.read(taskDocumentRepositoryProvider);
    final title = context.messages.eventChaptersEdit;
    final document = await documents.create(
      taskId: _eventId,
      title: event.data.title,
    );
    if (!context.mounted) {
      if (document != null) await documents.delete(document.id);
      return;
    }
    if (document == null) {
      context.showToast(
        tone: DesignSystemToastTone.error,
        title: context.messages.saveFailedRetry,
      );
      return;
    }
    await showTaskDocumentEditor(
      context,
      taskId: _eventId,
      document: document,
      title: title,
    );
    final stored = await documents.document(document.id);
    if (stored == null) return;
    if (stored.data.current == null) {
      await documents.delete(document.id);
    } else {
      beamToNamed(chapterRoute(_eventId, document.id));
    }
  }
}

class _ChapterCard extends ConsumerWidget {
  const new({required this.event, required this.chapter});

  final JournalEvent event;
  final TaskDocumentEntry chapter;

  static const _previewLines = 4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final version = ref
        .watch(
          taskDocumentCurrentVersionProvider((
            taskId: event.meta.id,
            documentId: chapter.id,
          )),
        )
        .value;
    final sealed = documentSealLabel(messages, chapter.data);
    final toCheck = [
      for (final passage in version?.data.passages ?? const <DocumentPassage>[])
        if (isUnsourced(passage)) passage,
    ].length;
    final title = chapter.data.title.trim();
    return DesignSystemSectionCard(
      onTap: () => beamToNamed(chapterRoute(event.meta.id, chapter.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: tokens.spacing.step3,
        children: [
          Row(
            spacing: tokens.spacing.step2,
            children: [
              Icon(
                sealed == null ? LottiIcons.edit : LottiIcons.verified,
                size: IconSizes.s,
                color: sealed == null
                    ? tokens.colors.text.mediumEmphasis
                    : tokens.colors.interactive.enabled,
              ),
              Expanded(
                child: Text(
                  sealed ??
                      [
                        messages.eventChaptersDraft,
                        if (toCheck > 0) messages.eventChaptersToCheck(toCheck),
                      ].join(' · '),
                  style: tokens.typography.styles.others.caption.copyWith(
                    color: tokens.colors.text.mediumEmphasis,
                  ),
                ),
              ),
            ],
          ),
          // Only where it says something the page's own title does not.
          if (title.isNotEmpty && title != event.data.title.trim())
            Text(
              title,
              style: tokens.typography.styles.subtitle.subtitle1.copyWith(
                color: tokens.colors.text.highEmphasis,
              ),
            ),
          if (version != null)
            Text(
              version.data.markdown.replaceAll(RegExp(r'\s*\n\s*'), ' ').trim(),
              maxLines: _previewLines,
              overflow: TextOverflow.ellipsis,
              style: tokens.typography.styles.body.bodyMedium.copyWith(
                color: tokens.colors.text.highEmphasis,
              ),
            ),
        ],
      ),
    );
  }
}

class _ChapterOffer extends StatelessWidget {
  const new({
    required this.text,
    required this.withheld,
    required this.writing,
    required this.onWrite,
    required this.onWriteByHand,
  });

  final String text;
  final int withheld;
  final ChapterWriting writing;

  /// Null when nothing was recorded to write from.
  final VoidCallback? onWrite;
  final VoidCallback? onWriteByHand;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final quiet = tokens.typography.styles.body.bodySmall.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    final problem = chapterProblemLabel(messages, writing);
    return DesignSystemSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: tokens.spacing.step3,
        children: [
          Text(
            writing.isWriting ? messages.eventChaptersWriting : text,
            style: tokens.typography.styles.body.bodyMedium.copyWith(
              color: tokens.colors.text.highEmphasis,
            ),
          ),
          if (withheld > 0)
            Text(messages.eventChaptersWithheld(withheld), style: quiet),
          if (problem != null)
            Semantics(
              liveRegion: true,
              child: Text(
                problem,
                style: quiet.copyWith(color: tokens.colors.alert.error.ink),
              ),
            ),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: tokens.spacing.step3,
            runSpacing: tokens.spacing.step3,
            children: [
              if (onWriteByHand != null)
                DesignSystemButton(
                  key: EventChaptersSection.writeByHandKey,
                  label: messages.eventChaptersWriteByHand,
                  variant: onWrite == null
                      ? DesignSystemButtonVariant.secondary
                      : DesignSystemButtonVariant.quiet,
                  onPressed: writing.isWriting ? null : onWriteByHand,
                ),
              if (onWrite != null)
                DesignSystemButton(
                  key: EventChaptersSection.writeKey,
                  label: messages.eventChaptersWrite,
                  leadingIcon: LottiIcons.aiSpark,
                  variant: DesignSystemButtonVariant.secondary,
                  isLoading: writing.isWriting,
                  onPressed: writing.isWriting ? null : onWrite,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
