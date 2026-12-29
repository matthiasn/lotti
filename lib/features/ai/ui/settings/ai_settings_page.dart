import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/constants/provider_config.dart';
import 'package:lotti/features/ai/model_watch/model_watch_providers.dart';
import 'package:lotti/features/ai/speech/sherpa_installed_models_provider.dart';
import 'package:lotti/features/ai/state/ai_runtime_settings_controller.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:lotti/features/ai/state/inference_profile_controller.dart';
import 'package:lotti/features/ai/state/profile_usage_provider.dart';
import 'package:lotti/features/ai/state/settings/ai_config_by_type_controller.dart';
import 'package:lotti/features/ai/ui/settings/ai_settings_filter_service.dart';
import 'package:lotti/features/ai/ui/settings/ai_settings_filter_state.dart';
import 'package:lotti/features/ai/ui/settings/ai_settings_navigation_service.dart';
import 'package:lotti/features/ai/ui/settings/breakpoints.dart';
import 'package:lotti/features/ai/ui/settings/document_skills/document_skill_labels.dart';
import 'package:lotti/features/ai/ui/settings/services/ai_config_delete_service.dart';
import 'package:lotti/features/ai/ui/settings/util/profile_usage.dart';
import 'package:lotti/features/ai/ui/settings/widgets/ai_settings_filter_chips.dart';
import 'package:lotti/features/ai/ui/settings/widgets/ai_settings_floating_action_button.dart';
import 'package:lotti/features/ai/ui/settings/widgets/config_error_state.dart';
import 'package:lotti/features/ai/ui/settings/widgets/config_loading_state.dart';
import 'package:lotti/features/ai/ui/settings/widgets/ftue/ai_pick_provider_modal.dart';
import 'package:lotti/features/ai/ui/settings/widgets/v2/ai_card_action_menu.dart';
import 'package:lotti/features/ai/ui/settings/widgets/v2/ai_settings_cards.dart';
import 'package:lotti/features/ai/ui/settings/widgets/v2/ai_settings_empty_view.dart';
import 'package:lotti/features/ai/ui/settings/widgets/v2/ai_settings_header_bar.dart';
import 'package:lotti/features/ai/ui/settings/widgets/v2/ai_settings_tab_bar.dart';
import 'package:lotti/features/ai/ui/settings/widgets/v2/document_skill_card.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/widgets/app_bar/settings_page_header.dart';
import 'package:lotti/widgets/modal/confirmation_modal.dart';
import 'package:lotti/widgets/nav_bar/design_system_bottom_navigation_bar.dart';
import 'package:material_ui/material_ui.dart';

part 'ai_settings_skill_builders.dart';
part 'ai_settings_tab_builders.dart';

/// `SettingsDb` key that suppresses the [AiPickProviderModal] FTUE
/// prompt after the user taps "Don't show again". Lives at the page
/// level (not on the modal) so the FAB handler can short-circuit
/// straight to the create form without first instantiating the modal.
const String kAiPickProviderDismissedKey = 'AI_PICK_PROVIDER_DISMISSED';

/// The AI settings list as a desktop settings panel.
///
/// Same widget tree as the standalone page in its default form. The
/// optional [initialTab] + [hideTabBar] params drive the per-leaf
/// embedded mode the AI routes in `settingsRoutes` use on desktop:
/// when a specific tab is pinned and the tab bar is hidden, the
/// panel slot renders only that tab's body so the sidebar leaves
/// (Providers / Models / Profiles) each map to one focused view —
/// no in-pane tab strip on top of the sidebar selection.
class AiSettingsBody extends StatelessWidget {
  const new({
    this.initialTab,
    this.hideTabBar = false,
    this.hideHeader = false,
    super.key,
  });

  /// Pre-selects a tab. When provided, [AiSettingsPage] seeds its
  /// filter state and `TabController.index` from this value so the
  /// matching tab's body renders without the user tapping anything.
  final AiSettingsTab? initialTab;

  /// Removes the in-pane tab bar widget when `true`. Used by the
  /// per-leaf desktop panels — the sidebar already names the leaf, a
  /// second tab strip on top would be redundant.
  final bool hideTabBar;

  /// Suppresses the in-pane `SettingsPageHeader` (the "< AI Settings"
  /// title strip). Used by the desktop master/detail surface where
  /// the panel chrome already shows the breadcrumb
  /// "Settings > AI Settings > Providers" — repeating the title above
  /// the search bar is redundant.
  final bool hideHeader;

  @override
  Widget build(BuildContext context) => AiSettingsPage(
    initialTab: initialTab,
    hideTabBar: hideTabBar,
    hideHeader: hideHeader,
  );
}

