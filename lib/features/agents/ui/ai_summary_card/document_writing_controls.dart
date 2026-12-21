import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/model/task_document_source.dart';
import 'package:lotti/features/agents/state/task_document_source_provider.dart';
import 'package:lotti/features/ai/constants/provider_config.dart';
import 'package:lotti/features/ai/model/skill_document_draft.dart';
import 'package:lotti/features/ai/skills/document_skills.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:lotti/features/ai/state/settings/ai_config_by_type_controller.dart';
import 'package:lotti/features/ai/ui/image_generation/reference_image_selection_widget.dart';
import 'package:lotti/features/ai/ui/inference_profile_slot_field.dart';
import 'package:lotti/features/ai/ui/inference_profile_thinking_level_field.dart';
import 'package:lotti/features/ai/ui/settings/document_skills/document_skill_labels.dart';
import 'package:lotti/features/ai/util/image_processing_utils.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/components/selection/design_system_selection_row.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/modal/sheet_pages.dart';
import 'package:lotti/widgets/settings/settings_picker_field.dart';
import 'package:material_ui/material_ui.dart';

/// Keys of the [DocumentSkillField] and the [DocumentWritingControls], for
/// tests.
abstract final class DocumentWritingControlsKeys {
  static const skillField = Key('documentSkillField');
  static const writeYourself = Key('documentSkillWriteYourself');
  static Key skill(String id) => Key('documentSkill-$id');
  static Key source(DocumentSource source) =>
      Key('documentProposalSource-${source.name}');
  static Key image(String id) => Key('documentProposalImage-$id');
}

/// What a document will be written with, as the writing call resolves it:
/// the skill, and the model the user chose or else the default — the
/// skill's own model, else the high-end thinking model of profile
/// `profileId` (ADR 0187) — with where it runs and how hard it thinks.
///
/// `defaultThinkingMode` is the level the call uses when the user picks
/// none: the profile's own for its high-end slot, else null for the model
/// row's saved one.
typedef DocumentWriting = ({
  DocumentSkill? skill,
  AiConfigModel? model,
  AiConfigInferenceProvider? provider,
  String? defaultModelName,
  GeminiThinkingMode? defaultThinkingMode,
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
  final writer = model(modelId) ?? defaultModel;
  final provider = writer == null
      ? null
      : ref.watch(aiConfigByIdProvider(writer.inferenceProviderId)).value;
  // The profile's level belongs to the model of its high-end slot, wherever
  // the choice came from: a card names its model even when it is the default.
  // Any other model is its row, at its saved level.
  final usesProfileSlot =
      writer != null &&
      profile is AiConfigInferenceProfile &&
      writer.id == profile.thinkingHighEndModelId;
  return (
    skill: skill,
    model: writer,
    provider: provider is AiConfigInferenceProvider ? provider : null,
    defaultModelName: defaultModel?.name,
    defaultThinkingMode: usesProfileSlot
        ? profile.thinkingLevels[ProfileThinkingSlot.thinkingHighEnd]
        : null,
  );
}

/// The thinking levels [writing]'s model takes, none when Lotti does not set
/// its thinking.
List<GeminiThinkingMode> documentWritingThinkingLevels(
  DocumentWriting writing,
) {
  final model = writing.model;
  return model == null
      ? const []
      : thinkingLevelsFor(
          writing.provider?.inferenceProviderType,
          model.providerModelId,
        );
}

/// The thinking level the user chose, or null to leave the default — also
/// when [chosen] is not one [writing]'s model takes, as after the model
/// changed.
GeminiThinkingMode? documentWritingThinkingChoice(
  DocumentWriting writing,
  GeminiThinkingMode? chosen,
) => chosen != null && documentWritingThinkingLevels(writing).contains(chosen)
    ? chosen
    : null;

/// The level to write with, which a call records with its other choices: the
/// user's choice, else the profile's own for the high-end slot, else the model
/// row's saved level as it is now — so a saved draft keeps showing the level
/// it was written with, however the row changes after. Null where Lotti does
/// not set the model's thinking.
GeminiThinkingMode? documentWritingThinkingToSend(
  DocumentWriting writing,
  GeminiThinkingMode? chosen,
) => documentWritingThinkingLevels(writing).isEmpty
    ? null
    : documentWritingThinkingChoice(writing, chosen) ??
          writing.defaultThinkingMode ??
          writing.model?.geminiThinkingMode;

/// Whether [writing]'s model can be shown the task's images.
bool documentWritingTakesImages(DocumentWriting writing) =>
    writing.model?.inputModalities.contains(Modality.image) ?? false;

/// The writing skill a document is written with, as a field that opens the
/// library's skills to choose from (ADR 0187). With [writeYourself] the last
/// choice is to write the document by hand, which [skillId] null then shows;
/// otherwise null shows that no skill is chosen yet.
class DocumentSkillField extends ConsumerWidget {
  const new({
    required this.skillId,
    required this.onChanged,
    this.writeYourself = false,
    this.enabled = true,
    super.key,
  });

  final String? skillId;

  /// The chosen skill's id; null for writing it yourself.
  final ValueChanged<String?> onChanged;
  final bool writeYourself;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = context.messages;
    final skills = ref.watch(documentSkillsProvider).value ?? const [];
    final skill = skills.where((s) => s.id == skillId).firstOrNull;

    return SettingsPickerField(
      key: DocumentWritingControlsKeys.skillField,
      label: messages.documentProposalSkillLabel,
      valueText: skill != null
          ? documentSkillLabels(messages, skill).name
          : writeYourself
          ? messages.documentSkillWriteYourself
          : null,
      hintText: messages.documentProposalChooseSkill,
      enabled: enabled && skills.isNotEmpty,
      onTap: () => _choose(context, skills),
    );
  }

  Future<void> _choose(
    BuildContext context,
    List<DocumentSkill> skills,
  ) async {
    final messages = context.messages;
    // An empty id stands for writing it yourself: null is a dismissal.
    // The next page of a sheet it is in, or a sheet of its own.
    final chosen = await SheetPages.push<String>(
      context: context,
      title: messages.documentProposalSkillLabel,
      padding: EdgeInsets.zero,
      builder: (_, done) => SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final option in skills) _skillRow(done, messages, option),
            // Last: the skills are how the agent writes; this one is not.
            if (writeYourself)
              DesignSystemSelectionRow(
                key: DocumentWritingControlsKeys.writeYourself,
                title: messages.documentSkillWriteYourself,
                subtitle: messages.documentSkillWriteYourselfHint,
                type: DesignSystemSelectionRowType.singleSelect,
                selected: skillId == null,
                onTap: () => done(''),
              ),
          ],
        ),
      ),
    );
    if (chosen == null) return;
    onChanged(chosen.isEmpty ? null : chosen);
  }

  Widget _skillRow(
    ValueChanged<String> done,
    AppLocalizations messages,
    DocumentSkill option,
  ) {
    final labels = documentSkillLabels(messages, option);
    return DesignSystemSelectionRow(
      key: DocumentWritingControlsKeys.skill(option.id),
      title: labels.name,
      subtitle: labels.when.isEmpty ? null : labels.when,
      type: DesignSystemSelectionRowType.singleSelect,
      selected: option.id == skillId,
      onTap: () => done(option.id),
    );
  }
}

