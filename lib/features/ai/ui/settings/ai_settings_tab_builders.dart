part of 'ai_settings_page.dart';

/// Per-tab body builders for [_AiSettingsPageState] — the provider
/// grid, model list, profile grid, the shared responsive card list,
/// and the empty-tab sliver.
extension _AiSettingsTabBuilders on _AiSettingsPageState {
  Widget _buildProvidersGrid(
    List<AiConfigInferenceProvider> providers,
    List<AiConfigModel> models,
  ) {
    final tokens = context.designTokens;
    final modelsByProvider = <String, int>{};
    for (final m in models) {
      modelsByProvider[m.inferenceProviderId] =
          (modelsByProvider[m.inferenceProviderId] ?? 0) + 1;
    }
    final filtered = _filterService.filterProviders(providers, _filterState);
    if (filtered.isEmpty) {
      return _emptyTabSliver(context.messages.aiSettingsNoProvidersConfigured);
    }

    AiProviderCard buildCard(AiConfigInferenceProvider provider) {
      final isEmbedded =
          provider.inferenceProviderType == InferenceProviderType.sherpa;
      final installed = isEmbedded
          ? ref.watch(sherpaInstalledModelIdsProvider).value ?? <String>{}
          : const <String>{};
      final modelCount = isEmbedded
          ? models
                .where(
                  (model) =>
                      model.inferenceProviderId == provider.id &&
                      installed.contains(model.providerModelId),
                )
                .length
          : modelsByProvider[provider.id] ?? 0;
      final status = AiProviderCard.statusFor(
        provider: provider,
        modelCount: modelCount,
        installedEmbeddedModelCount: isEmbedded ? modelCount : 0,
      );
      return AiProviderCard(
        provider: provider,
        modelCount: modelCount,
        status: status,
        newModelCount:
            ref
                .watch(providerModelWatchProvider(provider.id))
                ?.newModels
                .length ??
            0,
        onTap: () => _handleConfigTap(provider),
        menuActions:
            provider.inferenceProviderType == InferenceProviderType.lotti
            ? const []
            : _buildCardMenu(provider),
        onFix: status == AiProviderCardStatus.invalidKey
            ? () => _handleFixProvider(provider)
            : null,
      );
    }

    return _buildCardList<AiConfigInferenceProvider>(
      tokens: tokens,
      items: filtered,
      buildCard: buildCard,
    );
  }

  // ---------------------------------------------------------------
  // Models tab — single-column list
  // ---------------------------------------------------------------

