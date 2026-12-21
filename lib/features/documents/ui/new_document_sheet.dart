import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/state/task_document_source_provider.dart';
import 'package:lotti/features/agents/tools/change_effect.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/document_writing_controls.dart';
import 'package:lotti/features/agents/workflow/proposed_document_handler.dart';
import 'package:lotti/features/ai/model/skill_document_draft.dart';
import 'package:lotti/features/ai/skills/document_skills.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/callouts/design_system_inline_callout.dart';
import 'package:lotti/features/design_system/components/inputs/design_system_text_input.dart';
import 'package:lotti/features/design_system/components/textareas/design_system_textarea.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/task_focus_controller.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/widgets/modal/sheet_pages.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

/// Keys the tests find the sheet's controls by.
abstract final class NewDocumentSheetKeys {
  static const titleField = Key('new-document-title');
  static const textField = Key('new-document-text');
  static const requestField = Key('new-document-request');
  static const save = Key('new-document-save');
  static const generate = Key('new-document-generate');
}

/// Opens the sheet that adds a new document to task [taskId]. Its skill and
/// model pickers are the sheet's next pages ([SheetPages]).
Future<void> showNewDocumentSheet(
  BuildContext context, {
  required String taskId,
}) {
  final draft = NewDocumentDraft();
  return SheetPages.show<void>(
    context: context,
    title: context.messages.taskDocumentsNew,
    // The buttons are part of the form, not a sticky bar: the sheet's default
    // bottom inset would add a second gap below them.
    padding: EdgeInsets.all(context.designTokens.spacing.step5),
    onClosed: draft.dispose,
    builder: (_, _) => NewDocumentSheet(taskId: taskId, draft: draft),
  );
}

/// What the sheet holds while it is open. The form is rebuilt each time a
/// picker page slides back to it, so what the user typed and chose, and the
/// sheet's one effect key, live here rather than in its widget state; a
/// choice made on a picker page lands here and the form on show rebuilds.
class NewDocumentDraft extends ChangeNotifier {
  final title = TextEditingController();
  final text = TextEditingController();
  final request = TextEditingController();
  final effect = ChangeEffect(key: 'document-sheet:${const Uuid().v4()}');

  /// The chosen writing skill, General Writing unless the user picks
  /// another; null writes the document by hand.
  String? skillId = documentSkillGeneralId;
  String? modelId;

  /// The thinking level chosen for the model on show; null keeps the default.
  GeminiThinkingMode? thinkingMode;
  Set<DocumentSource>? sources;
  Set<String> imageIds = const {};
  bool busy = false;

  /// Why the last Save or Generate failed; null when it did not.
  String? error;

  /// The document a Save created, so a retry writes its text rather than
  /// creating a second one.
  TaskDocumentEntry? created;

  /// The version a by-hand Save writes over: none for a new document, or the
  /// one that landed meanwhile once a Save was refused as stale.
  String? baseVersionId;

  /// Applies [change] and rebuilds the form showing it.
  void update(VoidCallback change) {
    change();
    notifyListeners();
  }

  @override
  void dispose() {
    title.dispose();
    text.dispose();
    request.dispose();
    super.dispose();
  }
}

/// The one way to add a document to a task: its title, then how it is
/// written. With a skill — General Writing unless the user picks another —
/// it takes what the document should cover and the model, sources and
/// images it is written with — as on a proposal's review card — and
/// Generate writes it at once with the same call ([applyProposedDocument],
/// ADR 0190), on a task with an agent or without one. Written by hand (the
/// picker's last choice), it takes the text and Save creates it as the
/// user's own version (ADR 0167).
///
/// The sheet holds one effect key while it is open: a Generate that fails
/// after its text was saved stores that text on the next try, rather than
/// paying for the call again. A Save that created the document but failed
/// to write its text writes only the text on the next try.
class NewDocumentSheet extends ConsumerStatefulWidget {
  const new({required this.taskId, required this.draft, super.key});

  final String taskId;
  final NewDocumentDraft draft;

  @override
  ConsumerState<NewDocumentSheet> createState() => _NewDocumentSheetState();
}

class _NewDocumentSheetState extends ConsumerState<NewDocumentSheet> {
  NewDocumentDraft get _draft => widget.draft;

