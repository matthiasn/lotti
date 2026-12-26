import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/demo/copy/demo_data_copier.dart';
import 'package:lotti/features/demo/media/demo_media_catalog.dart';
import 'package:lotti/features/demo/media/demo_media_consent.dart';
import 'package:lotti/features/demo/seed/demo_ids.dart';
import 'package:lotti/features/demo/seed/demo_seed_manifest.dart';
import 'package:lotti/features/demo/seed/demo_seeder.dart';
import 'package:lotti/features/demo/state/live_world_services.dart';
import 'package:lotti/features/profiles/model/profile.dart';
import 'package:lotti/features/profiles/model/profile_context.dart';
import 'package:lotti/features/profiles/repository/profile_registry.dart';
import 'package:lotti/features/profiles/service/demo_world_creator.dart';
import 'package:lotti/features/profiles/service/profile_switcher_scope.dart';
import 'package:lotti/features/profiles/service/world_handle.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/domain_logging.dart';

/// Seeds a freshly created demo world. Injectable so gateway tests can
/// exercise the enter/reset decision logic without running the full seeder.
typedef DemoSeedRunner = Future<void> Function(
  WorldHandle world,
  Locale locale,
);

/// The UI-facing entry/exit surface for demo mode.
///
/// Deliberately NOT registered in getIt: getIt is reset on every profile
/// switch while the gateway spans the switch (it drives it). It is built on
/// demand in the UI layer from the [ProfileSwitcherScope] — see
/// [demoModeGatewayOf] — because the `ProfileSwitcher` lives above the
/// ProviderScope and survives generation rebuilds.
class DemoModeGateway {
  new({
    required this.registry,
    required this.activate,
    required this.world,
    DateTime Function()? clock,
    @visibleForTesting ProfileContext? Function()? profileContext,
    @visibleForTesting DemoSeedRunner? seedRunner,
    @visibleForTesting this.prepareCopyOverride,
    @visibleForTesting this.applyCopyOverride,
  }) : _clock = clock ?? DateTime.now,
       _profileContext = profileContext ?? (() => world.profileContext) {
    _seedRunner = seedRunner ?? _defaultSeedRunner;
  }

  /// Display name identifying THE demo profile among guest profiles
  /// (single-demo v1; the registry itself supports N guests).
  static const String demoProfileName = 'Demo';

  /// Registry at the real root; survives profile switches.
  final ProfileRegistry registry;

  /// Switches the running app to a profile id — in production this is
  /// `ProfileSwitcher.switchTo`.
  final Future<void> Function(String profileId) activate;

  /// The services of whichever world is active when they are read: the demo
  /// world's before [activate] switches away from it, the real world's after.
  final LiveWorldServices world;

  final DateTime Function() _clock;
  final ProfileContext? Function() _profileContext;
  late final DemoSeedRunner _seedRunner;

  /// Test seam replacing the read of the demo side in [exitWithCopy].
  @visibleForTesting
  final Future<DemoCopyPlan> Function(
    Set<String> selectedIds,
    Set<String> selectedAiConfigIds,
  )?
  prepareCopyOverride;

  /// Test seam replacing the write into the real side in [exitWithCopy].
  @visibleForTesting
  final Future<int> Function(DemoCopyPlan plan)? applyCopyOverride;

  Future<void> _defaultSeedRunner(WorldHandle world, Locale locale) =>
      DemoSeeder(
        world: world,
        clock: _clock,
      ).seed(locale: locale);

  /// Whether the running generation is the demo (guest) world.
  bool get isDemoActive => _profileContext()?.isGuest ?? false;

  /// The demo profile's registry entry, or null when none exists.
  Future<Profile?> findDemoProfile() async {
    final state = await registry.load();
    for (final profile in state.profiles) {
      if (profile.isGuest && profile.name == demoProfileName) {
        return profile;
      }
    }
    return null;
  }

  Future<bool> demoProfileExists() async => await findDemoProfile() != null;

