import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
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
import 'package:lotti/features/ai/ui/inference_profile_thinking_level_field.dart';
import 'package:lotti/features/ai/ui/settings/document_skills/document_skill_labels.dart';
import 'package:lotti/features/ai/ui/widgets/model_choice.dart';
import 'package:lotti/features/ai/util/image_processing_utils.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_item.dart';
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
  static const row = Key('documentWritingRow');
  static const skillField = Key('documentSkillField');
  static const modelField = Key('documentWritingModelField');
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
  String? defaultModelId,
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
    defaultModelId: defaultModel?.id,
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
/// library's skills to choose from (ADR 0187). A null [skillId] shows that none
/// is chosen yet.
class DocumentSkillField extends ConsumerWidget {
  const new({
    required this.skillId,
    required this.onChanged,
    super.key,
  });

  final String? skillId;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = context.messages;
    final skills = ref.watch(documentSkillsProvider).value ?? const [];
    final skill = skills.where((s) => s.id == skillId).firstOrNull;

    return SettingsPickerField(
      key: DocumentWritingControlsKeys.skillField,
      label: messages.documentProposalSkillLabel,
      valueText: skill == null
          ? null
          : documentSkillLabels(messages, skill).name,
      hintText: messages.documentProposalChooseSkill,
      enabled: skills.isNotEmpty,
      onTap: () => _choose(context, skills),
    );
  }

  Future<void> _choose(
    BuildContext context,
    List<DocumentSkill> skills,
  ) async {
    final messages = context.messages;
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
          ],
        ),
      ),
    );
    if (chosen != null) onChanged(chosen);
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

/// How the user wants one document written: the kind, the model, how hard it
/// thinks and what it reads. Held by the card or sheet that offers it, so the
/// pages it is changed on can come and go; every change notifies.
class DocumentWritingChoice extends ChangeNotifier {
  new({this.skillId, this.modelId, this.thinkingMode, this.sources});

  String? skillId;

  /// The model chosen for this document; null writes with the default.
  String? modelId;

  /// The thinking level chosen for the model on show; null keeps the default.
  GeminiThinkingMode? thinkingMode;

  /// What besides the task is read; null reads everything on offer.
  Set<DocumentSource>? sources;
  Set<String> imageIds = const {};

  /// Applies [change] and rebuilds whatever shows it.
  void update(VoidCallback change) {
    change();
    notifyListeners();
  }

  /// The choices as a writing call takes them, resolved as [writing] shows
  /// them; what stays at its default is null.
  Map<String, Object?> toArgs(
    DocumentWriting writing, {
    required String? profileId,
  }) => {
    'skillId': skillId,
    'modelId': modelId ?? writing.model?.id,
    'thinkingMode': documentWritingThinkingToSend(writing, thinkingMode)?.name,
    'profileId': profileId,
    'sources': sources?.map((source) => source.name).toList(),
    // Only a model that takes images is sent any.
    'imageIds': documentWritingTakesImages(writing) && imageIds.isNotEmpty
        ? imageIds.toList()
        : null,
  };
}

/// What the writing skill [skillId] can read besides the task.
List<DocumentSource> _offeredSources(String? skillId) => [
  DocumentSource.linkedTasks,
  DocumentSource.categoryKnowledge,
  DocumentSource.project,
  if (documentSkillUsesPullRequests(skillId)) DocumentSource.pullRequests,
];

/// How a document will be written, on one row: the model, and under it where
/// the task goes, the kind of document and how much is read. Tapping it opens
/// all of that to be changed ([DocumentWritingControls]) — the next page of the
/// sheet it is in, or a sheet of its own.
class DocumentWritingRow extends ConsumerWidget {
  const new({
    required this.taskId,
    required this.choice,
    required this.profileId,
    this.enabled = true,
    super.key,
  });

  final String taskId;
  final DocumentWritingChoice choice;
  final String? profileId;

