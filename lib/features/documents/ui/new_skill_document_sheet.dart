import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/state/task_document_source_provider.dart';
import 'package:lotti/features/agents/tools/change_effect.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/document_writing_controls.dart';
import 'package:lotti/features/agents/workflow/proposed_document_handler.dart';
import 'package:lotti/features/ai/model/skill_document_draft.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/callouts/design_system_inline_callout.dart';
import 'package:lotti/features/design_system/components/inputs/design_system_text_input.dart';
import 'package:lotti/features/design_system/components/textareas/design_system_textarea.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/task_focus_controller.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

/// Keys the tests find the sheet's controls by.
abstract final class NewSkillDocumentSheetKeys {
  static const titleField = Key('new-skill-document-title');
  static const requestField = Key('new-skill-document-request');
  static const generate = Key('new-skill-document-generate');
}

/// Opens the sheet that writes a new document on task [taskId] with a
/// writing skill.
Future<void> showNewSkillDocumentSheet(
  BuildContext context, {
  required String taskId,
}) => ModalUtils.showSinglePageModal<void>(
  context: context,
  title: context.messages.taskDocumentsSkillAction,
  padding: EdgeInsets.all(context.designTokens.spacing.step5),
  builder: (_) => NewSkillDocumentSheet(taskId: taskId),
);

/// A new document the user asks for themselves (ADR 0190): its title, what
/// it should cover, and the skill, model and sources it is written with — as
/// on a proposal's review card, and with the same writing call
/// ([applyProposedDocument]). The user is here, so Generate writes it at
/// once, on a task with an agent or without one.
///
/// The sheet holds one effect key while it is open: a Generate that fails
/// after its text was saved stores that text on the next try, rather than
/// paying for the call again.
class NewSkillDocumentSheet extends ConsumerStatefulWidget {
  const new({required this.taskId, super.key});

  final String taskId;

  @override
  ConsumerState<NewSkillDocumentSheet> createState() =>
      _NewSkillDocumentSheetState();
}

class _NewSkillDocumentSheetState extends ConsumerState<NewSkillDocumentSheet> {
  final _title = TextEditingController();
  final _request = TextEditingController();
  final _effect = ChangeEffect(key: 'document-sheet:${const Uuid().v4()}');
  String? _skillId;
  String? _modelId;
  Set<DocumentSource>? _sources;
  bool _busy = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _title.addListener(_changed);
    _request.addListener(_changed);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _title.dispose();
    _request.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final profileId = ref.watch(subjectProfileIdProvider(widget.taskId)).value;
    // A failed Generate whose text was saved: the next one stores that text,
    // so what it was written from and with can no longer change.
    final draftSaved =
        ref.watch(proposedDocumentDraftSavedProvider(_effect.key)).value ??
        false;
    final writing = watchDocumentWriting(
      ref,
      skillId: _skillId,
      modelId: _modelId,
      profileId: profileId,
    );
    final canGenerate =
        !_busy &&
        _title.text.trim().isNotEmpty &&
        _request.text.trim().isNotEmpty &&
        writing.skill != null &&
        (_modelId != null || writing.defaultModelName != null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DesignSystemTextInput(
          key: NewSkillDocumentSheetKeys.titleField,
          controller: _title,
          label: messages.taskDocumentsTitleLabel,
          enabled: !_busy,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
        ),
        SizedBox(height: tokens.spacing.step4),
        DesignSystemTextarea(
          fieldKey: NewSkillDocumentSheetKeys.requestField,
          controller: _request,
          label: messages.taskDocumentsRequestLabel,
          hintText: messages.taskDocumentsRequestHint,
          errorText: _failed ? messages.documentProposalFailed : null,
          enabled: !_busy && !draftSaved,
        ),
        SizedBox(height: tokens.spacing.step4),
        DocumentWritingControls(
          skillId: _skillId,
          modelId: _modelId,
          profileId: profileId,
          sources: _sources ?? DocumentSource.values.toSet(),
          enabled: !_busy,
          locked: draftSaved,
          onSkillChanged: (id) => setState(() => _skillId = id),
          onModelChanged: (id) => setState(() => _modelId = id),
          onSourcesChanged: (next) => setState(() => _sources = next),
        ),
        if (draftSaved) ...[
          SizedBox(height: tokens.spacing.step3),
          DesignSystemInlineCallout(
            icon: LottiIcons.info,
            tone: tokens.colors.aiCard.accent,
            text: messages.documentProposalDraftSaved,
          ),
        ],
        SizedBox(height: tokens.spacing.step4),
        Text(
          messages.documentProposalCostNote,
          style: tokens.typography.styles.others.caption.copyWith(
            color: tokens.colors.aiCard.metaText,
          ),
        ),
        SizedBox(height: tokens.spacing.step4),
        Align(
          alignment: Alignment.centerRight,
          child: DesignSystemButton(
            key: NewSkillDocumentSheetKeys.generate,
            label: messages.documentProposalGenerate,
            isLoading: _busy,
            onPressed: canGenerate ? () => _generate(profileId) : null,
          ),
        ),
      ],
    );
  }

  /// Writes the document and closes the sheet; a failure keeps it open with
  /// what the user typed, to try again.
  Future<void> _generate(String? profileId) async {
    final messages = context.messages;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final documents = ref.read(taskDocumentSourceProvider);
    final focus = ref.read(taskFocusControllerProvider(widget.taskId).notifier);
    final sources = _sources;
    setState(() {
      _busy = true;
      _failed = false;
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
          'newTitle': _title.text,
          'request': _request.text,
          'skillId': ?_skillId,
          'modelId': ?_modelId,
          'profileId': ?profileId,
          // Left out while every source is on: the call reads them all.
          if (sources != null)
            'sources': [for (final source in sources) source.name],
        },
        effect: _effect,
      );
      if (result.success) documentId = result.mutatedEntityId;
    } catch (error, stackTrace) {
      ref
          .read(domainLoggerProvider)
          .error(
            LogDomain.agentWorkflow,
            error,
            stackTrace: stackTrace,
            subDomain: 'NewSkillDocumentSheet',
            message: 'Writing a new document with a skill failed',
          );
    }
    // Closed meanwhile: the document is written, and nothing here is left
    // to show it or to close.
    if (!mounted) return;
    if (documentId == null || documents == null) {
      ref.invalidate(proposedDocumentDraftSavedProvider(_effect.key));
      setState(() {
        _busy = false;
        _failed = true;
      });
      return;
    }
    // The band mounts once the new link is read back; the page scrolls
    // there after the sheet closes.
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