/// Main AI Settings page. Visual reference: the D1 PNGs at
/// `/Desktop/ai-settings-images`. Layered top-to-bottom:
///
/// 1. SettingsPageHeader — "AI Settings" title strip with back nav.
/// 2. AiSettingsHeaderBar — search field plus the device-local agent-wake
///    concurrency control.
/// 3. AiSettingsFtueBanner — visible only when zero providers exist.
/// 4. AiSettingsTabBar — Providers / Models / Profiles with counters
///    baked into each label.
/// 5. Active tab body:
///    - Zero providers: AiSettingsNoProvidersCard with six compact
///      provider chips inside a single wrapper card.
///    - Providers tab: 2-column responsive grid of AiProviderCard.
///    - Models tab: single-column list of AiModelCard.
///    - Profiles tab: 2-column responsive grid of AiProfileCard.
///
/// State management combines the tab controller, search debounce, filter
/// state, navigation service, and persisted AI runtime settings.
class AiSettingsPage extends ConsumerStatefulWidget {
  const new({
    this.initialTab,
    this.hideTabBar = false,
    this.hideHeader = false,
    super.key,
  });

  /// Pre-selects a tab. Seeds the filter state and the
  /// `TabController.index` so the matching body renders on first
  /// frame; the page falls back to `AiSettingsFilterState.initial()`
  /// when this is null (standalone mobile usage).
  final AiSettingsTab? initialTab;

  /// Suppresses the in-pane `AiSettingsTabBar`. Used by the v4 panel
  /// registry so each desktop leaf (Providers / Models / Profiles)
  /// renders only its focused tab body — the sidebar leaf itself
  /// already names the view.
  final bool hideTabBar;

  /// Suppresses the in-pane `SettingsPageHeader`. Used by the desktop
  /// settings panels — the master/detail chrome already
  /// renders the breadcrumb so the duplicate title strip just
  /// crowded the search bar.
  final bool hideHeader;

  @override
  ConsumerState<AiSettingsPage> createState() => _AiSettingsPageState();
}