  /// Enters the demo world: resumes the existing profile when its seed
  /// manifest matches the current [demoSeedVersion]; a stale profile is
  /// wiped and recreated (seeding in [locale]) ONLY when it holds no
  /// demo-created work — a stale world with user work resumes as-is, so an
  /// app upgrade that bumps the seed version can never silently destroy
  /// something the user made. [resetDemo] remains the explicit, confirmed
  /// wipe. While the demo is ALREADY active there is nothing to enter, so it
  /// degrades to the same staleness repair — see [refreshStaleDemoWorld].
  ///
  /// [downloadMedia] records that the user chose to download the demo's
  /// photos — after being shown [demoMediaBytesAwaitingChoice] — in the
  /// world about to be entered, before the switch, so the world's startup
  /// hydration sees it. False records nothing and revokes nothing: a world
  /// whose user chose earlier keeps that choice, and a reseed keeps it when it
  /// covers today's catalog ([DemoMediaConsent.coversCatalog]).
  Future<void> enterDemo({
    required Locale locale,
    bool downloadMedia = false,
  }) async {
    if (isDemoActive) {
      // Already inside: "Try the demo" has nothing to enter, but the world
      // underfoot may be stale — see [refreshStaleDemoWorld].
      await refreshStaleDemoWorld(locale: locale);
      return;
    }
    final existing = await findDemoProfile();
    var keepDownloadChoice = false;
    if (existing != null) {
      final root = registry.rootFor(existing);
      if (await _hasCurrentSeed(existing) || await _hasUserWork(existing)) {
        if (downloadMedia) await DemoMediaConsent.grant(root);
        await activate(existing.id);
        return;
      }
      keepDownloadChoice = await DemoMediaConsent.coversCatalog(root);
      await registry.deleteGuestProfile(existing.id);
    }
    await _createAndEnter(
      locale,
      downloadMedia: downloadMedia || keepDownloadChoice,
    );
  }

  /// Bytes of demo photos the next [enterDemo] would download if the user
  /// chose to, or 0 when there is nothing to ask: the demo is already
  /// active, the user already chose a download of today's size for the demo
  /// world, or every photo is on disk.
  ///
  /// A world that is not up to date is priced at the whole catalog, because
  /// [enterDemo] may wipe and reseed it; overstating a download is the safe
  /// direction, understating it is not.
  Future<int> demoMediaBytesAwaitingChoice() async {
    if (isDemoActive) return 0;
    final existing = await findDemoProfile();
    if (existing == null) return totalDemoMediaBytes(demoMediaCatalog);
    final root = registry.rootFor(existing);
    if (await DemoMediaConsent.coversCatalog(root)) return 0;
    if (!await _hasCurrentSeed(existing)) {
      return totalDemoMediaBytes(demoMediaCatalog);
    }
    return pendingDemoMediaBytes(root, demoMediaCatalog);
  }

  /// Bytes to ask about before the demo world is wiped and seeded again, or 0
  /// when there is nothing to ask: its user never chose the photos, or chose a
  /// download at least as large as today's catalog.
  Future<int> demoMediaBytesToConfirmAgain() async {
    final existing = await findDemoProfile();
    if (existing == null) return 0;
    final root = registry.rootFor(existing);
    if (!await DemoMediaConsent.isGranted(root) ||
        await DemoMediaConsent.coversCatalog(root)) {
      return 0;
    }
    return totalDemoMediaBytes(demoMediaCatalog);
  }

