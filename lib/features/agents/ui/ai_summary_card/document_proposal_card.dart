import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/agents/query/query_chat_controller.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/state/task_document_source_provider.dart';
import 'package:lotti/features/agents/state/unified_suggestion_providers.dart';
import 'package:lotti/features/agents/tools/agent_tool_executor.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/document_writing_controls.dart';
import 'package:lotti/features/ai/model/skill_document_draft.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/callouts/design_system_inline_callout.dart';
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
  static const discuss = Key('documentProposalDiscuss');
  static Key source(DocumentSource source) =>
      DocumentWritingControlsKeys.source(source);
}

/// A document the task agent proposes, for the user to review before a
/// writing skill writes it (ADR 0187): its title and request, the skill and
/// model it will be written with, what besides the task it is written
/// from, and — for a model that takes images — which of the task's images
/// it is shown; all changeable here. The model's line says whether the task leaves
/// the device. Only **Generate** starts the writing call, which can cost
/// money; there is no swipe, and Confirm all never reaches it. Once the
/// document is written, its toast offers to copy it.
///
/// While the task chat is on, **Discuss** opens it about this document, so
/// what is unclear is settled before anything is written (ADR 0237).
///
/// The same card reviews a proposal in a task chat's answer
/// ([DocumentProposalCard.decidedBy]), decided through the chat's own
/// confirmation (ADR 0190).
class DocumentProposalCard extends ConsumerStatefulWidget {
  /// A proposal on the task's card, decided through
  /// `changeSetConfirmationServiceProvider`.
  new({required PendingSuggestion suggestion, super.key})
    : item = suggestion.item,
      taskId = suggestion.changeSet.taskId,
      effectKey = suggestion.item.effectKeyIn(
        suggestion.changeSet.id,
        suggestion.itemIndex,
      ),
      onGenerate = ((ref, choices) async {
        // Read before the call: the user may leave the task meanwhile.
        final service = ref.read(changeSetConfirmationServiceProvider);
        final notifications = ref.read(updateNotificationsProvider);
        try {
          return await service.confirmItem(
            suggestion.changeSet,
            suggestion.itemIndex,
            choices: choices,
          );
        } finally {
          notifications.notify({suggestion.changeSet.agentId});
        }
      }),
      onDismiss = ((ref) async {
        final service = ref.read(changeSetConfirmationServiceProvider);
        final notifications = ref.read(updateNotificationsProvider);
        try {
          return await service.rejectItem(
            suggestion.changeSet,
            suggestion.itemIndex,
          );
        } finally {
          notifications.notify({suggestion.changeSet.agentId});
        }
      }),
      onDiscuss = ((ref, {required title, required message}) async {
        final scope = QueryScope(
          kind: QueryScopeKind.task,
          id: suggestion.changeSet.taskId,
        );
        ref.read(queryPaneOpenProvider(scope).notifier).open = true;
        await ref
            .read(
              queryChatControllerProvider((
                agentId: suggestion.changeSet.agentId,
                scope: scope,
              )).notifier,
            )
            .discuss(suggestion.item, title: title, message: message);
      });

  /// A proposal decided by [onGenerate] and [onDismiss] — a chat answer's.
  const new decidedBy({
    required this.item,
    required this.taskId,
    required this.effectKey,
    required this.onGenerate,
    required this.onDismiss,
    super.key,
  }) : onDiscuss = null;

  final ChangeItem item;
  final String taskId;

  /// The key of the proposal's effect, under which its draft is saved.
  final String effectKey;

  /// Confirms the proposal with the user's choices — null for a saved
  /// draft, which was written with them already.
  final Future<ToolExecutionResult> Function(
    WidgetRef ref,
    Map<String, dynamic>? choices,
  )
  onGenerate;

  /// Rejects the proposal; whether it was.
  final Future<bool> Function(WidgetRef ref) onDismiss;

  /// Opens the task chat about the proposal, called `title` there, with
  /// `message` as the user's first words; null in the chat itself.
  final Future<void> Function(
    WidgetRef ref, {
    required String title,
    required String message,
  })?
  onDiscuss;

  @override
  ConsumerState<DocumentProposalCard> createState() =>
      _DocumentProposalCardState();
}