  /// Off shows what it was written with, which can no longer change.
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final writing = watchDocumentWriting(
      ref,
      skillId: choice.skillId,
      modelId: choice.modelId,
      profileId: profileId,
    );
    final provider = writing.provider;
    final skill = writing.skill;
    final offered = _offeredSources(choice.skillId);
    final read = offered.where(choice.sources?.contains ?? (_) => true).length;
    final radius = BorderRadius.circular(tokens.radii.m);
    return Material(
      color: tokens.colors.surface.enabled,
      borderRadius: radius,
      child: InkWell(
        key: DocumentWritingControlsKeys.row,
        borderRadius: radius,
        onTap: enabled
            ? () => SheetPages.push<void>(
                context: context,
                title: messages.documentWritingHow,
                // The rows bring their own inset.
                padding: EdgeInsets.symmetric(vertical: tokens.spacing.step5),
                builder: (_, _) => DocumentWritingControls(
                  taskId: taskId,
                  choice: choice,
                  profileId: profileId,
                ),
              )
            : null,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: tokens.spacing.step4,
            vertical: tokens.spacing.step3,
          ),
          child: Row(
            spacing: tokens.spacing.step4,
            children: [
              Icon(
                provider == null
                    ? LottiIcons.aiSpark
                    : modelPlaceIcon(
                        runsOnThisDevice: ProviderConfig.runsOnThisDevice(
                          provider,
                        ),
                      ),
                size: IconSizes.m,
                color: tokens.colors.text.mediumEmphasis,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      switch (writing.model?.name) {
                        final name? => messages.documentWritingWriter(name),
                        null => messages.documentProposalChooseModel,
                      },
                      style: tokens.typography.styles.body.bodySmall.copyWith(
                        color: tokens.colors.text.highEmphasis,
                      ),
                    ),
                    Text(
                      toBeginningOfSentenceCase(
                        [
                          if (provider != null)
                            modelDestination(messages, provider),
                          if (skill == null)
                            messages.documentProposalChooseSkill
                          else
                            documentSkillLabels(messages, skill).name,
                          messages.documentWritingReads(read),
                        ].join(' · '),
                        messages.localeName,
                      ),
                      style: tokens.typography.styles.others.caption.copyWith(
                        color: tokens.colors.text.mediumEmphasis,
                      ),
                    ),
                  ],
                ),
              ),
              if (enabled)
                Icon(
                  LottiIcons.chevronRight,
                  size: IconSizes.m,
                  color: tokens.colors.text.mediumEmphasis,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Everything about how a document is written, to be changed: the model with
/// where the task goes, how hard it thinks where Lotti sets that, the kind of
/// document, what besides the task is read and, for a model that takes images,
/// which of the task's it is shown (ADR 0187, ADR 0188). A change holds at
/// once.
class DocumentWritingControls extends StatelessWidget {
  const new({
    required this.taskId,
    required this.choice,
    required this.profileId,
    super.key,
  });

  final String taskId;
  final DocumentWritingChoice choice;
  final String? profileId;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: choice,
    builder: (_, _) => Consumer(builder: _controls),
  );

  Widget _controls(BuildContext context, WidgetRef ref, Widget? _) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final writing = watchDocumentWriting(
      ref,
      skillId: choice.skillId,
      modelId: choice.modelId,
      profileId: profileId,
    );
    final model = writing.model;
    final provider = writing.provider;
    final images = documentWritingTakesImages(writing)
        ? ref.watch(taskDocumentImagesProvider(taskId)).value ??
              const <JournalImage>[]
        : const <JournalImage>[];
    final sources = choice.sources ?? DocumentSource.values.toSet();
    final caption = tokens.typography.styles.others.caption.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );

    // Everything on the edge the source rows keep for their own words.
    Widget inset(List<Widget> children) => Padding(
      padding: EdgeInsets.symmetric(
        horizontal: DesignSystemListItem.contentInset(
          tokens,
          DesignSystemListItemSize.medium,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        inset([
          SettingsPickerField(
            key: DocumentWritingControlsKeys.modelField,
            label: messages.modelChoiceWriter,
            valueText: model?.name,
            hintText: messages.documentProposalChooseModel,
            helperText: provider == null
                ? null
                : toBeginningOfSentenceCase(
                    modelDestination(messages, provider),
                    messages.localeName,
                  ),
            onTap: () async {
              final id = await showModelChoice(
                context,
                title: messages.modelChoiceWriter,
                selectedId: model?.id,
                usualId: writing.defaultModelId,
              );
              if (id == null) return;
              choice.update(() {
                choice
                  ..modelId = id
                  // Each model takes its own levels.
                  ..thinkingMode = null;
              });
            },
          ),
          // Only for a model whose thinking Lotti sets, and eased in or out when
          // another model changes whether there is one, so what follows does not
          // jump.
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
                        choice.thinkingMode,
                      ),
                      // The same snapshot the call is sent, not the field's own
                      // read of the model list.
                      defaultLevel:
                          writing.defaultThinkingMode ??
                          writing.model?.geminiThinkingMode,
                      inCard: true,
                      onChanged: (mode) =>
                          choice.update(() => choice.thinkingMode = mode),
                    ),
                  ),
          ),
          SizedBox(height: tokens.spacing.step4),
          DocumentSkillField(
            skillId: choice.skillId,
            onChanged: (id) => choice.update(() {
              choice
                ..skillId = id
                // Another skill may write with another model.
                ..thinkingMode = null;
            }),
          ),
          SizedBox(height: tokens.spacing.step5),
          // Labelled as the fields above are.
          Text(
            messages.documentProposalSourcesLabel,
            style: tokens.typography.styles.subtitle.subtitle2.copyWith(
              color: tokens.colors.text.highEmphasis,
            ),
          ),
          SizedBox(height: tokens.spacing.step1),
          // A fact, not a choice: said, not offered to be ticked.
          Text(messages.documentProposalSourcesAlways, style: caption),
        ]),
        for (final source in _offeredSources(choice.skillId))
          DesignSystemSelectionRow(
            key: DocumentWritingControlsKeys.source(source),
            title: switch (source) {
              DocumentSource.linkedTasks =>
                messages.documentProposalSourceLinkedTasks,
              DocumentSource.categoryKnowledge =>
                messages.documentProposalSourceCategoryKnowledge,
              DocumentSource.pullRequests =>
                messages.documentProposalSourcePullRequests,
              DocumentSource.project => messages.documentProposalSourceProject,
            },
            type: DesignSystemSelectionRowType.multiSelect,
            selected: sources.contains(source),
            onTap: () => choice.update(
              () => choice.sources = sources.contains(source)
                  ? ({...sources}..remove(source))
                  : {...sources, source},
            ),
          ),
        if (images.isNotEmpty)
          inset([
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
                      isSelected: choice.imageIds.contains(image.meta.id),
                      canSelect:
                          choice.imageIds.contains(image.meta.id) ||
                          choice.imageIds.length < kMaxReferenceImages,
                      isFromLinkedTask: false,
                      semanticsLabel: messages.documentProposalImageLabel(
                        index + 1,
                      ),
                      onTap: () => choice.update(
                        () => choice.imageIds =
                            choice.imageIds.contains(image.meta.id)
                            ? ({...choice.imageIds}..remove(image.meta.id))
                            : {...choice.imageIds, image.meta.id},
                      ),
                    ),
                  ),
              ],
            ),
          ]),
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