  /// Reseeds a stale demo world the app is ALREADY sitting in.
  ///
  /// [enterDemo]'s freshness check can only ever repair a world it is about
  /// to enter. But the active-profile marker persists across restarts, so a
  /// user who was inside the demo when an app update bumped
  /// [demoSeedVersion] boots straight back into the stale world — and
  /// "Try the demo" is a no-op there, because the demo is already active.
  /// Without this, an explicit [resetDemo] would be the only way out, and
  /// new seed content would never reach the people already in the demo.
  ///
  /// Reseeds ONLY when the active world holds no demo-created work.
  /// Preserving user work outranks freshness, exactly as on the entry path:
  /// a stale world WITH user work keeps resuming untouched, and a scan
  /// failure counts as user work. Returns whether it reseeded.
  ///
  /// No-op outside the demo world and for an up-to-date world, so it is
  /// safe to call unconditionally on every generation's first frame.
  ///
  /// [onReseedStarted] fires once the decision is made and BEFORE the wipe
  /// begins, so the caller can raise blocking progress only for the run
  /// that actually reseeds — an up-to-date world must not flash one.
  ///
  /// [confirmDownload] is asked before that when the photos have outgrown the
  /// user's earlier yes ([demoMediaBytesToConfirmAgain]). Null puts the reseed
  /// off; without the callback the world is reseeded without photos.
  Future<bool> refreshStaleDemoWorld({
    required Locale locale,
    FutureOr<void> Function()? onReseedStarted,
    Future<bool?> Function(int bytes)? confirmDownload,
  }) async {
    if (!isDemoActive) return false;
    final existing = await findDemoProfile();
    if (existing == null) return false;
    if (await _hasCurrentSeed(existing)) return false;
    if (await _activeWorldHasUserWork(existing)) return false;
    var downloadMedia = false;
    final bytes = await demoMediaBytesToConfirmAgain();
    if (bytes > 0 && confirmDownload != null) {
      final choice = await confirmDownload(bytes);
      if (choice == null) return false;
      downloadMedia = choice;
    }
    await onReseedStarted?.call();
    await resetDemo(locale: locale, downloadMedia: downloadMedia);
    return true;
  }

  /// Switches back to the real world. The demo profile is KEPT (resumable);
  /// deletion is a separate, explicit action.
  Future<void> exitDemo() => activate(Profile.realProfileId);

  /// Wipes and reseeds the demo world, then enters it. When called while the
  /// demo is active it exits to the real world first so the demo databases
  /// are closed before their directory is deleted. The user's choice to
  /// download the demo's photos carries over into the reseeded world when it
  /// covers today's catalog; [downloadMedia] records a new yes. A world whose
  /// user has not chosen stays without them.
  Future<void> resetDemo({
    required Locale locale,
    bool downloadMedia = false,
  }) async {
    if (isDemoActive) {
      await exitDemo();
    }
    final existing = await findDemoProfile();
    var keepDownloadChoice = false;
    if (existing != null) {
      keepDownloadChoice = await DemoMediaConsent.coversCatalog(
        registry.rootFor(existing),
      );
      await registry.deleteGuestProfile(existing.id);
    }
    await _createAndEnter(
      locale,
      downloadMedia: downloadMedia || keepDownloadChoice,
    );
  }

  /// Deletes the demo profile and its directory tree. Only legal while the
  /// real world is active — the registry refuses to delete the active
  /// profile, and the demo's databases must not be open during deletion.
  Future<void> deleteDemo() async {
    if (isDemoActive) {
      throw StateError('cannot delete the demo world while it is active');
    }
    final existing = await findDemoProfile();
    if (existing != null) {
      await registry.deleteGuestProfile(existing.id);
    }
  }