/// What a new document is written with besides its skill — the model with
/// where it runs and, for a model whose thinking Lotti sets, how hard it
/// thinks, what besides the task it reads, and, for a model that
/// takes images, which of the task's images it is shown — shared by a
/// proposal's review card and the new-document sheet (ADR 0187, ADR 0188).
///
/// [locked] shows them as fixed: a saved draft was already written with
/// them. [sources] and [imageIds] are what is on; the callbacks hand back a
/// new choice.
class DocumentWritingControls extends ConsumerWidget {
  const new({
    required this.taskId,
    required this.skillId,
    required this.modelId,
    required this.profileId,
    required this.sources,
    required this.imageIds,
    required this.onModelChanged,
    required this.onThinkingModeChanged,
    required this.onSourcesChanged,
    required this.onImagesChanged,
    this.thinkingMode,
    this.enabled = true,
    this.locked = false,
    super.key,
  });

  final String taskId;
  final String? skillId;

  /// The model chosen for this document; null writes with the default.
  final String? modelId;
  final String? profileId;
  final Set<DocumentSource> sources;
  final Set<String> imageIds;
  final ValueChanged<String?> onModelChanged;

  /// The thinking level chosen for this document; null writes with the
  /// default. [onThinkingModeChanged] hands back a new choice.
  final GeminiThinkingMode? thinkingMode;
  final ValueChanged<GeminiThinkingMode> onThinkingModeChanged;
  final ValueChanged<Set<DocumentSource>> onSourcesChanged;
  final ValueChanged<Set<String>> onImagesChanged;
  final bool enabled;
  final bool locked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final writing = watchDocumentWriting(
      ref,
      skillId: skillId,
      modelId: modelId,
      profileId: profileId,
    );
    final defaultName = writing.defaultModelName;
    final model = writing.model;
    final provider = writing.provider;
    final runsWhere = provider != null
        ? ProviderConfig.runsOnThisDevice(provider)
              ? messages.documentProposalRunsLocally(provider.name)
              : messages.documentProposalRunsInCloud(provider.name)
        : null;
    final images = documentWritingTakesImages(writing)
        ? ref.watch(taskDocumentImagesProvider(taskId)).value ??
              const <JournalImage>[]
        : const <JournalImage>[];
    final offered = [
      DocumentSource.linkedTasks,
      DocumentSource.categoryKnowledge,
      DocumentSource.project,
      if (documentSkillUsesPullRequests(writing.skill?.skill.id ?? skillId))
        DocumentSource.pullRequests,
    ];
    final editable = enabled && !locked;
    final caption = tokens.typography.styles.others.caption.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Fixed while a call runs too: the model picker has no disabled
        // state of its own.
        if (!editable)
          SettingsPickerField(
            label: messages.documentSkillModelLabel,
            valueText: model?.name,
            hintText: messages.documentProposalChooseModel,
            helperText: runsWhere,
            enabled: false,
            onTap: () {},
          )
        else
          ModelSlotField(
            label: messages.documentSkillModelLabel,
            modelId: modelId,
            hintText: messages.documentProposalChooseModel,
            // The default is what will write it: shown as the value.
            fallbackValueText: defaultName == null
                ? null
                : messages.documentProposalDefaultModel(defaultName),
            helperText: runsWhere,
            filter: writesDocuments,
            required: defaultName == null,
            onModelSelected: onModelChanged,
          ),
        // Only for a model whose thinking Lotti sets. The card spaces it as
        // a field of its own, and eases it in or out when another model
        // changes whether there is one, so what follows does not jump.
        AnimatedSize(
          duration: MotionDurations.short4,
          alignment: Alignment.topCenter,
          child: documentWritingThinkingLevels(writing).isEmpty
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: EdgeInsets.only(top: tokens.spacing.step4),
                  child: ProfileThinkingLevelField(
                    modelId: model?.id,
                    level: documentWritingThinkingChoice(
                      writing,
                      thinkingMode,
                    ),
                    // The same snapshot Generate sends, not the field's own
                    // read of the model list.
                    defaultLevel:
                        writing.defaultThinkingMode ??
                        writing.model?.geminiThinkingMode,
                    enabled: editable,
                    inCard: true,
                    onChanged: onThinkingModeChanged,
                  ),
                ),
        ),
        SizedBox(height: tokens.spacing.step5),
        // Labelled as the fields above are.
        Text(
          messages.documentProposalSourcesLabel,
          style: tokens.typography.styles.subtitle.subtitle2.copyWith(
            color: tokens.colors.text.highEmphasis,
          ),
        ),
        SizedBox(height: tokens.spacing.step2),
        // A fact, not a choice: said, not offered as a chip.
        Text(
          messages.documentProposalSourcesAlways,
          style: caption,
        ),
        SizedBox(height: tokens.spacing.step3),
        Wrap(
          spacing: tokens.spacing.step3,
          runSpacing: tokens.spacing.step3,
          children: [
            for (final source in offered)
              _sourceChip(messages, source, editable: editable),
          ],
        ),
        if (images.isNotEmpty) ...[
          SizedBox(height: tokens.spacing.step4),
          Text(
            messages.documentProposalImagesHint(kMaxReferenceImages),
            style: caption,
          ),
          SizedBox(height: tokens.spacing.step2),
          Wrap(
            spacing: tokens.spacing.step3,
            runSpacing: tokens.spacing.step3,
            children: [
              for (final (index, image) in images.indexed)
                SizedBox.square(
                  dimension: ControlSizes.mediaThumbnail,
                  child: ReferenceImageTile(
                    key: DocumentWritingControlsKeys.image(image.meta.id),
                    image: image,
                    isSelected: imageIds.contains(image.meta.id),
                    canSelect:
                        editable &&
                        (imageIds.contains(image.meta.id) ||
                            imageIds.length < kMaxReferenceImages),
                    isFromLinkedTask: false,
                    semanticsLabel: messages.documentProposalImageLabel(
                      index + 1,
                    ),
                    onTap: () => onImagesChanged(
                      imageIds.contains(image.meta.id)
                          ? ({...imageIds}..remove(image.meta.id))
                          : {...imageIds, image.meta.id},
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _sourceChip(
    AppLocalizations messages,
    DocumentSource source, {
    required bool editable,
  }) {
    final on = sources.contains(source);
    return DesignSystemChip(
      key: DocumentWritingControlsKeys.source(source),
      label: switch (source) {
        DocumentSource.linkedTasks =>
          messages.documentProposalSourceLinkedTasks,
        DocumentSource.categoryKnowledge =>
          messages.documentProposalSourceCategoryKnowledge,
        DocumentSource.pullRequests =>
          messages.documentProposalSourcePullRequests,
        DocumentSource.project => messages.documentProposalSourceProject,
      },
      // Same width either way, so toggling never reflows the row.
      leadingIcon: on ? LottiIcons.confirm : LottiIcons.add,
      selected: on,
      onPressed: editable
          ? () => onSourcesChanged(
              on ? ({...sources}..remove(source)) : {...sources, source},
            )
          : null,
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
