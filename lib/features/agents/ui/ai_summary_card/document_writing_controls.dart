import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/agents/model/task_document_source.dart';
import 'package:lotti/features/ai/constants/provider_config.dart';
import 'package:lotti/features/ai/model/skill_document_draft.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/skills/document_skills.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:lotti/features/ai/state/settings/ai_config_by_type_controller.dart';
import 'package:lotti/features/ai/ui/inference_profile_slot_field.dart';
import 'package:lotti/features/ai/ui/settings/document_skills/document_skill_labels.dart';
import 'package:lotti/features/design_system/components/checkboxes/design_system_checkbox.dart';
import 'package:lotti/features/design_system/components/dropdowns/design_system_dropdown.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Keys of the [DocumentWritingControls], for tests.
abstract final class DocumentWritingControlsKeys {
  static Key source(DocumentSource source) =>
      Key('documentProposalSource-${source.name}');
}

/// What a document will be written with, as the writing call resolves it:
/// the skill, and the model the user chose or else the default — the
/// skill's own model, else the high-end thinking model of profile
/// `profileId` (ADR 0187).
typedef DocumentWriting = ({
  DocumentSkill? skill,
  AiConfigModel? model,
  String? defaultModelName,
});

/// Reads the [DocumentWriting] of [skillId] with [modelId] chosen (null for
/// the default) under [profileId], watching what it depends on.
DocumentWriting watchDocumentWriting(
  WidgetRef ref, {
  required String? skillId,
  required String? modelId,
  required String? profileId,
}) {
  final skills = ref.watch(documentSkillsProvider).value ?? const [];
  final skill = skills.where((s) => s.id == skillId).firstOrNull;
  final profile = profileId == null
      ? null
      : ref.watch(aiConfigByIdProvider(profileId)).value;
  final defaultModelId =
      skill?.skill.preferredModelId ??
      (profile is AiConfigInferenceProfile
          ? profile.thinkingHighEndModelId
          : null);
  AiConfigModel? model(String? id) =>
      switch (id == null ? null : ref.watch(aiConfigByIdProvider(id)).value) {
        final AiConfigModel found => found,
        _ => null,
      };
  final defaultModel = model(defaultModelId);
  return (
    skill: skill,
    model: model(modelId) ?? defaultModel,
    defaultModelName: defaultModel?.name,
  );
}

/// The choices a new document is written with — the writing skill, the
/// model with where it runs, and what besides the task it reads — shared by
/// a proposal's review card and the new-document sheet (ADR 0187, ADR 0188).
///
/// [locked] shows them as fixed: a saved draft was already written with
/// them. [sources] is what is on; the callbacks hand back a new choice.
class DocumentWritingControls extends ConsumerWidget {
  const new({
    required this.skillId,
    required this.modelId,
    required this.profileId,
    required this.sources,
    required this.onSkillChanged,
    required this.onModelChanged,
    required this.onSourcesChanged,
    this.enabled = true,
    this.locked = false,
    super.key,
  });

  final String? skillId;

