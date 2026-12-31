import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/constants/provider_config.dart';
import 'package:lotti/features/ai/skills/document_skills.dart';
import 'package:lotti/features/ai/speech/installed_speech_models_provider.dart';
import 'package:lotti/features/ai/state/settings/ai_config_by_type_controller.dart';
import 'package:lotti/features/design_system/components/search/design_system_search.dart';
import 'package:lotti/features/design_system/components/selection/design_system_selection_row.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/modal/sheet_pages.dart';
import 'package:material_ui/material_ui.dart';

/// Keys the tests find a model choice by.
abstract final class ModelChoiceKeys {
  static const line = Key('model-choice-line');
  static const search = Key('model-choice-search');
  static Key model(String id) => Key('model-choice-$id');
}

/// Where what is written goes: "sent to Mistral", or that nothing leaves the
/// device. Lowercase, for the middle of a line.
String modelDestination(
  AppLocalizations messages,
  AiConfigInferenceProvider provider,
) => ProviderConfig.runsOnThisDevice(provider)
    ? messages.modelChoiceRunsHere
    : messages.modelChoiceSentTo(provider.name);

/// The sign for where a model runs: a phone, or the cloud.
IconData modelPlaceIcon({required bool runsOnThisDevice}) =>
    runsOnThisDevice ? LottiIcons.phone : LottiIcons.cloud;

/// Lets the user pick the model for one job, all in one list: the ones that run
/// on this device first, then the ones in the cloud, each saying where the
/// words go. The next page of the sheet [context] is in, or a sheet of its own.
/// Completes with the model's row id, or null when nothing was picked.
Future<String?> showModelChoice(
  BuildContext context, {
  required String title,
  required String? selectedId,
  String? usualId,
}) => SheetPages.push<String>(
  context: context,
  title: title,
  padding: EdgeInsets.zero,
  builder: (_, done) => ModelChoiceList(
    selectedId: selectedId,
    usualId: usualId,
    onChosen: done,
  ),
);

/// The list [showModelChoice] shows. Longer than [searchFrom] models it can be
/// searched.
class ModelChoiceList extends ConsumerStatefulWidget {
  const new({
    required this.selectedId,
    required this.onChosen,
    this.usualId,
    super.key,
  });

  static const searchFrom = 10;

  final String? selectedId;

  /// The model that would do the job without a choice; its row says so.
  final String? usualId;
  final ValueChanged<String> onChosen;

  @override
  ConsumerState<ModelChoiceList> createState() => _ModelChoiceListState();
}