class _AiSettingsPageState extends ConsumerState<AiSettingsPage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final _filterService = const AiSettingsFilterService();
  final _navigationService = const AiSettingsNavigationService();
  final _deleteService = const AiConfigDeleteService();

  late AiSettingsFilterState _filterState;

  Timer? _searchDebounceTimer;

  @override
  void initState() {
    super.initState();
    final seededTab = widget.initialTab;
    _filterState = seededTab == null
        ? AiSettingsFilterState.initial()
        : AiSettingsFilterState.initial().copyWith(activeTab: seededTab);
    _tabController = TabController(
      length: AiSettingsTab.values.length,
      initialIndex: seededTab?.index ?? 0,
      vsync: this,
    );
    _searchController.addListener(_handleSearchChange);
  }

  @override
  void didUpdateWidget(covariant AiSettingsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The desktop master/detail surface reuses this page's State
    // across leaf swaps (Providers / Models / Profiles); reapply
    // `initialTab` so the visible tab, filter state, and per-tab FAB
    // handler stay in sync. `initState` only fires on first mount,
    // so without this the page would stay pinned to the seed tab.
    final nextTab = widget.initialTab;
    if (nextTab == null || nextTab == oldWidget.initialTab) return;
    if (_filterState.activeTab != nextTab) {
      setState(() {
        _filterState = _filterState.copyWith(activeTab: nextTab);
      });
    }
    if (_tabController.index != nextTab.index) {
      _tabController.index = nextTab.index;
    }
  }

  @override
  void dispose() {
    _searchDebounceTimer?.cancel();
    _tabController.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _handleSearchChange() {
    _searchDebounceTimer?.cancel();
    _searchDebounceTimer = Timer(const Duration(milliseconds: 300), () {
      final newQuery = _searchController.text.toLowerCase();
      if (newQuery != _filterState.searchQuery) {
        _updateFilterState(_filterState.copyWith(searchQuery: newQuery));
      }
    });
  }

  void _updateFilterState(AiSettingsFilterState newState) {
    setState(() => _filterState = newState);
  }

  void _handleTabChange(AiSettingsTab tab) {
    _updateFilterState(_filterState.copyWith(activeTab: tab));
    if (_tabController.index != tab.index) {
      _tabController.animateTo(tab.index);
    }
  }

  void _handleSearchClear() {
    _searchController.clear();
    _updateFilterState(_filterState.copyWith(searchQuery: ''));
  }

  Future<void> _handleConfigTap(AiConfig config) async {
    // Provider rows route through the new detail page (PR-4);
    // model + profile rows still open their edit form directly.
    if (config is AiConfigInferenceProvider) {
      // Nothing to set up or remove there: it comes and goes with the
      // sign-in.
      if (config.inferenceProviderType == InferenceProviderType.lotti) {
        beamToNamed('/settings/account');
        return;
      }
      await _navigationService.navigateToProviderDetail(
        context,
        providerId: config.id,
      );
      return;
    }
    await _navigationService.navigateToConfigEdit(context, config);
  }

  /// Fires from the provider card's "Fix" affordance when status is
  /// `invalidKey`. Routes through the detail page so the user lands in
  /// the same place they'd land from a regular row tap, but the detail
  /// page immediately pushes the edit form with the API key field
  /// focused — saves the user a tap when the only thing they came
  /// here for was to paste a fresh key.
  Future<void> _handleFixProvider(AiConfigInferenceProvider provider) async {
    await _navigationService.navigateToProviderDetail(
      context,
      providerId: provider.id,
      focusApiKey: true,
    );
  }

  Future<void> _handleAddProvider() async {
    // Two-tier picker behaviour, but a single modal widget now:
    //
    //  - Fresh users (dismiss flag NOT set) see [AiPickProviderModal]
    //    with its FTUE chrome — branded tile lineup (Gemini, OpenAI,
    //    Anthropic, Alibaba, oMLX, Ollama, Voxtral), the
    //    "Don't show again" button, and the FTUE subtitle/footer.
    //
    //  - Users who tapped "Don't show again" once before see the
    //    same modal in non-FTUE mode via [AiPickProviderModal.showAllTypes],
    //    which surfaces every `InferenceProviderType` value (the
    //    branded set plus genericOpenAi / OpenRouter / Nebius /
    //    Mistral / Whisper) without the FTUE chrome.
    //
    //  Both branches funnel through the same widget (one with FTUE
    //  chrome, one without) so the visual treatment stays
    //  consistent and every `InferenceProviderType` value remains
    //  reachable — including the formerly-hidden `genericOpenAi`.
    final settingsDb = ref.read(settingsDbProvider);
    final dismissed =
        await settingsDb.itemByKey(kAiPickProviderDismissedKey) == 'true';
    if (!mounted) return;
    if (dismissed) {
      final pickedType = await AiPickProviderModal.showAllTypes(
        context: context,
      );
      if (!mounted || pickedType == null) return;
      await _navigationService.navigateToCreateProvider(
        context,
        preselectedType: pickedType,
      );
      return;
    }

    final result = await AiPickProviderModal.show(context: context);
    if (!mounted) return;
    switch (result.kind) {
      case AiPickProviderResultKind.confirmed:
        await _navigationService.navigateToCreateProvider(
          context,
          preselectedType: result.providerType,
        );
      case AiPickProviderResultKind.dontShowAgain:
        // Persist the suppression flag — next FAB tap routes through
        // [AiPickProviderModal.showAllTypes] above instead of
        // re-popping this FTUE picker. We do NOT also push the form
        // here: tapping "Don't show again" is a hide-this-prompt
        // action, not an add-a-provider one.
        await settingsDb.saveSettingsItem(kAiPickProviderDismissedKey, 'true');
      case AiPickProviderResultKind.cancelled:
        break;
    }
  }

  /// Per-tab handler that the `AiSettingsFloatingActionButton`
  /// dispatches to. The FAB itself already owns the icon + semantic
  /// label per active tab (`add_link` for providers,
  /// `auto_awesome` for models, `tune` for profiles), so the page
  /// just plumbs through the right `navigateToCreate*` call.
  VoidCallback _activeTabAddHandler() {
    switch (_filterState.activeTab) {
      case AiSettingsTab.providers:
        return _handleAddProvider;
      case AiSettingsTab.models:
        return () => _navigationService.navigateToCreateModel(context);
      case AiSettingsTab.profiles:
        return () => _navigationService.navigateToCreateProfile(context);
      case AiSettingsTab.skills:
        return () => _navigationService.navigateToCreateDocumentSkill(context);
    }
  }

  /// Opens the provider edit page preselected to [type] — used by the
  /// six quick-add chips inside the empty-state "No providers yet"
  /// card. The form's existing save handler still runs the FTUE flow.
  Future<void> _handleQuickAddChip(InferenceProviderType type) async {
    await _navigationService.navigateToCreateProvider(
      context,
      preselectedType: type,
    );
  }

  /// Builds the `Edit` + `Delete` rows shown in a v2 card's `⋯`
  /// overflow menu. `Edit` mirrors a card tap (kept so the menu is
  /// the source of truth for what a row can do); `Delete` runs the
  /// existing [AiConfigDeleteService] which handles confirmation,
  /// cascade delete for providers, and the undo snackbar.
  List<AiCardMenuAction> _buildCardMenu(AiConfig config) {
    return [
      AiCardMenuAction(
        icon: LottiIcons.edit,
        label: context.messages.aiCardMenuActionEdit,
        onSelected: () => _handleConfigTap(config),
      ),
      AiCardMenuAction(
        icon: LottiIcons.delete,
        label: context.messages.aiCardMenuActionDelete,
        isDestructive: true,
        onSelected: () => _deleteService.deleteConfig(
          context: context,
          ref: ref,
          config: config,
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final aiRuntimeSettings = ref.watch(aiRuntimeSettingsControllerProvider);
    final defaultProfileId = ref
        .watch(defaultInferenceProfileControllerProvider)
        .value;
    final profiles =
        ref
            .watch(
              aiConfigByTypeControllerProvider(AiConfigType.inferenceProfile),
            )
            .value
            ?.whereType<AiConfigInferenceProfile>()
            .toList() ??
        const <AiConfigInferenceProfile>[];
    return Scaffold(
      backgroundColor: tokens.colors.background.level01,
      floatingActionButton: AiSettingsFloatingActionButton(
        key: ValueKey('ai-settings-fab-${_filterState.activeTab.name}'),
        activeTab: _filterState.activeTab,
        onPressed: _activeTabAddHandler(),
      ),
      body: CustomScrollView(
        controller: _scrollController,
        physics: const ClampingScrollPhysics(),
        slivers: [
          if (!widget.hideHeader)
            SettingsPageHeader(
              title: context.messages.aiSettingsPageTitle,
              showBackButton: true,
            ),
          SliverPadding(
            // The page header sliver above contributes its own bottom
            // padding to the search bar; when it's hidden (desktop
            // master/detail) the search bar would otherwise sit flush
            // against the panel chrome, so we add an explicit top
            // breathing room from the design-system spacing scale.
            padding: EdgeInsets.only(
              top: widget.hideHeader ? tokens.spacing.step5 : 0,
            ),
            sliver: SliverToBoxAdapter(
              child: AiSettingsHeaderBar(
                searchController: _searchController,
                onSearchClear: _handleSearchClear,
                profiles: profiles,
                defaultProfileId: defaultProfileId,
                onDefaultProfileChanged: (id) async {
                  try {
                    await ref
                        .read(
                          defaultInferenceProfileControllerProvider.notifier,
                        )
                        .selectProfile(id);
                  } on Object {
                    if (context.mounted) {
                      context.showToast(
                        tone: DesignSystemToastTone.error,
                        title: context.messages.commonError,
                      );
                    }
                  }
                },
                agentWakeConcurrency: aiRuntimeSettings.agentWakeConcurrency,
                onAgentWakeConcurrencyChanged: (value) => ref
                    .read(aiRuntimeSettingsControllerProvider.notifier)
                    .setAgentWakeConcurrency(value),
                defaultWakeCadence: aiRuntimeSettings.defaultWakeCadence,
                onDefaultWakeCadenceChanged: (cadence) => ref
                    .read(aiRuntimeSettingsControllerProvider.notifier)
                    .setDefaultWakeCadence(cadence),
              ),
            ),
          ),
          ..._buildBodySlivers(),
          SliverToBoxAdapter(
            // Reserve room so the floating "add" button never lands on top
            // of the last card. The FAB is lifted above the bottom nav by
            // `occupiedHeight`, so the scroll content must clear that plus
            // the FAB's own footprint (step12). Fixes the phone occlusion
            // where the FAB covered the last provider/model row.
            child: SizedBox(
              height:
                  DesignSystemBottomNavigationBar.occupiedHeight(context) +
                  tokens.spacing.step12,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildBodySlivers() {
    final providersAsync = ref.watch(
      aiConfigByTypeControllerProvider(AiConfigType.inferenceProvider),
    );

    // Signed out, the account's AI is not one of the user's providers: its
    // rows wait for the next sign-in, which Settings → Account offers.
    final providers = providersAsync.value
        ?.whereType<AiConfigInferenceProvider>()
        .where(
          (provider) =>
              provider.inferenceProviderType != InferenceProviderType.lotti ||
              provider.isUsable,
        )
        .toList();

    if (providersAsync.isLoading && providers == null) {
      return [const SliverFillRemaining(child: ConfigLoadingState())];
    }
    if (providersAsync.hasError && providers == null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: ConfigErrorState(
            error: providersAsync.error!,
            onRetry: () => ref.invalidate(
              aiConfigByTypeControllerProvider(AiConfigType.inferenceProvider),
            ),
          ),
        ),
      ];
    }

    final modelsAsync = ref.watch(
      aiConfigByTypeControllerProvider(AiConfigType.model),
    );
    final profilesAsync = ref.watch(inferenceProfileControllerProvider);
    final skills = ref.watch(documentSkillsProvider).value;
    final models =
        modelsAsync.value?.whereType<AiConfigModel>().toList() ??
        const <AiConfigModel>[];
    final availableModels = modelsAvailableOnDevice(
      models: models,
      providers: providers ?? const [],
      installedSherpaModelIds:
          (providers ?? const <AiConfigInferenceProvider>[]).any(
            (provider) =>
                provider.inferenceProviderType == InferenceProviderType.sherpa,
          )
          ? ref.watch(sherpaInstalledModelIdsProvider).value ?? const {}
          : const {},
    );
    final profiles =
        profilesAsync.value?.whereType<AiConfigInferenceProfile>().toList() ??
        const <AiConfigInferenceProfile>[];

    final tokens = context.designTokens;

    if ((providers ?? const []).isEmpty) {
      return [
        SliverPadding(
          padding: EdgeInsets.symmetric(
            horizontal: tokens.spacing.step5,
            vertical: tokens.spacing.step3,
          ),
          sliver: SliverToBoxAdapter(
            child: AiSettingsFtueBanner(
              onStartSetup: _handleAddProvider,
            ),
          ),
        ),
        if (!widget.hideTabBar)
          SliverToBoxAdapter(
            child: AiSettingsTabBar(
              tabController: _tabController,
              providerCount: 0,
              modelCount: availableModels.length,
              profileCount: profiles.length,
              skillCount: skills?.length ?? 0,
              onTabChanged: _handleTabChange,
            ),
          ),
        SliverPadding(
          padding: EdgeInsets.symmetric(
            horizontal: tokens.spacing.step5,
            vertical: tokens.spacing.step5,
          ),
          sliver: SliverToBoxAdapter(
            child: AiSettingsNoProvidersCard(
              onProviderChipTap: _handleQuickAddChip,
            ),
          ),
        ),
      ];
    }

    return [
      if (!widget.hideTabBar)
        SliverToBoxAdapter(
          child: AiSettingsTabBar(
            tabController: _tabController,
            providerCount: providers!.length,
            modelCount: availableModels.length,
            profileCount: profiles.length,
            skillCount: skills?.length ?? 0,
            onTabChanged: _handleTabChange,
          ),
        ),
      ..._buildActiveTabBody(
        providers!,
        models,
        profiles,
        availableModels,
        skills,
      ),
    ];
  }

  List<Widget> _buildActiveTabBody(
    List<AiConfigInferenceProvider> providers,
    List<AiConfigModel> models,
    List<AiConfigInferenceProfile> profiles,
    List<AiConfigModel> availableModels,
    List<DocumentSkill>? skills,
  ) {
    switch (_filterState.activeTab) {
      case AiSettingsTab.providers:
        return [_buildProvidersGrid(providers, models)];
      case AiSettingsTab.models:
        return [
          // Filter strip on the Models tab — wrap
          // `AiSettingsFilterChips` in a horizontal
          // `SingleChildScrollView` so each of the widget's two
          // inner `Wrap`s (providers row, capabilities row) gets
          // unbounded width and lays every chip on a single line.
          // On mobile the user swipes left/right to see overflowing
          // chips instead of seeing them stack into 5+ rows. Padding
          // tracks the design-system spacing scale (step5/step4)
          // — main's literal `(20, 12, 20, 10)` predates token
          // adoption and gets the same visual weight rounded to the
          // nearest token step.
          SliverToBoxAdapter(
            child: Builder(
              builder: (context) {
                final tokens = context.designTokens;
                return Padding(
                  padding: EdgeInsets.fromLTRB(
                    tokens.spacing.step5,
                    tokens.spacing.step4,
                    tokens.spacing.step5,
                    tokens.spacing.step4,
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: AiSettingsFilterChips(
                      filterState: _filterState,
                      onFilterChanged: _updateFilterState,
                    ),
                  ),
                );
              },
            ),
          ),
          _buildModelsList(availableModels, providers),
        ];
      case AiSettingsTab.profiles:
        return [_buildProfilesGrid(profiles, models, providers)];
      case AiSettingsTab.skills:
        return [_buildSkillsList(skills, models)];
    }
  }

  // ---------------------------------------------------------------
  // Providers tab — responsive list (1 col mobile, 2 col desktop)
  // ---------------------------------------------------------------
}