  /// Exits the demo, carrying the selected demo-created work over into the
  /// real world.
  ///
  /// Three phases, in this order:
  /// 1. While the DEMO generation is still active, the copier reads the full
  ///    closure into memory (ids remapped, media staged to a temp dir).
  /// 2. [exitDemo] switches the app to the real world.
  /// 3. In the REAL generation the plan is applied through the production
  ///    persistence path (`PersistenceLogic.createDbEntity`/`createLink`), so
  ///    the copies get fresh real-world vector clocks and sync enqueueing —
  ///    a direct WorldHandle write could not enqueue sync, and entities with
  ///    a null vector clock would never replicate.
  ///
  /// Returns the number of copied entities. Note this count cannot be
  /// toasted to the user: the generation switch replaces the whole widget
  /// tree mid-flow, so the exit sheet surfaces progress before the switch
  /// and the count is returned for logging/tests only.
  ///
  /// A failure while APPLYING the plan happens after the switch, when the
  /// exit sheet (and everything else in the old generation) is already
  /// gone — so it is logged here and reported through
  /// [DemoCopyFailureNotices], which the new generation's chrome
  /// (`DemoModeScaffold`) turns into a visible error toast. The error still
  /// rethrows for callers/tests.
  Future<int> exitWithCopy({
    required Set<String> selectedIds,
    Set<String> selectedAiConfigIds = const {},
  }) async {
    if (!isDemoActive) {
      throw StateError('exitWithCopy requires the demo world to be active');
    }
    if (selectedIds.isEmpty && selectedAiConfigIds.isEmpty) {
      await exitDemo();
      return 0;
    }
    final plan = await (prepareCopyOverride ?? _defaultPrepareCopy)(
      selectedIds,
      selectedAiConfigIds,
    );
    await exitDemo();
    try {
      return await (applyCopyOverride ?? _defaultApplyCopy)(plan);
    } catch (exception, stackTrace) {
      // The live world is the REAL one by now.
      world.domainLogger?.error(
        LogDomain.general,
        exception,
        stackTrace: stackTrace,
        subDomain: 'demoExitCopyApply',
      );
      DemoCopyFailureNotices.instance.report();
      rethrow;
    }
  }

  /// Reads the copy plan from the ACTIVE (demo) generation's services.
  Future<DemoCopyPlan> _defaultPrepareCopy(
    Set<String> selectedIds,
    Set<String> selectedAiConfigIds,
  ) => DemoDataCopier().prepare(
    selectedIds: selectedIds,
    selectedAiProviderIds: selectedAiConfigIds,
    sourceDb: world.journalDb,
    sourceAiConfigs: world.aiConfigs,
    sourceRoot: world.root,
  );

  /// Applies the plan against the ACTIVE (by now: real) generation.
  Future<int> _defaultApplyCopy(DemoCopyPlan plan) => DemoDataCopier().apply(
    plan,
    persistence: world.persistence,
    targetJournalDb: world.journalDb,
    targetRoot: world.root,
    targetAiConfigs: world.aiConfigs,
    targetFts: world.fts,
  );