  @override
  void initState() {
    super.initState();
    _draft.addListener(_changed);
    _draft.title.addListener(_changed);
    _draft.request.addListener(_changed);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    // The draft outlives the form: a picker page is showing.
    _draft.removeListener(_changed);
    _draft.title.removeListener(_changed);
    _draft.request.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final hasTitle = _draft.title.text.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DesignSystemTextInput(
          key: NewDocumentSheetKeys.titleField,
          controller: _draft.title,
          label: messages.taskDocumentsTitleLabel,
          // Created already: a retry writes the text under this title.
          enabled: !_draft.busy && _draft.created == null,
          // In a sheet, as the fields below it are.
          filled: false,
          // Not again on the way back from a picker page.
          autofocus: _draft.title.text.isEmpty,
          textCapitalization: TextCapitalization.sentences,
        ),
        SizedBox(height: tokens.spacing.step4),
        if (_draft.skillId == null)
          ..._byHand(hasTitle)
        else
          ..._withSkill(hasTitle),
      ],
    );
  }

  List<Widget> _byHand(bool hasTitle) {
    final tokens = context.designTokens;
    final messages = context.messages;
    return [
      DocumentSkillField(
        skillId: null,
        writeYourself: true,
        enabled: !_draft.busy && _draft.created == null,
        onChanged: _chooseSkill,
      ),
      SizedBox(height: tokens.spacing.step4),
      // Keyed apart: the textarea keeps its first controller when reused.
      DesignSystemTextarea(
        key: const ValueKey('by-hand-text'),
        fieldKey: NewDocumentSheetKeys.textField,
        controller: _draft.text,
        label: messages.taskDocumentsTextLabel,
        hintText: messages.taskDocumentsTextHint,
        errorText: _draft.error,
        enabled: !_draft.busy,
        minLines: 10,
      ),
      SizedBox(height: tokens.spacing.step5),
      Align(
        alignment: Alignment.centerRight,
        child: DesignSystemButton(
          key: NewDocumentSheetKeys.save,
          label: messages.saveButton,
          isLoading: _draft.busy,
          onPressed: hasTitle && !_draft.busy ? _save : null,
        ),
      ),
    ];
  }

  List<Widget> _withSkill(bool hasTitle) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final profileId = ref.watch(subjectProfileIdProvider(widget.taskId)).value;
    // A failed Generate whose text was saved: the next one stores that text,
    // so what it was written from and with can no longer change.
    final draftSaved =
        ref
            .watch(proposedDocumentDraftSavedProvider(_draft.effect.key))
            .value ??
        false;
    final writing = watchDocumentWriting(
      ref,
      skillId: _draft.skillId,
      modelId: _draft.modelId,
      profileId: profileId,
    );
    final canGenerate =
        !_draft.busy &&
        hasTitle &&
        _draft.request.text.trim().isNotEmpty &&
        writing.skill != null &&
        (_draft.modelId != null || writing.defaultModelName != null);

    return [
      DocumentSkillField(
        skillId: _draft.skillId,
        writeYourself: true,
        enabled: !_draft.busy && !draftSaved,
        onChanged: _chooseSkill,
      ),
      SizedBox(height: tokens.spacing.step4),
      DesignSystemTextarea(
        key: const ValueKey('skill-request'),
        fieldKey: NewDocumentSheetKeys.requestField,
        controller: _draft.request,
        label: messages.taskDocumentsRequestLabel,
        hintText: messages.taskDocumentsRequestHint,
        errorText: _draft.error,
        enabled: !_draft.busy && !draftSaved,
      ),
      SizedBox(height: tokens.spacing.step4),
      DocumentWritingControls(
        taskId: widget.taskId,
        skillId: _draft.skillId,
        modelId: _draft.modelId,
        profileId: profileId,
        thinkingMode: _draft.thinkingMode,
        sources: _draft.sources ?? DocumentSource.values.toSet(),
        imageIds: _draft.imageIds,
        enabled: !_draft.busy,
        locked: draftSaved,
        onModelChanged: (id) => _draft.update(() {
          _draft.modelId = id;
          // Each model takes its own levels.
          _draft.thinkingMode = null;
        }),
        onThinkingModeChanged: (mode) =>
            _draft.update(() => _draft.thinkingMode = mode),
        onSourcesChanged: (next) => _draft.update(() => _draft.sources = next),
        onImagesChanged: (next) => _draft.update(() => _draft.imageIds = next),
      ),
      if (draftSaved) ...[
        SizedBox(height: tokens.spacing.step4),
        DesignSystemInlineCallout(
          icon: LottiIcons.info,
          tone: tokens.colors.aiCard.accent,
          text: messages.documentProposalDraftSaved,
        ),
      ],
      SizedBox(height: tokens.spacing.step5),
      Text(
        messages.documentProposalCostNote,
        style: tokens.typography.styles.others.caption.copyWith(
          color: tokens.colors.text.mediumEmphasis,
        ),
      ),
      SizedBox(height: tokens.spacing.step3),
      Align(
        alignment: Alignment.centerRight,
        child: DesignSystemButton(
          key: NewDocumentSheetKeys.generate,
          label: messages.documentProposalGenerate,
          isLoading: _draft.busy,
          onPressed: canGenerate
              ? () => _generate(
                  profileId,
                  imageIds: documentWritingTakesImages(writing)
                      ? _draft.imageIds
                      : const {},
                  thinkingMode: documentWritingThinkingToSend(
                    writing,
                    _draft.thinkingMode,
                  ),
                )
              : null,
        ),
      ),
    ];
  }

  void _chooseSkill(String? id) => _draft.update(() {
    _draft.skillId = id;
    // Another skill may write with another model.
    _draft.thinkingMode = null;
    _draft.error = null;
  });

  /// Creates the document with the user's text and closes the sheet; a
  /// failure keeps it open with what the user typed, to try again.
  Future<void> _save() async {
    final messages = context.messages;
    final navigator = Navigator.of(context);
    final repository = ref.read(taskDocumentRepositoryProvider);
    final focus = ref.read(taskFocusControllerProvider(widget.taskId).notifier);
    _draft.update(() {
      _draft.busy = true;
      _draft.error = null;
    });
    String? error;
    final document =
        _draft.created ??
        await repository.create(
          taskId: widget.taskId,
          title: _draft.title.text.trim(),
        );
    if (document == null) {
      error = messages.saveFailedRetry;
    } else {
      if (_draft.created == null) {
        _draft.created = document;
        // The band mounts once the new link is read back; the page scrolls
        // there after the sheet closes.
        focus.publishDocumentsFocus();
      }
      // A document with no text yet has no version.
      if (_draft.text.text.isNotEmpty) {
        final result = await repository.writeVersion(
          documentId: document.id,
          markdown: _draft.text.text,
          author: TaskDocumentAuthor.user,
          baseVersionId: _draft.baseVersionId,
        );
        switch (result.status) {
          case TaskDocumentWriteStatus.written:
            break;
          case TaskDocumentWriteStatus.stale:
            // A version landed meanwhile: the text stays, and the next Save
            // is written over that version, which stays in the history.
            _draft.baseVersionId = (await repository.document(
              document.id,
            ))?.data.current?.id;
            error = messages.taskDocumentsStale;
          case TaskDocumentWriteStatus.missing:
          case TaskDocumentWriteStatus.failed:
            error = messages.saveFailedRetry;
        }
      }
    }
    if (!mounted) return;
    if (error == null) {
      navigator.pop();
      return;
    }
    _draft.update(() {
      _draft.busy = false;
      _draft.error = error;
    });
  }

  /// Writes the document with the chosen skill and closes the sheet; a
  /// failure keeps it open with what the user typed, to try again.
  Future<void> _generate(
    String? profileId, {
    required Set<String> imageIds,
    required GeminiThinkingMode? thinkingMode,
  }) async {
    final messages = context.messages;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final documents = ref.read(taskDocumentSourceProvider);
    final focus = ref.read(taskFocusControllerProvider(widget.taskId).notifier);
    final logger = ref.read(domainLoggerProvider);
    final sources = _draft.sources;
    _draft.update(() {
      _draft.busy = true;
      _draft.error = null;
      // Kept with the draft, so a retry after a failed save still shows the
      // level the text was written with, whatever the model row says by then.
      _draft.thinkingMode = thinkingMode;
    });
    String? documentId;
    try {
      final result = await applyProposedDocument(
        source: documents,
        generator: ref.read(taskDocumentGeneratorProvider),
        drafts: ref.read(proposedDocumentDraftsProvider),
        journalDb: ref.read(journalDbProvider),
        taskId: widget.taskId,
        args: {
          'newTitle': _draft.title.text,
          'request': _draft.request.text,
          'skillId': ?_draft.skillId,
          'modelId': ?_draft.modelId,
          'thinkingMode': ?thinkingMode?.name,
          'profileId': ?profileId,
          // Left out while every source is on: the call reads them all.
          if (sources != null)
            'sources': [for (final source in sources) source.name],
          if (imageIds.isNotEmpty) 'imageIds': imageIds.toList(),
        },
        effect: _draft.effect,
      );
      if (result.success) documentId = result.mutatedEntityId;
    } catch (error, stackTrace) {
      logger.error(
        LogDomain.agentWorkflow,
        error,
        stackTrace: stackTrace,
        subDomain: 'NewDocumentSheet',
        message: 'Writing a new document with a skill failed',
      );
    }
    // Closed meanwhile: the document is written, and nothing here is left
    // to show it or to close.
    if (!mounted) return;
    if (documentId == null || documents == null) {
      ref.invalidate(proposedDocumentDraftSavedProvider(_draft.effect.key));
      _draft.update(() {
        _draft.busy = false;
        _draft.error = messages.documentProposalFailed;
      });
      return;
    }
    focus.publishDocumentsFocus();
    showDocumentWrittenToast(
      messenger,
      messages,
      documents: documents,
      taskId: widget.taskId,
      documentId: documentId,
    );
    navigator.pop();
  }
}