class _DocumentProposalCardState extends ConsumerState<DocumentProposalCard> {
  /// The skill the user chose here; null keeps the agent's guess.
  String? _skillId;

  /// The model the user chose here, for this document only; null writes
  /// with the default displayed when Generate is pressed.
  String? _modelId;

  /// The thinking level the user chose here, for the model on show; null
  /// writes with the default level.
  GeminiThinkingMode? _thinkingMode;

  /// The sources the user left on; null keeps every one.
  Set<DocumentSource>? _sources;

  /// The task images the user chose to show a model that takes images.
  Set<String> _imageIds = const {};

  bool _busy = false;

  ChangeItem get _item => widget.item;

  String? _arg(String key) {
    final value = _item.args[key];
    return value is String && value.isNotEmpty ? value : null;
  }

  String get _effectKey => widget.effectKey;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final ai = tokens.colors.aiCard;
    final messages = context.messages;

    // A saved draft was written already: what it was written with is fixed,
    // and Generate only stores it.
    final saved = ref.watch(proposedDocumentDraftSavedProvider(_effectKey));
    final outcome = ref.watch(
      proposedDocumentOutcomeUnknownProvider(_effectKey),
    );
    final draftSaved = saved.value ?? false;
    final skillId = draftSaved ? _arg('skillId') : _skillId ?? _arg('skillId');
    // A chat's proposal names no profile: the task's own is the default.
    final profileId =
        _arg('profileId') ??
        ref.watch(subjectProfileIdProvider(widget.taskId)).value;
    final modelId = draftSaved ? _arg('modelId') : _modelId;
    final savedThinkingMode = GeminiThinkingMode.values
        .asNameMap()[_arg('thinkingMode')];
    final writing = watchDocumentWriting(
      ref,
      skillId: skillId,
      modelId: modelId,
      profileId: profileId,
    );
    // A saved draft was read from what its call was allowed.
    final sources = draftSaved
        ? switch (_item.args['sources']) {
            final List<dynamic> names => DocumentSource.fromNames(names),
            _ => DocumentSource.values.toSet(),
          }
        : _sources ?? DocumentSource.values.toSet();
    final imageIds = draftSaved
        ? switch (_item.args['imageIds']) {
            final List<dynamic> ids => ids.whereType<String>().toSet(),
            _ => const <String>{},
          }
        : _imageIds;
    // Keep the card visible during a refresh, but never start a paid
    // retry on stale, missing or failed recovery reads.
    final reading = saved.isLoading || outcome.isLoading;
    final readFailed = saved.hasError || outcome.hasError;
    final resolvedModelId = modelId ?? writing.model?.id;
    final canGenerate =
        !reading &&
        !readFailed &&
        (draftSaved || (writing.skill != null && resolvedModelId != null));
    final outcomeUnknown = outcome.value ?? false;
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
          SizedBox(height: tokens.spacing.step5),
          DocumentSkillField(
            skillId: skillId,
            enabled: !_busy && !draftSaved,
            onChanged: (id) => setState(() {
              _skillId = id;
              // Another skill may write with another model.
              _thinkingMode = null;
            }),
          ),
          SizedBox(height: tokens.spacing.step4),
          DocumentWritingControls(
            taskId: widget.taskId,
            skillId: skillId,
            modelId: modelId,
            profileId: profileId,
            thinkingMode: draftSaved ? savedThinkingMode : _thinkingMode,
            sources: sources,
            imageIds: imageIds,
            enabled: !_busy,
            locked: draftSaved,
            onModelChanged: (id) => setState(() {
              _modelId = id;
              // Each model takes its own levels.
              _thinkingMode = null;
            }),
            onThinkingModeChanged: (mode) =>
                setState(() => _thinkingMode = mode),
            onSourcesChanged: (next) => setState(() => _sources = next),
            onImagesChanged: (next) => setState(() => _imageIds = next),
          ),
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
          SizedBox(height: tokens.spacing.step5),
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
              if (widget.onDiscuss != null &&
                  !draftSaved &&
                  ref.watch(queryChatEnabledProvider))
                DesignSystemButton(
                  key: DocumentProposalCardKeys.discuss,
                  label: messages.documentProposalDiscuss,
                  leadingIcon: LottiIcons.chat,
                  variant: DesignSystemButtonVariant.quiet,
                  onPressed: _busy ? null : _discuss,
                ),
              if (readFailed && !reading)
                DesignSystemButton(
                  label: messages.aiSummaryRetry,
                  variant: DesignSystemButtonVariant.quiet,
                  onPressed: _busy ? null : _refreshRecovery,
                ),
              DesignSystemButton(
                key: DocumentProposalCardKeys.generate,
                label: messages.documentProposalGenerate,
                isLoading: _busy,
                onPressed: canGenerate && !_busy
                    ? () => _generate(
                        choices: draftSaved
                            ? null
                            : {
                                'skillId': skillId,
                                'modelId': resolvedModelId,
                                'thinkingMode': documentWritingThinkingToSend(
                                  writing,
                                  _thinkingMode,
                                )?.name,
                                'profileId': profileId,
                                'sources': _sources
                                    ?.map((source) => source.name)
                                    .toList(),
                                // Only a model that takes images is sent any.
                                'imageIds':
                                    documentWritingTakesImages(writing) &&
                                        _imageIds.isNotEmpty
                                    ? _imageIds.toList()
                                    : null,
                              },
                      )
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Retry only the local reads. A writing call still needs Generate.
  void _refreshRecovery() {
    ref
      ..invalidate(proposedDocumentOutcomeUnknownProvider(_effectKey))
      ..invalidate(proposedDocumentDraftSavedProvider(_effectKey));
  }

  /// The user's Generate: confirms the proposal with what they chose, which
  /// runs the writing call — or, with a draft saved already, stores it with
  /// what it was written with. A failure leaves the proposal here to try
  /// again. Everything used after the call is read before it: the user may
  /// leave the task while the writing runs.
  Future<void> _generate({required Map<String, Object?>? choices}) async {
    final messages = context.messages;
    final messenger = ScaffoldMessenger.of(context);
    final logger = ref.read(domainLoggerProvider);
    final documents = ref.read(taskDocumentSourceProvider);
    setState(() => _busy = true);
    var written = false;
    String? documentId;
    try {
      final result = await widget.onGenerate(ref, choices);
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
    if (mounted) _refreshRecovery();
    if (!written) {
      messenger.showDesignSystemToast(
        tone: DesignSystemToastTone.error,
        title: messages.documentProposalFailed,
        clearQueue: true,
      );
    } else if (documents != null && documentId != null) {
      showDocumentWrittenToast(
        messenger,
        messages,
        documents: documents,
        taskId: widget.taskId,
        documentId: documentId,
      );
    }
    if (mounted) setState(() => _busy = false);
  }

  /// The chat shows its own progress and failures; only one that could not
  /// be opened is told here.
  Future<void> _discuss() async {
    final messages = context.messages;
    final messenger = ScaffoldMessenger.of(context);
    final logger = ref.read(domainLoggerProvider);
    final title = _arg('newTitle') ?? '';
    try {
      await widget.onDiscuss!(
        ref,
        title: title.length > 80 ? title.substring(0, 80) : title,
        message: messages.documentProposalDiscussMessage(title),
      );
    } catch (error, stackTrace) {
      logger.error(
        LogDomain.agentWorkflow,
        error,
        stackTrace: stackTrace,
        subDomain: 'DocumentProposalCard',
        message: 'Opening the chat about a proposed document failed',
      );
      messenger.showDesignSystemToast(
        tone: DesignSystemToastTone.error,
        title: messages.commonError,
        clearQueue: true,
      );
    }
  }

  Future<void> _dismiss() async {
    final messages = context.messages;
    final messenger = ScaffoldMessenger.of(context);
    final logger = ref.read(domainLoggerProvider);
    setState(() => _busy = true);
    var dismissed = false;
    try {
      dismissed = await widget.onDismiss(ref);
    } catch (error, stackTrace) {
      logger.error(
        LogDomain.agentWorkflow,
        error,
        stackTrace: stackTrace,
        subDomain: 'DocumentProposalCard',
        message: 'Dismissing a proposed document failed',
      );
    }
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