  /// Whether [profile]'s world was seeded by the current seed content. A
  /// missing or malformed manifest reads as stale (wipe and reseed).
  Future<bool> _hasCurrentSeed(Profile profile) async {
    try {
      final manifest = await DemoSeedManifest.read(registry.rootFor(profile));
      return manifest?.isCurrentVersion ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Whether the (non-active) demo world at [profile]'s root contains
  /// demo-created work that a wipe would destroy. Opens the world's storage
  /// through a [WorldHandle] and scans RAW rows against the seed manifest —
  /// deliberately NOT the exit sheet's candidate scan, which drops
  /// non-seeded entries with inbound links (a recording or image the user
  /// attached to a seeded task) and would green-light wiping them:
  ///
  /// - journal: any non-deleted row whose id is not in the manifest;
  /// - AI: any inference provider whose id is not in the manifest (the
  ///   user's connected key). Other config types are not scanned — the app
  ///   auto-seeds prompts/backfilled models/bundled profiles inside the
  ///   demo generation without manifest entries, so a full-type scan would
  ///   read every demo world as user work and no stale world could ever
  ///   reseed.
  ///
  /// A missing/malformed manifest excludes nothing, and an unreadable world
  /// reports `true` — a scan failure can never green-light a deletion.
  Future<bool> _hasUserWork(Profile profile) async {
    WorldHandle? handle;
    try {
      handle = WorldHandle.open(registry.rootFor(profile));
      final opened = handle;
      return await _hasUserWorkIn(
        profile: profile,
        journalIds: opened.journalDb.allNonDeletedJournalEntityIds,
        journalEntities:
            opened.journalDb.getJournalEntitiesForIdsIncludingDeleted,
        definitionFingerprints: () => _definitionFingerprints(opened.journalDb),
        entryLinks: opened.journalDb.linksForEntryIdsBidirectional,
        inferenceProviders: () => AiConfigRepository(
          opened.aiConfigDb,
        ).getConfigsByType(AiConfigType.inferenceProvider),
      );
    } catch (_) {
      return true;
    } finally {
      await handle?.close();
    }
  }

  /// [_hasUserWork] for the world that is CURRENTLY active.
  ///
  /// Same predicate, different source: the active world's databases are
  /// already open in this service generation, so it reads them through
  /// [world] instead of opening a SECOND [WorldHandle] onto the same SQLite
  /// files.
  Future<bool> _activeWorldHasUserWork(Profile profile) async {
    try {
      return await _hasUserWorkIn(
        profile: profile,
        journalIds: world.journalDb.allNonDeletedJournalEntityIds,
        journalEntities:
            world.journalDb.getJournalEntitiesForIdsIncludingDeleted,
        definitionFingerprints: () => _definitionFingerprints(world.journalDb),
        entryLinks: world.journalDb.linksForEntryIdsBidirectional,
        inferenceProviders: () => world.aiConfigs.getConfigsByType(
          AiConfigType.inferenceProvider,
        ),
      );
    } catch (_) {
      return true;
    }
  }

  /// The shared user-work predicate: rows that the manifest does not claim.
  ///
  /// A missing/malformed manifest excludes nothing (so every row reads as
  /// user work), and any failure propagates to the callers, which report
  /// `true` — a scan failure can never green-light a deletion.
  Future<bool> _hasUserWorkIn({
    required Profile profile,
    required Future<List<String>> Function() journalIds,
    required Future<List<JournalEntity>> Function(Set<String>) journalEntities,
    required Future<Map<String, String>> Function() definitionFingerprints,
    required Future<List<EntryLink>> Function(Set<String> ids) entryLinks,
    required Future<List<AiConfig>> Function() inferenceProviders,
  }) async {
    DemoSeedManifest? manifest;
    try {
      manifest = await DemoSeedManifest.read(registry.rootFor(profile));
    } catch (_) {
      manifest = null;
    }
    final seededJournalIds = {...?manifest?.seededJournalIds};
    final seededAiIds = {...?manifest?.seededAiConfigIds};
    final seededDefinitionIds = {...?manifest?.seededDefinitionIds};

    final ids = await journalIds();
    if (ids.any((id) => !seededJournalIds.contains(id))) {
      return true;
    }
    if (manifest != null && seededJournalIds.isNotEmpty) {
      final seededRows = await journalEntities(seededJournalIds);
      if (seededRows.length != seededJournalIds.length) {
        return true;
      }
      final baseline = manifest.seededJournalUpdatedAt;
      if (baseline != null &&
          seededRows.any(
            (entity) => baseline[entity.meta.id] != entity.meta.updatedAt,
          )) {
        return true;
      }
    }
    final currentDefinitions = await definitionFingerprints();
    final baselineDefinitions = manifest?.seededDefinitionFingerprints;
    final definitionsChanged = baselineDefinitions != null
        ? currentDefinitions.length != baselineDefinitions.length ||
              currentDefinitions.entries.any(
                (entry) => baselineDefinitions[entry.key] != entry.value,
              )
        : currentDefinitions.length != seededDefinitionIds.length ||
              !currentDefinitions.keys.toSet().containsAll(seededDefinitionIds);
    if (definitionsChanged) {
      return true;
    }
    final links = await entryLinks(seededJournalIds);
    if (links.any(
      (link) => link.hidden != true && !_isSeededLink(manifest, link),
    )) {
      return true;
    }
    final providers = await inferenceProviders();
    return providers.any((config) => !seededAiIds.contains(config.id));
  }

  Future<Map<String, String>> _definitionFingerprints(JournalDb db) async {
    final definitions = [
      ...await db.getAllCategories(),
      ...await db.getAllLabelDefinitions(),
      ...await db.getAllHabitDefinitions(),
    ];
    return {
      for (final definition in definitions)
        definition.id: jsonEncode(definition.toJson()),
    };
  }

  /// Legacy v4 manifests did not record seeded link IDs. Their links were
  /// all deterministic, so their established id scheme remains a safe
  /// compatibility inventory while v5+ manifests use their exact IDs.
  static bool _isSeededLink(DemoSeedManifest? manifest, EntryLink link) {
    final seededLinkIds = manifest?.seededLinkIds;
    if (seededLinkIds != null) return seededLinkIds.contains(link.id);
    return link.id == demoUuid('manual-habitat-time-link') ||
        link.id == demoUuid('link-${link.fromId}-${link.toId}');
  }

  Future<void> _createAndEnter(
    Locale locale, {
    required bool downloadMedia,
  }) async {
    await DemoWorldCreator(
      registry: registry,
      activate: activate,
    ).createAndActivate(
      name: demoProfileName,
      seed: (world) async {
        await _seedRunner(world, locale);
        // Before the switch, so the new world's startup hydration sees it.
        if (downloadMedia) await DemoMediaConsent.grant(world.root);
      },
    );
  }
}

/// Cross-generation mailbox for demo copy-apply failures.
///
/// [DemoModeGateway.exitWithCopy] applies the plan AFTER the profile switch
/// has replaced the whole widget tree, so the exit sheet that started the
/// copy is gone by the time a failure can happen and no messenger from the
/// old generation survives. This notifier deliberately lives outside getIt
/// (which the switch resets) and outside the tree (which the switch
/// replaces): the gateway reports into it, and the new generation's chrome
/// (`DemoModeScaffold`) subscribes and toasts the failure — draining a
/// report that landed before it mounted via [consume].
class DemoCopyFailureNotices extends ChangeNotifier {
  new _();

  static final DemoCopyFailureNotices instance = DemoCopyFailureNotices._();

  bool _pending = false;

  /// Records a copy-apply failure and notifies any mounted listener.
  void report() {
    _pending = true;
    notifyListeners();
  }

  /// One-shot read-and-clear: `true` exactly once per reported failure, so
  /// rebuilds and multiple listeners can never toast the same failure twice.
  bool consume() {
    final pending = _pending;
    _pending = false;
    return pending;
  }

  @visibleForTesting
  void reset() => _pending = false;
}

/// Builds a gateway from the ambient [ProfileSwitcherScope]. Throws (via the
/// scope's assert) outside a scope; use [maybeDemoModeGatewayOf] where a
/// missing scope is a legal state (bare widget tests).
DemoModeGateway demoModeGatewayOf(BuildContext context) {
  final switcher = ProfileSwitcherScope.of(context);
  return DemoModeGateway(
    registry: switcher.registry,
    activate: switcher.switchTo,
    world: const GetItLiveWorldServices(),
  );
}

/// Like [demoModeGatewayOf], but null when no [ProfileSwitcherScope] is
/// mounted above [context].
DemoModeGateway? maybeDemoModeGatewayOf(BuildContext context) {
  final switcher = ProfileSwitcherScope.maybeOf(context);
  if (switcher == null) return null;
  return DemoModeGateway(
    registry: switcher.registry,
    activate: switcher.switchTo,
    world: const GetItLiveWorldServices(),
  );
}

/// Whether the journal is truly empty (zero rows, including deleted) — the
/// gate that distinguishes "nothing exists yet" from a filter with no
/// matches for the empty-state demo CTA. Counts again on every change until
/// there is an entry; after that the answer cannot change back.
final demoJournalEmptyProvider = FutureProvider<bool>((ref) async {
  if (!getIt.isRegistered<JournalDb>()) return false;
  // Before the count, so that an entry made during it is not missed.
  final changes = ref
      .read(updateNotificationsProvider)
      .updateStream
      .listen((_) => ref.invalidateSelf());
  ref.onDispose(changes.cancel);
  final count = await ref.read(journalDbProvider).countAllJournalEntries();
  if (count > 0) await changes.cancel();
  return count == 0;
});