class _ModelChoiceListState extends ConsumerState<ModelChoiceList> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final models =
        ref.watch(aiConfigByTypeControllerProvider(AiConfigType.model)).value ??
        const <AiConfig>[];
    final providers =
        (ref
                    .watch(
                      aiConfigByTypeControllerProvider(
                        AiConfigType.inferenceProvider,
                      ),
                    )
                    .value ??
                const <AiConfig>[])
            .whereType<AiConfigInferenceProvider>()
            .toList();
    final byId = {for (final provider in providers) provider.id: provider};
    // An embedded model writes nothing, so none waits on what is installed.
    final offered =
        modelsAvailableOnDevice(
              models: models.whereType<AiConfigModel>().where(writesDocuments),
              providers: providers,
              installedSpeechModelIds: const {},
            )
            .sortedBy((model) => model.name.toLowerCase())
            // The usual one leads its group.
            .sorted(
              (a, b) =>
                  (a.id == widget.usualId ? 0 : 1) -
                  (b.id == widget.usualId ? 0 : 1),
            );
    final words = _query.trim().toLowerCase();
    final shown = words.isEmpty
        ? offered
        : offered.where(
            (model) => '${model.name} ${byId[model.inferenceProviderId]!.name}'
                .toLowerCase()
                .contains(words),
          );
    final (cloud, here) = shown.toList().splitMatch(
      (model) => ProviderConfig.runsOnThisDevice(
        byId[model.inferenceProviderId]!,
      ),
    );

    Widget row(AiConfigModel model) => DesignSystemSelectionRow(
      key: ModelChoiceKeys.model(model.id),
      title: model.name,
      titleMaxLines: 2,
      subtitle: [
        toBeginningOfSentenceCase(
          modelDestination(messages, byId[model.inferenceProviderId]!),
          messages.localeName,
        ),
        if (model.id == widget.usualId) messages.modelChoiceUsual,
      ].join(' · '),
      type: DesignSystemSelectionRowType.singleSelect,
      selected: model.id == widget.selectedId,
      onTap: () => widget.onChosen(model.id),
    );

    Iterable<Widget> group(String title, List<AiConfigModel> models) => [
      if (models.isNotEmpty) ...[
        Padding(
          padding: EdgeInsets.fromLTRB(
            tokens.spacing.step5,
            tokens.spacing.step4,
            tokens.spacing.step5,
            tokens.spacing.step2,
          ),
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: tokens.typography.styles.others.caption.copyWith(
                color: tokens.colors.text.mediumEmphasis,
              ),
            ),
          ),
        ),
        for (final model in models) row(model),
      ],
    ];

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (offered.length > ModelChoiceList.searchFrom)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: tokens.spacing.step5),
              child: DesignSystemSearch(
                key: ModelChoiceKeys.search,
                hintText: messages.aiProfileModelPickerSearchHint,
                onChanged: (text) => setState(() => _query = text),
                onClear: () => setState(() => _query = ''),
              ),
            ),
          ...group(messages.modelChoiceOnThisDevice, here),
          ...group(messages.modelChoiceInTheCloud, cloud),
          if (offered.isEmpty)
            Padding(
              padding: EdgeInsets.all(tokens.spacing.step5),
              child: Text(
                messages.filterSelectionNoMatches,
                style: tokens.typography.styles.body.bodySmall.copyWith(
                  color: tokens.colors.text.mediumEmphasis,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

extension on List<AiConfigModel> {
  /// Those that do not match, and those that do.
  (List<AiConfigModel>, List<AiConfigModel>) splitMatch(
    bool Function(AiConfigModel) test,
  ) => (whereNot(test).toList(), where(test).toList());
}

/// The one quiet line under a field that is answered by a model: which one, and
/// where the words go. Tapping it changes the model.
class ModelChoiceLine extends StatelessWidget {
  const new({
    required this.model,
    required this.provider,
    required this.onTap,
    this.isAnswerer = false,
    super.key,
  });

  /// The model that will answer; null when none is set up.
  final AiConfigModel? model;
  final AiConfigInferenceProvider? provider;
  final VoidCallback onTap;

  /// Whether the line says that this model answers, for a place where another
  /// one is named too.
  final bool isAnswerer;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final provider = this.provider;
    final ink = tokens.colors.text.mediumEmphasis;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: InkWell(
        key: ModelChoiceKeys.line,
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.radii.s),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: TapTargets.compact),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: tokens.spacing.step2,
            children: [
              if (provider != null)
                Icon(
                  modelPlaceIcon(
                    runsOnThisDevice: ProviderConfig.runsOnThisDevice(provider),
                  ),
                  size: IconSizes.s,
                  color: ink,
                ),
              Flexible(
                child: Text(
                  [
                    switch (model?.name) {
                      final name? when isAnswerer =>
                        messages.modelChoiceAnswers(name),
                      final name? => name,
                      null => messages.documentProposalChooseModel,
                    },
                    if (provider != null) modelDestination(messages, provider),
                  ].join(' · '),
                  style: tokens.typography.styles.others.caption.copyWith(
                    color: ink,
                  ),
                ),
              ),
              Icon(LottiIcons.chevronRight, size: IconSizes.s, color: ink),
            ],
          ),
        ),
      ),
    );
  }
}
