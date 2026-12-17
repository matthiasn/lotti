import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/ai/model/inference_provider_extensions.dart';
import 'package:lotti/features/ai/model_watch/model_watch_providers.dart';
import 'package:lotti/features/ai/model_watch/model_watch_state.dart';
import 'package:lotti/features/ai/state/settings/ai_config_by_type_controller.dart';
import 'package:lotti/features/nudges/logic/nudge_banner_snooze.dart';
import 'package:lotti/features/nudges/model/nudge_banner_entry.dart';
import 'package:lotti/features/nudges/model/nudge_entity_view.dart';
import 'package:lotti/features/settings/service/ai_model_watch_banners.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/device_messages.dart';
import 'package:lotti/providers/agent_repository_providers.dart';

/// How many model names a banner spells out before it counts the rest.
const aiModelWatchBannerNamedModels = 3;

/// Writes this device's new-model banners.
final aiModelWatchBannersProvider = Provider<AiModelWatchBanners>(
  (ref) => AiModelWatchBanners(
    repository: ref.watch(agentRepositoryProvider),
    syncService: ref.watch(agentSyncServiceProvider),
  ),
  name: 'aiModelWatchBannersProvider',
);

/// The name a banner calls [provider] by: its own, or its kind's when it has
/// none.
String aiModelWatchProviderName(
  AiConfigInferenceProvider provider,
  AppLocalizations messages,
) => provider.name.trim().isEmpty
    ? provider.inferenceProviderType.localizedName(messages)
    : provider.name.trim();

/// What a banner says about [provider]'s [newModels], which must not be
/// empty: who has how many new models, and the first few by name.
AiModelWatchAnnouncement aiModelWatchAnnouncement(
  AiConfigInferenceProvider provider,
  List<WatchedModel> newModels,
  AppLocalizations messages,
) {
  final named = newModels
      .take(aiModelWatchBannerNamedModels)
      .map((model) => model.name)
      .join(', ');
  final unnamed = newModels.length - aiModelWatchBannerNamedModels;
  return (
    providerId: provider.id,
    modelIds: [for (final model in newModels) model.id],
    headline: messages.aiModelWatchBannerHeadline(
      newModels.length,
      aiModelWatchProviderName(provider, messages),
    ),
    tagline: unnamed > 0
        ? messages.aiModelWatchBannerMoreModels(unnamed, named)
        : named,
    cta: messages.aiModelWatchBannerCta,
  );
}

/// The new-model banners for the shared dock, newest first: one per watched
/// provider with models the user has not seen, opening that provider's page.
/// Registered in `app_bootstrap.dart` (`nudgeBannerSourcesProvider`).
///
/// Reading it is also what raises and takes down the banners: the stored
/// rows follow the watch state each time that changes. That is safe to
/// repeat — the same unseen models write nothing.
final FutureProvider<List<NudgeBannerEntry>> activeAiModelWatchNudgesProvider =
    FutureProvider.autoDispose<List<NudgeBannerEntry>>(
      (ref) async {
        // onDispose also runs at invalidation: stop this generation even if an
        // awaited read lands first.
        var disposed = false;
        ref.onDispose(() => disposed = true);
        // While the watch state cannot be read this fails here, before any
        // banner is touched: an unknown state takes nothing down.
        final watches = await ref.watch(modelWatchControllerProvider.future);
        final configs = await ref.watch(
          aiConfigByTypeControllerProvider(
            AiConfigType.inferenceProvider,
          ).future,
        );
        if (disposed) return const [];
        final messages = deviceMessages();
        final providers = {
          for (final provider in configs.whereType<AiConfigInferenceProvider>())
            provider.id: provider,
        };
        final rows = await ref.watch(aiModelWatchBannersProvider).reconcile([
          for (final provider in providers.values)
            // A switch found off takes the banner down at once, before the
            // record that goes with it is dropped.
            if (provider.watchNewModels)
              if (watches[provider.id]?.newModels case final newModels?
                  when newModels.isNotEmpty)
                aiModelWatchAnnouncement(provider, newModels, messages),
        ]);
        if (disposed) return const [];

        final now = clock.now();
        final entries = <NudgeBannerEntry>[];
        DateTime? nextDeadline;
        void considerDeadline(DateTime? deadline) {
          if (deadline == null || !deadline.isAfter(now)) return;
          if (nextDeadline == null || deadline.isBefore(nextDeadline!)) {
            nextDeadline = deadline;
          }
        }

        for (final row in rows) {
          final provider = providers[row.provenance[aiModelWatchProviderKey]];
          if (row.status != NudgeStatus.active || provider == null) continue;
          considerDeadline(row.staleAt);
          if (row.staleAt != null && !now.isBefore(row.staleAt!)) continue;
          final view = NudgeEntityView.of(row)!;
          // Snoozes and "not today" only quiet the dock, which applies them
          // itself; the deadlines refresh it when they pass.
          considerDeadline(nudgeBannerSnoozedUntil(view));
          if (nudgeBannerIsDismissedForDay(view, now)) {
            considerDeadline(nudgeBannerNextLocalMidnight(now));
          }
          entries.add((
            nudge: view,
            subjectTitle: aiModelWatchProviderName(provider, messages),
            kind: NudgeBannerKind.aiModels,
            tapRoute: '/settings/ai/provider/${provider.id}',
          ));
        }
        entries.sort(
          (a, b) => (b.nudge.activatedAt ?? b.nudge.createdAt).compareTo(
            a.nudge.activatedAt ?? a.nudge.createdAt,
          ),
        );
        if (nextDeadline != null) {
          final timer = Timer(
            nextDeadline!.difference(now),
            ref.invalidateSelf,
          );
          ref.onDispose(timer.cancel);
        }
        return entries;
      },
      name: 'activeAiModelWatchNudgesProvider',
      // It runs again when the watch state or the providers change; a timer
      // of its own would only repeat the same failure.
      retry: (_, _) => null,
    );