  /// The model chosen for this document; null writes with the default.
  final String? modelId;
  final String? profileId;
  final Set<DocumentSource> sources;
  final ValueChanged<String> onSkillChanged;
  final ValueChanged<String?> onModelChanged;
  final ValueChanged<Set<DocumentSource>> onSourcesChanged;
  final bool enabled;
  final bool locked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final ai = tokens.colors.aiCard;
    final messages = context.messages;
    final skills = ref.watch(documentSkillsProvider).value ?? const [];
    final writing = watchDocumentWriting(
      ref,
      skillId: skillId,
      modelId: modelId,
      profileId: profileId,
    );
    final skill = writing.skill;
    final defaultName = writing.defaultModelName;
    final model = writing.model;
    final provider = model == null
        ? null
        : ref.watch(aiConfigByIdProvider(model.inferenceProviderId)).value;
    final offered = [
      DocumentSource.linkedTasks,
      DocumentSource.categoryKnowledge,
      if (skillId == skillPromptGenId) DocumentSource.pullRequests,
    ];
    final editable = enabled && !locked;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DesignSystemDropdown(
          label: messages.documentProposalSkillLabel,
          inputLabel: skill == null
              ? messages.documentProposalChooseSkill
              : documentSkillLabels(messages, skill).name,
          items: [
            for (final option in skills)
              DesignSystemDropdownItem(
                id: option.id,
                label: documentSkillLabels(messages, option).name,
                selected: option.id == skillId,
              ),
          ],
          enabled: editable,
          onItemPressed: (item) => onSkillChanged(item.id),
        ),
        SizedBox(height: tokens.spacing.step3),
        // Fixed while a call runs too: the model picker has no disabled
        // state of its own.
        if (!editable)
          DesignSystemDropdown(
            label: messages.documentSkillModelLabel,
            inputLabel: model?.name ?? messages.documentProposalChooseModel,
            items: const [],
            enabled: false,
          )
        else
          ModelSlotField(
            label: messages.documentSkillModelLabel,
            modelId: modelId,
            hintText: defaultName == null
                ? messages.documentProposalChooseModel
                : messages.documentProposalDefaultModel(defaultName),
            filter: writesDocuments,
            required: defaultName == null,
            onModelSelected: onModelChanged,
          ),
        if (provider is AiConfigInferenceProvider) ...[
          SizedBox(height: tokens.spacing.step1),
          Text(
            ProviderConfig.runsOnThisDevice(provider)
                ? messages.documentProposalRunsLocally(provider.name)
                : messages.documentProposalRunsInCloud(provider.name),
            style: tokens.typography.styles.others.caption.copyWith(
              color: ai.metaText,
            ),
          ),
        ],
        SizedBox(height: tokens.spacing.step3),
        Text(
          messages.documentProposalSourcesLabel,
          style: tokens.typography.styles.others.caption.copyWith(
            color: ai.metaText,
          ),
        ),
        SizedBox(height: tokens.spacing.step1),
        Text(
          messages.documentProposalSourceTask,
          style: tokens.typography.styles.body.bodySmall.copyWith(
            color: ai.bodyText,
          ),
        ),
        for (final source in offered) ...[
          SizedBox(height: tokens.spacing.step2),
          DesignSystemCheckbox(
            key: DocumentWritingControlsKeys.source(source),
            value: sources.contains(source),
            label: switch (source) {
              DocumentSource.linkedTasks =>
                messages.documentProposalSourceLinkedTasks,
              DocumentSource.categoryKnowledge =>
                messages.documentProposalSourceCategoryKnowledge,
              DocumentSource.pullRequests =>
                messages.documentProposalSourcePullRequests,
            },
            onChanged: editable
                ? (on) => onSourcesChanged(
                    on ?? false
                        ? {...sources, source}
                        : ({...sources}..remove(source)),
                  )
                : null,
          ),
        ],
      ],
    );
  }
}

/// Says document [documentId] of task [taskId] is written, with an action
/// that copies its text as it reads then (ADR 0188).
void showDocumentWrittenToast(
  ScaffoldMessengerState messenger,
  AppLocalizations messages, {
  required TaskDocumentSource documents,
  required String taskId,
  required String documentId,
}) {
  messenger.showDesignSystemToast(
    tone: DesignSystemToastTone.success,
    title: messages.documentProposalWritten,
    clearQueue: true,
    action: ToastAction(
      label: messages.taskDocumentsCopy,
      onPressed: () async {
        final text = await documents.read(
          taskId: taskId,
          documentId: documentId,
        );
        if (text == null) return;
        await Clipboard.setData(ClipboardData(text: text.markdown));
        messenger.showDesignSystemToast(
          tone: DesignSystemToastTone.success,
          title: messages.taskDocumentsCopied,
          duration: const Duration(seconds: 2),
          replaceCurrent: true,
        );
      },
    ),
  );
}
