import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/state/task_document_source_provider.dart';
import 'package:lotti/features/agents/state/unified_suggestion_providers.dart';
import 'package:lotti/features/ai/constants/provider_config.dart';
import 'package:lotti/features/ai/model/skill_document_draft.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/skills/document_skills.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:lotti/features/ai/state/settings/ai_config_by_type_controller.dart';
import 'package:lotti/features/ai/ui/inference_profile_slot_field.dart';
import 'package:lotti/features/ai/ui/settings/document_skills/document_skill_labels.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/callouts/design_system_inline_callout.dart';
import 'package:lotti/features/design_system/components/checkboxes/design_system_checkbox.dart';
import 'package:lotti/features/design_system/components/dropdowns/design_system_dropdown.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:material_ui/material_ui.dart';

/// Keys of the [DocumentProposalCard]'s controls, for tests.
abstract final class DocumentProposalCardKeys {
  static const generate = Key('documentProposalGenerate');
  static const dismiss = Key('documentProposalDismiss');
  static Key source(DocumentSource source) =>
      Key('documentProposalSource-${source.name}');
}

/// A document the task agent proposes, for the user to review before a
/// writing skill writes it (ADR 0187): its title and request, the skill and
/// model it will be written with, and what besides the task it is written
/// from — all changeable here. The model's line says whether the task leaves
/// the device. Only **Generate** starts the writing call, which can cost
/// money; there is no swipe, and Confirm all never reaches it. Once the
/// document is written, its toast offers to copy it.
class DocumentProposalCard extends ConsumerStatefulWidget {
  const new({required this.suggestion, super.key});

  final PendingSuggestion suggestion;

  @override
  ConsumerState<DocumentProposalCard> createState() =>
      _DocumentProposalCardState();
}

class _DocumentProposalCardState extends ConsumerState<DocumentProposalCard> {
  /// The skill the user chose here; null keeps the agent's guess.
  String? _skillId;

  /// The model the user chose here, for this document only; null writes
  /// with the default.
  String? _modelId;

  /// The sources the user left on; null keeps every one.
  Set<DocumentSource>? _sources;

  bool _busy = false;

  ChangeItem get _item => widget.suggestion.item;

  String? _arg(String key) {
    final value = _item.args[key];
    return value is String && value.isNotEmpty ? value : null;
  }

  String get _effectKey => _item.effectKeyIn(
    widget.suggestion.changeSet.id,
    widget.suggestion.itemIndex,
  );

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final ai = tokens.colors.aiCard;
    final messages = context.messages;

    final skills = ref.watch(documentSkillsProvider).value ?? const [];
    // A saved draft was written already: what it was written with is fixed,
    // and Generate only stores it.
    final draftSaved =
        ref.watch(proposedDocumentDraftSavedProvider(_effectKey)).value ??
        false;
    final skillId = draftSaved ? _arg('skillId') : _skillId ?? _arg('skillId');
    final skill = skills.where((s) => s.id == skillId).firstOrNull;

    // The default: the skill's own model, else the high-end model of the
    // profile the proposal was made under — as the writing call resolves it.
    final profileId = _arg('profileId');
    final profile = profileId == null
        ? null
        : ref.watch(aiConfigByIdProvider(profileId)).value;
    final defaultModelId =
        skill?.skill.preferredModelId ??
        (profile is AiConfigInferenceProfile
            ? profile.thinkingHighEndModelId
            : null);
    final defaultModel = defaultModelId == null
        ? null
        : ref.watch(aiConfigByIdProvider(defaultModelId)).value;
    final defaultName = defaultModel is AiConfigModel
        ? defaultModel.name
        : null;
    final chosenModelId = draftSaved ? _arg('modelId') : _modelId;
    final chosenModel = chosenModelId == null
        ? null
        : ref.watch(aiConfigByIdProvider(chosenModelId)).value;
    final modelName = chosenModel is AiConfigModel
        ? chosenModel.name
        : defaultName;
    final model = chosenModel is AiConfigModel
        ? chosenModel
        : defaultModel is AiConfigModel
        ? defaultModel
        : null;
    final provider = model == null
        ? null
        : ref.watch(aiConfigByIdProvider(model.inferenceProviderId)).value;
    // A saved draft was read from what its call was allowed.
    final sources = draftSaved
        ? switch (_item.args['sources']) {
            final List<dynamic> names => DocumentSource.fromNames(names),
            _ => DocumentSource.values.toSet(),
          }
        : _sources ?? DocumentSource.values.toSet();
    final offered = [
      DocumentSource.linkedTasks,
      DocumentSource.categoryKnowledge,
      if (skillId == skillPromptGenId) DocumentSource.pullRequests,
    ];
    final canGenerate =
        draftSaved ||
        (skill != null && (_modelId != null || defaultName != null));