  Widget _buildModelsList(
    List<AiConfigModel> models,
    List<AiConfigInferenceProvider> providers,
  ) {
    final filtered = _filterService.filterModels(models, _filterState);
    if (filtered.isEmpty) {
      return _emptyTabSliver(context.messages.aiSettingsNoModelsConfigured);
    }
    final tokens = context.designTokens;
    final providerTypeById = <String, InferenceProviderType>{
      for (final p in providers) p.id: p.inferenceProviderType,
    };
    return SliverPadding(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spacing.step5,
        vertical: tokens.spacing.step3,
      ),
      sliver: SliverList.separated(
        itemCount: filtered.length,
        separatorBuilder: (_, _) => SizedBox(height: tokens.spacing.step3),
        itemBuilder: (context, index) {
          final model = filtered[index];
          // Pass through the resolved type when we have one. If the
          // owning provider hasn't loaded yet or was deleted, leave it
          // null and let the card render neutral chrome instead of
          // misbranding a model as Gemini.
          final providerType = providerTypeById[model.inferenceProviderId];
          return AiModelCard(
            model: model,
            providerType: providerType,
            onTap: () => _handleConfigTap(model),
            menuActions: _buildCardMenu(model),
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------
  // Profiles tab — responsive list (1 col mobile, 2 col desktop)
  // ---------------------------------------------------------------

  Widget _buildProfilesGrid(
    List<AiConfigInferenceProfile> profiles,
    List<AiConfigModel> models,
    List<AiConfigInferenceProvider> providers,
  ) {
    final query = _filterState.searchQuery;
    final filtered = query.isEmpty
        ? profiles
        : profiles.where((p) => p.name.toLowerCase().contains(query)).toList();
    if (filtered.isEmpty) {
      return _emptyTabSliver(
        query.isNotEmpty
            ? context.messages.multiSelectNoItemsFound
            : context.messages.inferenceProfilesEmpty,
      );
    }
    final tokens = context.designTokens;
    final providerTypeByProviderId = <String, InferenceProviderType>{
      for (final p in providers) p.id: p.inferenceProviderType,
    };
    final modelsBySlotId = modelByProfileSlotId(models);
    // A profile is badged iff something actually routes through it — a
    // category default or an agent's inference setup. While the lookup is in
    // flight nothing is badged, rather than guessing and flickering.
    final inUseProfileIds =
        ref.watch(profileIdsInUseProvider).value ?? const <String>{};

    AiProfileCard buildCard(AiConfigInferenceProfile profile) {
      return AiProfileCard(
        profile: profile,
        isInUse: inUseProfileIds.contains(profile.id),
        providerTypeFor: () => _providerTypeForProfile(
          profile,
          modelsBySlotId,
          providerTypeByProviderId,
        ),
        modelLookup: (id) => modelsBySlotId[id]?.name,
        onTap: () => _handleConfigTap(profile),
        menuActions: _buildCardMenu(profile),
      );
    }

    return _buildCardList<AiConfigInferenceProfile>(
      tokens: tokens,
      items: filtered,
      buildCard: buildCard,
    );
  }

  /// Renders [items] as a vertical list of cards. Above the responsive
  /// breakpoint each row pairs two cards in a Row; below the breakpoint
  /// each row carries one card at full width. Cards size to their
  /// intrinsic content — no fixed aspect ratio, so taglines and the
  /// status row never clip on mobile (the v2-rewrite SliverGrid was
  /// flagging RenderFlex overflows at the smallest viewport widths).
  Widget _buildCardList<T>({
    required DsTokens tokens,
    required List<T> items,
    required Widget Function(T) buildCard,
    Object Function(T)? idOf,
  }) {
    // With an id per item, a card that moves keeps its state: each item (or
    // desktop row, by its left item) is keyed, and the list finds it again.
    int? indexOf(Key key, int Function(int) toItem, int count) {
      if (idOf == null || key is! ValueKey<Object>) return null;
      for (var i = 0; i < count; i++) {
        if (idOf(items[toItem(i)]) == key.value) return i;
      }
      return null;
    }

    Widget keyed(Object? id, Widget child) =>
        id == null ? child : KeyedSubtree(key: ValueKey(id), child: child);
    return SliverPadding(
      padding: EdgeInsets.all(tokens.spacing.step5),
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          final columns =
              constraints.crossAxisExtent >= aiSettingsGridColumnBreakpoint
              ? 2
              : 1;
          if (columns == 1) {
            return SliverList.separated(
              itemCount: items.length,
              separatorBuilder: (_, _) =>
                  SizedBox(height: tokens.spacing.step4),
              itemBuilder: (context, index) =>
                  keyed(idOf?.call(items[index]), buildCard(items[index])),
              findItemIndexCallback: idOf == null
                  ? null
                  : (key) => indexOf(key, (i) => i, items.length),
            );
          }
          // Desktop: pair items into rows of two. Odd last items get
          // a half-width placeholder so the grid stays aligned.
          final rowCount = (items.length + 1) ~/ 2;
          return SliverList.separated(
            itemCount: rowCount,
            separatorBuilder: (_, _) => SizedBox(height: tokens.spacing.step4),
            findItemIndexCallback: idOf == null
                ? null
                : (key) => indexOf(key, (row) => row * 2, rowCount),
            itemBuilder: (context, rowIndex) {
              final leftIndex = rowIndex * 2;
              final rightIndex = leftIndex + 1;
              return keyed(
                idOf?.call(items[leftIndex]),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: buildCard(items[leftIndex])),
                      SizedBox(width: tokens.spacing.step4),
                      Expanded(
                        child: rightIndex < items.length
                            ? buildCard(items[rightIndex])
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// Best-guess provider type for a profile card. The profile schema
  /// doesn't carry a provider id — it just references model rows. Walk
  /// the model slots in priority order
  /// (thinking → chat → thinking-high-end → image recognition → transcription
  /// → audio post-processing → image generation) and pick the first model whose owning provider
  /// we can resolve. Returns null when none of the slots resolve — the
  /// card paints neutral chrome in that case rather than impersonating
  /// Gemini.
  InferenceProviderType? _providerTypeForProfile(
    AiConfigInferenceProfile profile,
    Map<String, AiConfigModel> modelsBySlotId,
    Map<String, InferenceProviderType> providerTypeByProviderId,
  ) {
    final candidates = <String?>[
      profile.thinkingModelId,
      profile.chatModelId,
      profile.thinkingHighEndModelId,
      profile.imageRecognitionModelId,
      profile.transcriptionModelId,
      profile.audioPostProcessingModelId,
      profile.imageGenerationModelId,
      profile.speechModelId,
    ];
    for (final candidate in candidates) {
      if (candidate == null) continue;
      final model = modelsBySlotId[candidate];
      if (model == null) continue;
      final type = providerTypeByProviderId[model.inferenceProviderId];
      if (type != null) return type;
    }
    return null;
  }

  Widget _emptyTabSliver(String message) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(context.designTokens.spacing.step5),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: context.designTokens.typography.styles.body.bodySmall
                .copyWith(
                  color: context.designTokens.colors.text.mediumEmphasis,
                ),
          ),
        ),
      ),
    );
  }
}
