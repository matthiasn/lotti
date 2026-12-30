import 'package:intl/intl.dart';
import 'package:lotti/classes/supported_language.dart';
import 'package:lotti/features/ai/speech/sherpa_model_repository.dart';
import 'package:lotti/features/ai/ui/settings/widgets/ai_settings_search_bar.dart';
import 'package:lotti/features/ai/ui/settings/widgets/speech_model_download_tile.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/features/design_system/components/dropdowns/design_system_dropdown.dart';
import 'package:lotti/features/design_system/components/lists/design_system_grouped_list.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Explicit device-local downloads, separate from synced model configurations.
class SherpaModelsSection extends StatefulWidget {
  const new({required this.providerId, super.key});

  final String providerId;

  @override
  State<SherpaModelsSection> createState() => _SherpaModelsSectionState();
}

class _SherpaModelsSectionState extends State<SherpaModelsSection> {
  final _searchController = TextEditingController();
  String _query = '';
  String? _family;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matches(SherpaModel model) {
    if (_family != null && model.family != _family) return false;
    final searchable = [
      model.name,
      model.id,
      model.family,
      model.publisher,
      for (final code in model.languageCodes) ...[
        code,
        SupportedLanguage.fromCode(code)?.name ?? code,
        _languageName(context, code),
      ],
    ].join(' ').toLowerCase();
    return _query
        .trim()
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .every(searchable.contains);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final families = sherpaModels.map((model) => model.family).toSet().toList()
      ..sort();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.messages.sherpaModelCatalogTitle,
          style: tokens.typography.styles.subtitle.subtitle1,
        ),
        SizedBox(height: tokens.spacing.step3),
        Text(context.messages.sherpaProviderDescription),
        SizedBox(height: tokens.spacing.step4),
        AiSettingsSearchBar(
          key: const ValueKey('sherpa-model-catalog-search'),
          controller: _searchController,
          hintText: context.messages.aiProfileModelPickerSearchHint,
          isCompact: true,
          onChanged: (value) => setState(() => _query = value),
          onClear: () {
            _searchController.clear();
            setState(() => _query = '');
          },
        ),
        SizedBox(height: tokens.spacing.step4),
        DesignSystemDropdown(
          key: const ValueKey('sherpa-model-family'),
          label: context.messages.sherpaModelFamily,
          inputLabel: _family ?? context.messages.sherpaAllFamilies,
          size: DesignSystemDropdownSize.small,
          items: [
            DesignSystemDropdownItem(
              id: '',
              label: context.messages.sherpaAllFamilies,
              selected: _family == null,
            ),
            for (final family in families)
              DesignSystemDropdownItem(
                id: family,
                label: family,
                selected: family == _family,
              ),
          ],
          onItemPressed: (item) =>
              setState(() => _family = item.id.isEmpty ? null : item.id),
        ),
        SizedBox(height: tokens.spacing.step3),
        Text(
          context.messages.sherpaCatalogMatches(
            sherpaModels.where(_matches).length,
            sherpaModels.length,
          ),
          style: tokens.typography.styles.body.bodySmall,
        ),
        SizedBox(height: tokens.spacing.step3),
        if (!sherpaModels.any(_matches))
          Text(context.messages.filterSelectionNoMatches),
        DesignSystemGroupedList(
          padding: EdgeInsets.zero,
          children: [
            for (final model in sherpaModels)
              SpeechModelDownloadTile(
                key: ValueKey('sherpa-model-${model.id}'),
                model: sherpaSpeechModels.firstWhere(
                  (known) => known.providerModelId == model.id,
                ),
                repository: sherpaModelRepositoryProvider,
                providerId: widget.providerId,
                metadata: _size(context, model),
                languages: model.languageCodes.length <= 5
                    ? [
                        for (final code in model.languageCodes)
                          _languageName(context, code),
                      ]
                    : const [],
                matchesQuery: _matches(model),
              ),
          ],
        ),
      ],
    );
  }
}

String _size(BuildContext context, SherpaModel model) {
  final messages = context.messages;
  return model.bytes >= 1000000000
      ? messages.sherpaModelSizeGB(
          NumberFormat(
            '0.00',
            messages.localeName,
          ).format(model.bytes / 1000000000),
        )
      : messages.sherpaModelSizeMB(
          NumberFormat.decimalPattern(
            messages.localeName,
          ).format((model.bytes / 1000000).ceil()),
        );
}

String _languageName(BuildContext context, String code) => code == 'yue'
    ? context.messages.sherpaLanguageCantonese
    : SupportedLanguage.fromCode(code)?.localizedName(context) ?? code;