    final outcomeUnknown =
        ref.watch(proposedDocumentOutcomeUnknownProvider(_effectKey)).value ??
        false;
    final request = _arg('request');

    return Container(
      margin: EdgeInsets.only(bottom: tokens.spacing.step4),
      padding: EdgeInsets.all(tokens.spacing.step4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(tokens.radii.m),
        border: Border.all(color: ai.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            messages.documentProposalCaption,
            style: tokens.typography.styles.others.caption.copyWith(
              color: ai.metaText,
            ),
          ),
          SizedBox(height: tokens.spacing.step1),
          Text(
            _arg('newTitle') ?? '',
            style: tokens.typography.styles.subtitle.subtitle2.copyWith(
              color: ai.titleText,
            ),
          ),
          if (request != null) ...[
            SizedBox(height: tokens.spacing.step2),
            Text(
              request,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: tokens.typography.styles.body.bodySmall.copyWith(
                color: ai.bodyText,
              ),
            ),
          ],
          SizedBox(height: tokens.spacing.step4),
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
            enabled: !_busy && !draftSaved,
            onItemPressed: (item) => setState(() => _skillId = item.id),
          ),
          SizedBox(height: tokens.spacing.step3),
          if (draftSaved)
            DesignSystemDropdown(
              label: messages.documentSkillModelLabel,
              inputLabel: modelName ?? messages.documentProposalChooseModel,
              items: const [],
              enabled: false,
            )
          else
            ModelSlotField(
              label: messages.documentSkillModelLabel,
              modelId: _modelId,
              hintText: defaultName == null
                  ? messages.documentProposalChooseModel
                  : messages.documentProposalDefaultModel(defaultName),
              filter: writesDocuments,
              required: defaultName == null,
              onModelSelected: (id) => setState(() => _modelId = id),
            ),
          if (provider is AiConfigInferenceProvider) ...[
            SizedBox(height: tokens.spacing.step1),
            Text(
              ProviderConfig.noApiKeyRequired.contains(
                    provider.inferenceProviderType,
                  )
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
              key: DocumentProposalCardKeys.source(source),
              value: sources.contains(source),
              label: switch (source) {
                DocumentSource.linkedTasks =>
                  messages.documentProposalSourceLinkedTasks,
                DocumentSource.categoryKnowledge =>
                  messages.documentProposalSourceCategoryKnowledge,
                DocumentSource.pullRequests =>
                  messages.documentProposalSourcePullRequests,
              },
              onChanged: _busy || draftSaved
                  ? null
                  : (on) => setState(
                      () => _sources = on ?? false
                          ? {...sources, source}
                          : ({...sources}..remove(source)),
                    ),
            ),
          ],
          if (draftSaved) ...[
            SizedBox(height: tokens.spacing.step3),
            DesignSystemInlineCallout(
              icon: LottiIcons.info,
              tone: ai.accent,
              text: messages.documentProposalDraftSaved,
            ),
          ],
          if (outcomeUnknown && !draftSaved) ...[
            SizedBox(height: tokens.spacing.step3),
            DesignSystemInlineCallout(
              icon: LottiIcons.warning,
              text: messages.documentProposalOutcomeUnknown,
            ),
          ],
          SizedBox(height: tokens.spacing.step4),
          if (!draftSaved) ...[
            Text(
              messages.documentProposalCostNote,
              style: tokens.typography.styles.others.caption.copyWith(
                color: ai.metaText,
              ),
            ),
            SizedBox(height: tokens.spacing.step3),
          ],
          Wrap(
            alignment: WrapAlignment.end,
            spacing: tokens.spacing.step3,
            runSpacing: tokens.spacing.step2,
            children: [
              DesignSystemButton(
                key: DocumentProposalCardKeys.dismiss,
                label: messages.documentProposalDismiss,
                variant: DesignSystemButtonVariant.quiet,
                onPressed: _busy ? null : _dismiss,
              ),
              DesignSystemButton(
                key: DocumentProposalCardKeys.generate,
                label: messages.documentProposalGenerate,
                isLoading: _busy,
                onPressed: canGenerate && !_busy
                    ? () => _generate(draftSaved: draftSaved)
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// The user's Generate: confirms the proposal with what they chose, which
  /// runs the writing call — or, with a draft saved already, stores it with
  /// what it was written with. A failure leaves the proposal here to try
  /// again. Everything used after the call is read before it: the user may
  /// leave the task while the writing runs.
  Future<void> _generate({required bool draftSaved}) async {
    final suggestion = widget.suggestion;
    final messages = context.messages;
    final messenger = ScaffoldMessenger.of(context);
    final service = ref.read(changeSetConfirmationServiceProvider);
    final notifications = ref.read(updateNotificationsProvider);
    final logger = ref.read(domainLoggerProvider);
    final documents = ref.read(taskDocumentSourceProvider);
    final sources = _sources;
    final choices = draftSaved
        ? null
        : {
            'skillId': _skillId ?? _arg('skillId'),
            'modelId': _modelId,
            // Left out while every source is on: the call reads them all.
            'sources': sources == null
                ? null
                : [for (final source in sources) source.name],
          };
    setState(() => _busy = true);
    var written = false;
    String? documentId;
    try {
      final result = await service.confirmItem(
        suggestion.changeSet,
        suggestion.itemIndex,
        choices: choices,
      );
      written = result.success;
      documentId = result.mutatedEntityId;
    } catch (error, stackTrace) {
      logger.error(
        LogDomain.agentWorkflow,
        error,
        stackTrace: stackTrace,
        subDomain: 'DocumentProposalCard',
        message: 'Generating a proposed document failed',
      );
    }
    notifications.notify({suggestion.changeSet.agentId});
    if (mounted) {
      ref
        ..invalidate(proposedDocumentOutcomeUnknownProvider(_effectKey))
        ..invalidate(proposedDocumentDraftSavedProvider(_effectKey));
    }
    if (!written) {
      messenger.showDesignSystemToast(
        tone: DesignSystemToastTone.error,
        title: messages.documentProposalFailed,
        clearQueue: true,
      );
    } else if (documents != null && documentId != null) {
      final taskId = suggestion.changeSet.taskId;
      final writtenId = documentId;
      messenger.showDesignSystemToast(
        tone: DesignSystemToastTone.success,
        title: messages.documentProposalWritten,
        clearQueue: true,
        action: ToastAction(
          label: messages.taskDocumentsCopy,
          onPressed: () async {
            final text = await documents.read(
              taskId: taskId,
              documentId: writtenId,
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
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _dismiss() async {
    final suggestion = widget.suggestion;
    final messages = context.messages;
    final messenger = ScaffoldMessenger.of(context);
    final service = ref.read(changeSetConfirmationServiceProvider);
    final notifications = ref.read(updateNotificationsProvider);
    final logger = ref.read(domainLoggerProvider);
    setState(() => _busy = true);
    var dismissed = false;
    try {
      dismissed = await service.rejectItem(
        suggestion.changeSet,
        suggestion.itemIndex,
      );
    } catch (error, stackTrace) {
      logger.error(
        LogDomain.agentWorkflow,
        error,
        stackTrace: stackTrace,
        subDomain: 'DocumentProposalCard',
        message: 'Dismissing a proposed document failed',
      );
    }
    notifications.notify({suggestion.changeSet.agentId});
    if (!dismissed) {
      messenger.showDesignSystemToast(
        tone: DesignSystemToastTone.error,
        title: messages.changeSetConfirmError,
        clearQueue: true,
      );
    }
    if (mounted) setState(() => _busy = false);
  }
}
