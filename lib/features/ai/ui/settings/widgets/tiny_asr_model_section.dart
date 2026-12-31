import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/database/title_search.dart';
import 'package:lotti/features/ai/model_files/pinned_model_files.dart';
import 'package:lotti/features/ai/speech/speech_model_repository.dart';
import 'package:lotti/features/ai/speech/tiny_asr_model_repository.dart';
import 'package:lotti/features/ai/ui/settings/widgets/ai_settings_search_bar.dart';
import 'package:lotti/features/ai/ui/settings/widgets/speech_model_download_tile.dart';
import 'package:lotti/features/ai/ui/speech_language_name.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/features/design_system/components/lists/design_system_grouped_list.dart';
import 'package:lotti/features/design_system/components/spinners/design_system_spinner.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// The TinyASR provider's downloads on this device, one for each language.
/// The languages that were here when the page opened come first, then the
/// device's own, and the rest follow by name. The order then stays, so no row
/// moves away from the finger or loses its progress.
class TinyAsrModelSection extends ConsumerStatefulWidget {
  const new({required this.providerId, super.key});

  final String providerId;

  @override
  ConsumerState<TinyAsrModelSection> createState() =>
      _TinyAsrModelSectionState();
}

class _TinyAsrModelSectionState extends ConsumerState<TinyAsrModelSection> {
  final _searchController = TextEditingController();
  String _query = '';

  /// What was installed when the page opened.
  late final Future<Set<String>> _installed = _loadInstalled();

  /// The order of the rows, as it was when they were first shown.
  List<TinyAsrModel>? _order;

  Future<Set<String>> _loadInstalled() async {
    try {
      return await ref.read(tinyAsrModelRepositoryProvider).availableIds();
    } catch (_) {
      // Only the order depends on it; each row reports its own failure.
      return const {};
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matches(TinyAsrModel model, String name) => foldDiacritics(
    '$name ${model.language}'.toLowerCase(),
  ).contains(foldDiacritics(_query.trim().toLowerCase()));

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _installed,
    builder: (context, snapshot) => switch (snapshot.data) {
      final installed? => _list(context, installed),
      null => const Center(child: DesignSystemSpinner()),
    },
  );

  Widget _list(BuildContext context, Set<String> installed) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final order = _order ??= [
      for (final entry in tinyAsrLanguagesByName(context, installed: installed))
        entry.model,
    ];
    final languages = [
      for (final model in order)
        (model: model, name: speechLanguageName(context, model.tag)),
    ];
    final size = NumberFormat.decimalPattern(messages.localeName);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AiSettingsSearchBar(
          controller: _searchController,
          hintText: messages.tinyAsrSearchHint,
          isCompact: true,
          onChanged: (value) => setState(() => _query = value),
          onClear: () {
            _searchController.clear();
            setState(() => _query = '');
          },
        ),
        SizedBox(height: tokens.spacing.step4),
        if (!languages.any((entry) => _matches(entry.model, entry.name)))
          Text(messages.filterSelectionNoMatches),
        DesignSystemGroupedList(
          padding: EdgeInsets.zero,
          children: [
            for (final (:model, :name) in languages)
              SpeechModelDownloadTile(
                key: ValueKey(model.id),
                model: tinyAsrSpeechModels.firstWhere(
                  (known) => known.providerModelId == model.id,
                ),
                title: name,
                repository: tinyAsrModelRepositoryProvider,
                providerId: widget.providerId,
                metadata: messages.tinyAsrModelSize(
                  size.format((pinnedModelBytes(model) / 1000000).ceil()),
                ),
                matchesQuery: _matches(model, name),
              ),
          ],
        ),
      ],
    );
  }
}
