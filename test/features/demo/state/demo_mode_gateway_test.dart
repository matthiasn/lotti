import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/demo/copy/demo_data_copier.dart';
import 'package:lotti/features/demo/media/demo_media_catalog.dart';
import 'package:lotti/features/demo/media/demo_media_consent.dart';
import 'package:lotti/features/demo/seed/demo_seed_manifest.dart';
import 'package:lotti/features/demo/seed/demo_seed_text.dart';
import 'package:lotti/features/demo/seed/demo_world.dart';
import 'package:lotti/features/demo/state/demo_mode_gateway.dart';
import 'package:lotti/features/profiles/model/profile.dart';
import 'package:lotti/features/profiles/model/profile_context.dart';
import 'package:lotti/features/profiles/repository/profile_registry.dart';
import 'package:lotti/features/profiles/service/profile_switcher_scope.dart';
import 'package:lotti/features/profiles/service/world_handle.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;

import '../../../helpers/entity_factories.dart';
import '../../../helpers/fallbacks.dart';
import '../../../helpers/fts5_stubs.dart';
import '../../../helpers/service_overrides.dart';
import '../../../mocks/mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(registerAllFallbackValues);
  late Directory realRoot;
  late ProfileRegistry registry;
  late List<String> activated;
  late List<String> seededLocales;
  ProfileContext? activeContext;
  late MockLiveWorldServices world;

  DemoModeGateway buildGateway({
    Future<DemoCopyPlan> Function(Set<String>, Set<String>)? prepareCopy,
    Future<int> Function(DemoCopyPlan)? applyCopy,
  }) {
    return DemoModeGateway(
      registry: registry,
      world: world,
      activate: (id) async => activated.add(id),
      profileContext: () => activeContext,
      seedRunner: (world, locale) async {
        seededLocales.add(locale.toLanguageTag());
        // Minimal marker write proving the seed ran against THIS world; the
        // manifest is what enterDemo consults on the next entry.
        await DemoSeedManifest(
          seedVersion: demoSeedVersion,
          seededAt: DateTime.utc(2026, 8, 5),
          localeTag: locale.toLanguageTag(),
          seededJournalIds: const [],
          seededDefinitionIds: const [],
          seededAiConfigIds: const [],
        ).write(world.root);
      },
      prepareCopyOverride: prepareCopy,
      applyCopyOverride: applyCopy,
    );
  }

  ProfileContext guestContext(Profile profile) => ProfileContext.forProfile(
    profile: profile,
    root: registry.rootFor(profile),
  );

  setUp(() {
    realRoot = Directory.systemTemp.createTempSync('lotti_gateway_');
    registry = ProfileRegistry(realRoot: realRoot);
    activated = [];
    seededLocales = [];
    activeContext = null;
    world = MockLiveWorldServices();
  });

  tearDown(() async {
    if (realRoot.existsSync()) {
      await realRoot.delete(recursive: true);
    }
  });

  group('enterDemo', () {
    test('first entry creates the Demo guest profile, seeds it in the given '
        'locale, and activates it', () async {
      final gateway = buildGateway();
      expect(await gateway.demoProfileExists(), isFalse);

      await gateway.enterDemo(locale: const Locale('de'));

      final profile = await gateway.findDemoProfile();
      expect(profile, isNotNull);
      expect(profile!.name, DemoModeGateway.demoProfileName);
      expect(profile.isGuest, isTrue);
      expect(seededLocales, ['de']);
      expect(activated, [profile.id]);
      // The seed ran against the new profile's own root.
      final manifest = await DemoSeedManifest.read(registry.rootFor(profile));
      expect(manifest?.localeTag, 'de');
    });

    test(
      're-entry with a current manifest resumes WITHOUT reseeding',
      () async {
        final gateway = buildGateway();
        await gateway.enterDemo(locale: const Locale('en'));
        final first = (await gateway.findDemoProfile())!;
        activated.clear();
        seededLocales.clear();

        await gateway.enterDemo(locale: const Locale('en'));

        expect(seededLocales, isEmpty, reason: 'must resume, not reseed');
        expect(activated, [first.id]);
        expect((await gateway.findDemoProfile())!.id, first.id);
      },
    );

    test('a stale manifest wipes and recreates the demo profile', () async {
      final gateway = buildGateway();
      await gateway.enterDemo(locale: const Locale('en'));
      final first = (await gateway.findDemoProfile())!;
      // Rewrite the manifest as if seeded by an older app version.
      await DemoSeedManifest(
        seedVersion: demoSeedVersion - 1,
        seededAt: DateTime.utc(2026),
        localeTag: 'en',
        seededJournalIds: const [],
        seededDefinitionIds: const [],
        seededAiConfigIds: const [],
      ).write(registry.rootFor(first));
      activated.clear();
      seededLocales.clear();

      await gateway.enterDemo(locale: const Locale('fr'));

      final second = (await gateway.findDemoProfile())!;
      expect(second.id, isNot(first.id));
      expect(seededLocales, ['fr']);
      expect(activated, [second.id]);
      expect(registry.rootFor(first).existsSync(), isFalse);
    });

    test('a stale manifest with demo-created work resumes instead of wiping '
        '— an app upgrade must never silently destroy user work', () async {
      final gateway = buildGateway();
      await gateway.enterDemo(locale: const Locale('en'));
      final first = (await gateway.findDemoProfile())!;
      final root = registry.rootFor(first);
      // Seeded by an older app version...
      await DemoSeedManifest(
        seedVersion: demoSeedVersion - 1,
        seededAt: DateTime.utc(2026),
        localeTag: 'en',
        seededJournalIds: const ['seeded-task'],
        seededDefinitionIds: const [],
        seededAiConfigIds: const [],
      ).write(root);
      // ...and holding work the user created there since.
      final work = WorldHandle.open(root);
      await work.writeJournalEntity(
        TestTaskFactory.create(id: 'user-task', title: 'My own mission'),
      );
      await work.close();
      activated.clear();
      seededLocales.clear();

      await gateway.enterDemo(locale: const Locale('fr'));

      expect(seededLocales, isEmpty, reason: 'must resume, never reseed');
      expect(activated, [first.id]);
      expect((await gateway.findDemoProfile())!.id, first.id);
      expect(root.existsSync(), isTrue);
    });

    test('a stale manifest whose only user work is ATTACHED to a seeded task '
        '(inbound link) still resumes — the reseed guard must scan raw rows, '
        'not copy-offer roots', () async {
      final gateway = buildGateway();
      await gateway.enterDemo(locale: const Locale('en'));
      final first = (await gateway.findDemoProfile())!;
      final root = registry.rootFor(first);
      await DemoSeedManifest(
        seedVersion: demoSeedVersion - 1,
        seededAt: DateTime.utc(2026),
        localeTag: 'en',
        seededJournalIds: const ['seeded-task'],
        seededDefinitionIds: const [],
        seededAiConfigIds: const [],
      ).write(root);
      final work = WorldHandle.open(root);
      await work.writeJournalEntity(
        TestTaskFactory.create(id: 'seeded-task', title: 'Seeded mission'),
      );
      // The user's only creation: a note linked UNDER the seeded task. The
      // exit sheet's candidate scan drops it (inbound link), so a guard
      // built on that scan would wipe it.
      await work.writeJournalEntity(
        JournalEntry(
          meta: TestMetadataFactory.create(id: 'attached-note'),
          entryText: const EntryText(plainText: 'My recording notes'),
        ),
      );
      await work.writeEntryLink(
        EntryLink.basic(
          id: 'link-attached',
          fromId: 'seeded-task',
          toId: 'attached-note',
          createdAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
          vectorClock: null,
        ),
      );
      await work.close();
      activated.clear();
      seededLocales.clear();

      await gateway.enterDemo(locale: const Locale('en'));

      expect(
        seededLocales,
        isEmpty,
        reason: 'the attached note is user work — never reseed over it',
      );
      expect(activated, [first.id]);
      expect(root.existsSync(), isTrue);
    });

    test('a stale v4 manifest with only a user-created link between seeded '
        'tasks resumes instead of losing that relationship', () async {
      final gateway = buildGateway();
      await gateway.enterDemo(locale: const Locale('en'));
      final first = (await gateway.findDemoProfile())!;
      final root = registry.rootFor(first);
      await DemoSeedManifest(
        seedVersion: demoSeedVersion - 1,
        seededAt: DateTime.utc(2026),
        localeTag: 'en',
        seededJournalIds: const ['seeded-task-a', 'seeded-task-b'],
        seededDefinitionIds: const [],
        seededAiConfigIds: const [],
      ).write(root);
      final work = WorldHandle.open(root);
      await work.writeJournalEntity(
        TestTaskFactory.create(id: 'seeded-task-a', title: 'Seeded A'),
      );
      await work.writeJournalEntity(
        TestTaskFactory.create(id: 'seeded-task-b', title: 'Seeded B'),
      );
      await work.writeEntryLink(
        EntryLink.basic(
          id: 'user-created-link',
          fromId: 'seeded-task-a',
          toId: 'seeded-task-b',
          createdAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
          vectorClock: null,
        ),
      );
      await work.close();
      activated.clear();
      seededLocales.clear();

      await gateway.enterDemo(locale: const Locale('en'));

      expect(seededLocales, isEmpty);
      expect(activated, [first.id]);
      expect(root.existsSync(), isTrue);
    });

    test(
      'a stale manifest inventories its seeded links before reseeding',
      () async {
        final gateway = buildGateway();
        await gateway.enterDemo(locale: const Locale('en'));
        final first = (await gateway.findDemoProfile())!;
        final root = registry.rootFor(first);
        await DemoSeedManifest(
          seedVersion: demoSeedVersion - 1,
          seededAt: DateTime.utc(2026),
          localeTag: 'en',
          seededJournalIds: const ['seeded-task-a', 'seeded-task-b'],
          seededDefinitionIds: const [],
          seededAiConfigIds: const [],
          seededLinkIds: const ['seeded-link'],
        ).write(root);
        final work = WorldHandle.open(root);
        await work.writeJournalEntity(
          TestTaskFactory.create(id: 'seeded-task-a', title: 'Seeded A'),
        );
        await work.writeJournalEntity(
          TestTaskFactory.create(id: 'seeded-task-b', title: 'Seeded B'),
        );
        await work.writeEntryLink(
          EntryLink.basic(
            id: 'seeded-link',
            fromId: 'seeded-task-a',
            toId: 'seeded-task-b',
            createdAt: DateTime.utc(2026),
            updatedAt: DateTime.utc(2026),
            vectorClock: null,
          ),
        );
        await work.close();
        activated.clear();
        seededLocales.clear();

        await gateway.enterDemo(locale: const Locale('en'));

        expect(seededLocales, ['en']);
        expect(activated, isNotEmpty);
        expect((await gateway.findDemoProfile())!.id, isNot(first.id));
      },
    );

    test('a stale manifest with only a user-connected AI provider (their '
        'API key) also resumes instead of wiping', () async {
      final gateway = buildGateway();
      await gateway.enterDemo(locale: const Locale('en'));
      final first = (await gateway.findDemoProfile())!;
      final root = registry.rootFor(first);
      await DemoSeedManifest(
        seedVersion: demoSeedVersion - 1,
        seededAt: DateTime.utc(2026),
        localeTag: 'en',
        seededJournalIds: const [],
        seededDefinitionIds: const [],
        seededAiConfigIds: const ['fixture-provider'],
      ).write(root);
      final work = WorldHandle.open(root);
      await work.writeAiConfig(
        AiConfig.inferenceProvider(
          id: 'user-provider',
          baseUrl: 'https://example.test',
          apiKey: 'real-key',
          name: 'My real provider',
          createdAt: DateTime.utc(2026),
          inferenceProviderType: InferenceProviderType.gemini,
        ),
      );
      await work.close();
      activated.clear();
      seededLocales.clear();

      await gateway.enterDemo(locale: const Locale('en'));

      expect(seededLocales, isEmpty);
      expect(activated, [first.id]);
    });

    test(
      'a missing manifest (never seeded) also wipes and recreates',
      () async {
        final orphan = await registry.createGuestProfile(name: 'Demo');
        final gateway = buildGateway();

        await gateway.enterDemo(locale: const Locale('en'));

        final current = (await gateway.findDemoProfile())!;
        expect(current.id, isNot(orphan.id));
        expect(seededLocales, ['en']);
      },
    );

    test('is a no-op while an up-to-date demo is already active', () async {
      final gateway = buildGateway();
      await gateway.enterDemo(locale: const Locale('en'));
      activeContext = guestContext((await gateway.findDemoProfile())!);
      activated.clear();
      seededLocales.clear();

      await gateway.enterDemo(locale: const Locale('en'));

      expect(activated, isEmpty);
      expect(seededLocales, isEmpty);
    });

    test('ignores guest profiles with other names (registry supports N '
        'guests; v1 owns only the one named Demo)', () async {
      await registry.createGuestProfile(name: 'Scratch');
      final gateway = buildGateway();
      expect(await gateway.demoProfileExists(), isFalse);
    });
  });

  // The boot path: the active-profile marker persists across restarts, so a
  // user who was inside the demo when a seed bump shipped comes back INTO
  // the stale world. enterDemo's freshness check never runs for them.
  group('refreshStaleDemoWorld', () {
    tearDown(() async {
      await getIt.reset();
    });

    /// Makes the demo world's storage the LIVE generation's services — what
    /// the gateway reads instead of opening a second WorldHandle onto files
    /// this process already has open.
    WorldHandle activateGeneration(Profile demo) {
      final handle = WorldHandle.open(registry.rootFor(demo));
      addTearDown(handle.close);
      activeContext = guestContext(demo);
      final aiConfigs = AiConfigRepository(handle.aiConfigDb);
      when(() => world.journalDb).thenReturn(handle.journalDb);
      when(() => world.aiConfigs).thenReturn(aiConfigs);
      return handle;
    }

    Future<void> writeManifest(
      Profile demo, {
      required int seedVersion,
      List<String> seededJournalIds = const [],
      Map<String, DateTime>? seededJournalUpdatedAt,
      List<String> seededDefinitionIds = const [],
      Map<String, String>? seededDefinitionFingerprints,
    }) => DemoSeedManifest(
      seedVersion: seedVersion,
      seededAt: DateTime.utc(2026),
      localeTag: 'en',
      seededJournalIds: seededJournalIds,
      seededDefinitionIds: seededDefinitionIds,
      seededAiConfigIds: const [],
      seededJournalUpdatedAt: seededJournalUpdatedAt,
      seededDefinitionFingerprints: seededDefinitionFingerprints,
    ).write(registry.rootFor(demo));

    test('a stale world holding no user work is wiped and reseeded with the '
        'current content', () async {
      final gateway = buildGateway();
      await gateway.enterDemo(locale: const Locale('en'));
      final stale = (await gateway.findDemoProfile())!;
      await writeManifest(stale, seedVersion: demoSeedVersion - 1);
      activateGeneration(stale);
      activated.clear();
      seededLocales.clear();

      final reseeded = await gateway.refreshStaleDemoWorld(
        locale: const Locale('fr'),
      );

      expect(reseeded, isTrue);
      final fresh = (await gateway.findDemoProfile())!;
      expect(fresh.id, isNot(stale.id), reason: 'a brand new world');
      expect(seededLocales, ['fr']);
      // Exits to the real world first so the stale databases are closed
      // before their directory is deleted, then enters the new world.
      expect(activated, [Profile.realProfileId, fresh.id]);
      expect(registry.rootFor(stale).existsSync(), isFalse);
      final manifest = await DemoSeedManifest.read(registry.rootFor(fresh));
      expect(manifest!.seedVersion, demoSeedVersion);
    });

    test('a stale world holding user work RESUMES untouched — preserving '
        'what the user made outranks seed freshness', () async {
      final gateway = buildGateway();
      await gateway.enterDemo(locale: const Locale('en'));
      final stale = (await gateway.findDemoProfile())!;
      await writeManifest(
        stale,
        seedVersion: demoSeedVersion - 1,
        seededJournalIds: const ['seeded-task'],
      );
      final handle = activateGeneration(stale);
      await handle.writeJournalEntity(
        TestTaskFactory.create(id: 'user-task', title: 'My own mission'),
      );
      activated.clear();
      seededLocales.clear();

      final reseeded = await gateway.refreshStaleDemoWorld(
        locale: const Locale('fr'),
      );

      expect(reseeded, isFalse);
      expect(seededLocales, isEmpty, reason: 'never reseed over user work');
      expect(activated, isEmpty, reason: 'no switch at all — just resume');
      expect((await gateway.findDemoProfile())!.id, stale.id);
      expect(registry.rootFor(stale).existsSync(), isTrue);
      expect(
        await handle.journalDb.journalEntityById('user-task'),
        isNotNull,
        reason: 'the user-created task survived the boot',
      );
    });

    test('a stale world preserves edits to a seeded row', () async {
      final gateway = buildGateway();
      await gateway.enterDemo(locale: const Locale('en'));
      final stale = (await gateway.findDemoProfile())!;
      final handle = activateGeneration(stale);
      await handle.writeJournalEntity(
        TestTaskFactory.create(id: 'seeded-task', title: 'Seeded mission'),
      );
      final seeded = await handle.journalDb.journalEntityById('seeded-task');
      await writeManifest(
        stale,
        seedVersion: demoSeedVersion - 1,
        seededJournalIds: const ['seeded-task'],
        seededJournalUpdatedAt: {'seeded-task': seeded!.meta.updatedAt},
      );
      await handle.writeJournalEntity(
        TestTaskFactory.create(
          id: 'seeded-task',
          title: 'Edited mission',
          createdAt: DateTime.utc(2026, 8, 6),
        ),
      );

      final reseeded = await gateway.refreshStaleDemoWorld(
        locale: const Locale('fr'),
      );

      expect(reseeded, isFalse);
      expect((await gateway.findDemoProfile())!.id, stale.id);
      final preserved = await handle.journalDb.journalEntityById('seeded-task');
      expect(preserved, isNotNull);
      expect((preserved! as Task).data.title, 'Edited mission');
    });

    test('a stale world preserves edits to a seeded definition', () async {
      final gateway = buildGateway();
      await gateway.enterDemo(locale: const Locale('en'));
      final stale = (await gateway.findDemoProfile())!;
      final handle = activateGeneration(stale);
      final category = ManualDemoWorld.penguinLogistics().categories.first;
      await handle.writeEntityDefinition(category);
      await writeManifest(
        stale,
        seedVersion: demoSeedVersion - 1,
        seededDefinitionIds: [category.id],
        seededDefinitionFingerprints: {
          category.id: jsonEncode(category.toJson()),
        },
      );
      // An edit is stamped after the seed it changes.
      await handle.writeEntityDefinition(
        category.copyWith(
          name: 'Edited',
          updatedAt: category.updatedAt.add(const Duration(minutes: 1)),
        ),
      );

      expect(
        await gateway.refreshStaleDemoWorld(locale: const Locale('fr')),
        isFalse,
      );
      expect((await gateway.findDemoProfile())!.id, stale.id);
    });

    test('a stale world preserves a deleted seeded row', () async {
      final gateway = buildGateway();
      await gateway.enterDemo(locale: const Locale('en'));
      final stale = (await gateway.findDemoProfile())!;
      activateGeneration(stale);
      await writeManifest(
        stale,
        seedVersion: demoSeedVersion - 1,
        seededJournalIds: const ['deleted-seeded-row'],
      );

      expect(
        await gateway.refreshStaleDemoWorld(locale: const Locale('fr')),
        isFalse,
      );
      expect((await gateway.findDemoProfile())!.id, stale.id);
    });

    test('a world on the current seed version is left alone', () async {
      final gateway = buildGateway();
      await gateway.enterDemo(locale: const Locale('en'));
      final current = (await gateway.findDemoProfile())!;
      activateGeneration(current);
      activated.clear();
      seededLocales.clear();

      final reseeded = await gateway.refreshStaleDemoWorld(
        locale: const Locale('fr'),
      );

      expect(reseeded, isFalse);
      expect(activated, isEmpty);
      expect(seededLocales, isEmpty);
      expect((await gateway.findDemoProfile())!.id, current.id);
    });

    test(
      'is a no-op in the real world, however stale the demo profile',
      () async {
        final gateway = buildGateway();
        await gateway.enterDemo(locale: const Locale('en'));
        final stale = (await gateway.findDemoProfile())!;
        await writeManifest(stale, seedVersion: demoSeedVersion - 1);
        // Back in the real world: activeContext stays null.
        activated.clear();
        seededLocales.clear();

        expect(
          await gateway.refreshStaleDemoWorld(locale: const Locale('fr')),
          isFalse,
        );
        expect(activated, isEmpty);
        expect(seededLocales, isEmpty);
        expect(registry.rootFor(stale).existsSync(), isTrue);
      },
    );

    test('onReseedStarted fires only for a run that actually reseeds, and '
        'before the wipe', () async {
      final gateway = buildGateway();
      await gateway.enterDemo(locale: const Locale('en'));
      final stale = (await gateway.findDemoProfile())!;
      final staleRoot = registry.rootFor(stale);
      await writeManifest(stale, seedVersion: demoSeedVersion - 1);
      activateGeneration(stale);

      var startedWithWorldIntact = 0;
      await gateway.refreshStaleDemoWorld(
        locale: const Locale('en'),
        onReseedStarted: () {
          if (staleRoot.existsSync()) startedWithWorldIntact++;
        },
      );
      expect(startedWithWorldIntact, 1);

      // The fresh world is current, so a second pass decides against
      // reseeding and must not raise progress at all.
      final fresh = (await gateway.findDemoProfile())!;
      activateGeneration(fresh);
      var startedAgain = 0;
      await gateway.refreshStaleDemoWorld(
        locale: const Locale('en'),
        onReseedStarted: () => startedAgain++,
      );
      expect(startedAgain, 0);
    });

    test('enterDemo delegates to it when the demo is already active, so the '
        '"Try the demo" tap is no longer a dead end', () async {
      final gateway = buildGateway();
      await gateway.enterDemo(locale: const Locale('en'));
      final stale = (await gateway.findDemoProfile())!;
      await writeManifest(stale, seedVersion: demoSeedVersion - 1);
      activateGeneration(stale);
      activated.clear();
      seededLocales.clear();

      await gateway.enterDemo(locale: const Locale('it'));

      final fresh = (await gateway.findDemoProfile())!;
      expect(fresh.id, isNot(stale.id));
      expect(seededLocales, ['it']);
    });
  });

  test('exitDemo activates the real profile and keeps the demo', () async {
    final gateway = buildGateway();
    await gateway.enterDemo(locale: const Locale('en'));
    final demo = (await gateway.findDemoProfile())!;
    activeContext = guestContext(demo);
    activated.clear();

    await gateway.exitDemo();

    expect(activated, [Profile.realProfileId]);
    expect(await gateway.demoProfileExists(), isTrue);
    expect(registry.rootFor(demo).existsSync(), isTrue);
  });

  group('resetDemo', () {
    test('while active: exits to real first, then deletes, recreates and '
        're-enters', () async {
      final gateway = buildGateway();
      await gateway.enterDemo(locale: const Locale('en'));
      final first = (await gateway.findDemoProfile())!;
      activeContext = guestContext(first);
      activated.clear();
      seededLocales.clear();

      // The registry refuses to delete the active profile, so resetDemo
      // must persist the real marker before deleting. Mirror the real
      // switcher: activation updates the registry's active marker.
      final gatewayWithMarker = DemoModeGateway(
        registry: registry,
        world: world,
        activate: (id) async {
          activated.add(id);
          await registry.setActiveProfile(id);
          if (id == Profile.realProfileId) activeContext = null;
        },
        profileContext: () => activeContext,
        seedRunner: (world, locale) async =>
            seededLocales.add(locale.toLanguageTag()),
      );
      await registry.setActiveProfile(first.id);

      await gatewayWithMarker.resetDemo(locale: const Locale('en'));

      final second = (await gatewayWithMarker.findDemoProfile())!;
      expect(second.id, isNot(first.id));
      expect(registry.rootFor(first).existsSync(), isFalse);
      expect(seededLocales, ['en']);
      expect(activated.first, Profile.realProfileId);
      expect(activated.last, second.id);
    });

    test(
      'from the real world: deletes and recreates without an exit hop',
      () async {
        final gateway = buildGateway();
        await gateway.enterDemo(locale: const Locale('en'));
        final first = (await gateway.findDemoProfile())!;
        activated.clear();
        seededLocales.clear();

        await gateway.resetDemo(locale: const Locale('de'));

        final second = (await gateway.findDemoProfile())!;
        expect(second.id, isNot(first.id));
        expect(activated, [second.id]);
        expect(seededLocales, ['de']);
      },
    );
  });

  group('deleteDemo', () {
    test('removes the profile and its directory tree', () async {
      final gateway = buildGateway();
      await gateway.enterDemo(locale: const Locale('en'));
      final demo = (await gateway.findDemoProfile())!;

      await gateway.deleteDemo();

      expect(await gateway.demoProfileExists(), isFalse);
      expect(registry.rootFor(demo).existsSync(), isFalse);
    });

    test('throws while the demo is active', () async {
      final gateway = buildGateway();
      await gateway.enterDemo(locale: const Locale('en'));
      activeContext = guestContext((await gateway.findDemoProfile())!);

      await expectLater(gateway.deleteDemo, throwsStateError);
      expect(await gateway.demoProfileExists(), isTrue);
    });

    test('is a no-op when no demo profile exists', () async {
      final gateway = buildGateway();
      await gateway.deleteDemo();
      expect(await gateway.demoProfileExists(), isFalse);
    });
  });

  group('exitWithCopy', () {
    const plan = DemoCopyPlan(
      entities: [],
      links: [],
      definitions: [],
      media: [],
    );

    test(
      'prepares from the demo side BEFORE the switch and applies AFTER',
      () async {
        final order = <String>[];
        final gateway = DemoModeGateway(
          registry: registry,
          world: world,
          activate: (id) async => order.add('activate:$id'),
          profileContext: () => activeContext,
          seedRunner: (_, _) async {},
          prepareCopyOverride: (ids, aiIds) async {
            order.add('prepare:${ids.single}+${aiIds.single}');
            return plan;
          },
          applyCopyOverride: (received) async {
            order.add('apply');
            expect(identical(received, plan), isTrue);
            return 4;
          },
        );
        final demo = await registry.createGuestProfile(name: 'Demo');
        activeContext = guestContext(demo);

        final copied = await gateway.exitWithCopy(
          selectedIds: {'task-1'},
          selectedAiConfigIds: {'provider-1'},
        );

        expect(copied, 4);
        expect(order, ['prepare:task-1+provider-1', 'activate:real', 'apply']);
      },
    );

    test('empty selection just exits', () async {
      var prepared = false;
      final gateway = buildGateway(
        prepareCopy: (_, _) async {
          prepared = true;
          return plan;
        },
        applyCopy: (_) async => 0,
      );
      final demo = await registry.createGuestProfile(name: 'Demo');
      activeContext = guestContext(demo);

      final copied = await gateway.exitWithCopy(selectedIds: {});

      expect(copied, 0);
      expect(prepared, isFalse);
      expect(activated, [Profile.realProfileId]);
    });

    test('an AI-only selection still runs the copy crossing', () async {
      Set<String>? journalIds;
      Set<String>? aiIds;
      final gateway = buildGateway(
        prepareCopy: (ids, selectedAiIds) async {
          journalIds = ids;
          aiIds = selectedAiIds;
          return plan;
        },
        applyCopy: (_) async => 1,
      );
      final demo = await registry.createGuestProfile(name: 'Demo');
      activeContext = guestContext(demo);

      final copied = await gateway.exitWithCopy(
        selectedIds: {},
        selectedAiConfigIds: {'provider-1'},
      );

      expect(copied, 1);
      expect(journalIds, isEmpty);
      expect(aiIds, {'provider-1'});
      expect(activated, [Profile.realProfileId]);
    });

    test('throws outside the demo world', () async {
      final gateway = buildGateway();
      await expectLater(
        () => gateway.exitWithCopy(selectedIds: {'x'}),
        throwsStateError,
      );
    });

    test('an apply failure AFTER the switch is logged, reported through the '
        'cross-generation notice, and still rethrown', () async {
      DemoCopyFailureNotices.instance.reset();
      addTearDown(DemoCopyFailureNotices.instance.reset);
      final logger = MockDomainLogger();
      when(() => world.domainLogger).thenReturn(logger);
      var notified = 0;
      void onNotice() => notified++;
      DemoCopyFailureNotices.instance.addListener(onNotice);
      addTearDown(
        () => DemoCopyFailureNotices.instance.removeListener(onNotice),
      );
      final gateway = buildGateway(
        prepareCopy: (_, _) async => plan,
        applyCopy: (_) async => throw StateError('media move failed'),
      );
      final demo = await registry.createGuestProfile(name: 'Demo');
      activeContext = guestContext(demo);

      await expectLater(
        () => gateway.exitWithCopy(selectedIds: {'task-1'}),
        throwsStateError,
      );

      expect(
        activated,
        [Profile.realProfileId],
        reason: 'the failure happened after the switch back',
      );
      expect(notified, 1, reason: 'a mounted survivor must be poked');
      expect(
        DemoCopyFailureNotices.instance.consume(),
        isTrue,
        reason: 'a survivor mounting later must still find the pending notice',
      );
      verify(
        () => logger.error(
          LogDomain.general,
          any(),
          stackTrace: any(named: 'stackTrace'),
          subDomain: 'demoExitCopyApply',
        ),
      ).called(1);
    });

    test('a prepare failure BEFORE the switch never trips the copy-failure '
        'notice — the exit sheet is still mounted to surface it', () async {
      DemoCopyFailureNotices.instance.reset();
      addTearDown(DemoCopyFailureNotices.instance.reset);
      final gateway = buildGateway(
        prepareCopy: (_, _) async => throw StateError('demo read failed'),
        applyCopy: (_) async => 0,
      );
      final demo = await registry.createGuestProfile(name: 'Demo');
      activeContext = guestContext(demo);

      await expectLater(
        () => gateway.exitWithCopy(selectedIds: {'task-1'}),
        throwsStateError,
      );

      expect(activated, isEmpty, reason: 'no switch happened');
      expect(DemoCopyFailureNotices.instance.consume(), isFalse);
    });
  });

  group('default seams (no test overrides)', () {
    tearDown(() async {
      await getIt.reset();
    });

    test('the default profile-context read resolves the live '
        'generation', () async {
      final gateway = DemoModeGateway(
        registry: registry,
        world: world,
        activate: (id) async => activated.add(id),
      );
      expect(
        gateway.isDemoActive,
        isFalse,
        reason: 'no ProfileContext means the real world',
      );

      final demo = await registry.createGuestProfile(name: 'Demo');
      when(() => world.profileContext).thenReturn(guestContext(demo));

      expect(
        gateway.isDemoActive,
        isTrue,
        reason: 'a guest ProfileContext IS the demo generation',
      );
    });

    test('the default seed runner runs the real DemoSeeder against the '
        'freshly created world, in the requested locale', () async {
      getIt.registerSingleton<EntitiesCacheService>(MockEntitiesCacheService());
      final gateway = DemoModeGateway(
        registry: registry,
        world: world,
        activate: (id) async => activated.add(id),
        profileContext: () => activeContext,
        clock: () => DateTime(2026, 8, 5, 10),
      );

      await gateway.enterDemo(locale: const Locale('fr'));

      final profile = (await gateway.findDemoProfile())!;
      final manifest = await DemoSeedManifest.read(registry.rootFor(profile));
      expect(manifest, isNotNull);
      expect(manifest!.isCurrentVersion, isTrue);
      expect(manifest.localeTag, 'fr');
      expect(manifest.seededJournalIds, isNotEmpty);

      // The seeded content really landed in THIS world's journal database,
      // localized through the French catalog.
      final seededWorld = WorldHandle.open(registry.rootFor(profile));
      addTearDown(seededWorld.close);
      final hero = await seededWorld.journalDb.journalEntityById(
        manualOrbitalHabitatTaskId,
      );
      final expectedTitle = demoSeedTextForLocale(const Locale('fr'))(
        'Inspect orbital penguin habitat',
        'unused-de',
      );
      expect((hero! as Task).data.title, expectedTitle);
    });

    test('exitWithCopy without overrides reads the demo generation and '
        'applies through the real generation services', () async {
      getIt.registerSingleton<EntitiesCacheService>(MockEntitiesCacheService());
      final demoProfile = await registry.createGuestProfile(name: 'Demo');
      final demoRoot = registry.rootFor(demoProfile);
      final demoHandle = WorldHandle.open(demoRoot);
      addTearDown(demoHandle.close);
      await demoHandle.writeJournalEntity(
        TestTaskFactory.create(id: 'user-task', title: 'Cross the worlds'),
      );

      final persistence = MockPersistenceLogic();
      final fts = MockFts5Db();
      stubFts5Db(fts);
      when(() => persistence.updateMetadata(any())).thenAnswer(
        (invocation) async => invocation.positionalArguments.first as Metadata,
      );
      when(
        () => persistence.createDbEntity(
          any(),
          shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
        ),
      ).thenAnswer((_) async => true);

      // The DEMO generation is live until the switch.
      final demoAiConfigs = AiConfigRepository(demoHandle.aiConfigDb);
      when(() => world.journalDb).thenReturn(demoHandle.journalDb);
      when(() => world.aiConfigs).thenReturn(demoAiConfigs);
      when(() => world.root).thenReturn(demoRoot);
      activeContext = guestContext(demoProfile);

      final gateway = DemoModeGateway(
        registry: registry,
        world: world,
        activate: (id) async {
          activated.add(id);
          activeContext = null;
          // The profile switch: the REAL generation is live from here on.
          final realJournal = MockJournalDb();
          final realAiConfigs = MockAiConfigRepository();
          when(() => world.journalDb).thenReturn(realJournal);
          when(() => world.aiConfigs).thenReturn(realAiConfigs);
          when(() => world.root).thenReturn(realRoot);
          when(() => world.persistence).thenReturn(persistence);
          when(() => world.fts).thenReturn(fts);
        },
        profileContext: () => activeContext,
        seedRunner: (_, _) async {},
      );

      final copied = await gateway.exitWithCopy(selectedIds: {'user-task'});

      expect(copied, 1);
      expect(activated, [Profile.realProfileId]);
      final written =
          verify(
                () => persistence.createDbEntity(
                  captureAny(),
                  shouldAddGeolocation: false,
                ),
              ).captured.single
              as Task;
      expect(written.data.title, 'Cross the worlds');
      expect(
        written.meta.id,
        isNot('user-task'),
        reason: 'copies must arrive under fresh real-world ids',
      );
      final indexed =
          verify(() => fts.indexEntities(captureAny())).captured.single
              as List<JournalEntity>;
      expect(indexed.single.meta.id, written.meta.id);
    });
  });

  group('scope resolution', () {
    testWidgets('demoModeGatewayOf and maybeDemoModeGatewayOf build a '
        'gateway wired to the ambient switcher', (tester) async {
      final switcher = MockProfileSwitcher();
      when(() => switcher.registry).thenReturn(registry);
      when(() => switcher.switchTo(any())).thenAnswer((_) async {});

      DemoModeGateway? viaOf;
      DemoModeGateway? viaMaybe;
      await tester.pumpWidget(
        ProfileSwitcherScope(
          switcher: switcher,
          child: Builder(
            builder: (context) {
              viaOf = demoModeGatewayOf(context);
              viaMaybe = maybeDemoModeGatewayOf(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(viaOf!.registry, same(registry));
      expect(viaMaybe!.registry, same(registry));
      expect(viaOf!.world, isA<GetItLiveWorldServices>());
      expect(viaMaybe!.world, isA<GetItLiveWorldServices>());

      // The built gateway's activate hook IS the ambient switcher.
      await viaOf!.exitDemo();
      verify(() => switcher.switchTo(Profile.realProfileId)).called(1);
    });
  });

  group('demoJournalEmptyProvider', () {
    late StreamController<Set<String>> changes;

    setUp(() {
      changes = StreamController.broadcast();
      final notifications = MockUpdateNotifications();
      when(() => notifications.updateStream).thenAnswer((_) => changes.stream);
      getIt.registerSingleton<UpdateNotifications>(notifications);
    });

    tearDown(() async {
      await changes.close();
      await getIt.reset();
    });

    test('turns false once an entry is made', () async {
      final db = MockJournalDb();
      var entries = 0;
      when(db.countAllJournalEntries).thenAnswer((_) async => entries);
      getIt.registerSingleton<JournalDb>(db);
      final container = ProviderContainer(overrides: getItServiceOverrides());
      addTearDown(container.dispose);
      container.listen(demoJournalEmptyProvider, (_, _) {});
      expect(await container.read(demoJournalEmptyProvider.future), isTrue);

      entries = 1;
      changes.add({'some-entry'});
      await pumpEventQueue();

      expect(await container.read(demoJournalEmptyProvider.future), isFalse);
    });

    test('true only when the journal holds zero rows', () async {
      final db = MockJournalDb();
      when(db.countAllJournalEntries).thenAnswer((_) async => 0);
      getIt.registerSingleton<JournalDb>(db);
      final container = ProviderContainer(overrides: getItServiceOverrides());
      addTearDown(container.dispose);

      expect(await container.read(demoJournalEmptyProvider.future), isTrue);
    });

    test('false when entries exist', () async {
      final db = MockJournalDb();
      when(db.countAllJournalEntries).thenAnswer((_) async => 7);
      getIt.registerSingleton<JournalDb>(db);
      final container = ProviderContainer(overrides: getItServiceOverrides());
      addTearDown(container.dispose);

      expect(await container.read(demoJournalEmptyProvider.future), isFalse);
    });

    test('false when no JournalDb is registered', () async {
      final container = ProviderContainer(overrides: getItServiceOverrides());
      addTearDown(container.dispose);
      expect(await container.read(demoJournalEmptyProvider.future), isFalse);
    });
  });

  group('demo photo download choice', () {
    final catalogBytes = totalDemoMediaBytes(demoMediaCatalog);

    Future<Profile> enterFresh(
      DemoModeGateway gateway, {
      bool downloadMedia = false,
    }) async {
      await gateway.enterDemo(
        locale: const Locale('en'),
        downloadMedia: downloadMedia,
      );
      return (await gateway.findDemoProfile())!;
    }

    Future<void> markStale(Profile profile) => DemoSeedManifest(
      seedVersion: demoSeedVersion - 1,
      seededAt: DateTime.utc(2026),
      localeTag: 'en',
      seededJournalIds: const [],
      seededDefinitionIds: const [],
      seededAiConfigIds: const [],
    ).write(registry.rootFor(profile));

    test(
      'with no demo world yet, the whole catalog awaits the choice',
      () async {
        expect(catalogBytes, greaterThan(0));
        expect(
          await buildGateway().demoMediaBytesAwaitingChoice(),
          catalogBytes,
        );
      },
    );

    test('choosing to download on first entry records it in the new world, '
        'before the switch', () async {
      final gateway = buildGateway();
      var grantedAtSwitch = false;
      final recording = DemoModeGateway(
        registry: registry,
        world: world,
        activate: (id) async {
          final profile = (await gateway.findDemoProfile())!;
          grantedAtSwitch = await DemoMediaConsent.isGranted(
            registry.rootFor(profile),
          );
          activated.add(id);
        },
        profileContext: () => activeContext,
        seedRunner: (world, locale) async {},
      );

      await recording.enterDemo(
        locale: const Locale('en'),
        downloadMedia: true,
      );

      expect(grantedAtSwitch, isTrue);
      expect(await gateway.demoMediaBytesAwaitingChoice(), 0);
    });

    test('continuing without photos records nothing, so the next entry asks '
        'again', () async {
      final gateway = buildGateway();
      final profile = await enterFresh(gateway);

      expect(
        await DemoMediaConsent.isGranted(registry.rootFor(profile)),
        isFalse,
      );
      expect(await gateway.demoMediaBytesAwaitingChoice(), catalogBytes);
    });

    test('a resumed world records the choice in its own root', () async {
      final gateway = buildGateway();
      final first = await enterFresh(gateway);
      activated.clear();

      await gateway.enterDemo(
        locale: const Locale('en'),
        downloadMedia: true,
      );

      expect(activated, [first.id]);
      expect(
        await DemoMediaConsent.isGranted(registry.rootFor(first)),
        isTrue,
      );
    });

    test('entering without the choice never revokes an earlier one', () async {
      final gateway = buildGateway();
      final first = await enterFresh(gateway, downloadMedia: true);

      await gateway.enterDemo(locale: const Locale('en'));

      expect(
        await DemoMediaConsent.isGranted(registry.rootFor(first)),
        isTrue,
      );
    });

    test('a current world is priced at only the photos not on disk', () async {
      final gateway = buildGateway();
      final profile = await enterFresh(gateway);
      final present = demoMediaCatalog.first;
      present.localFile(registry.rootFor(profile))
        ..createSync(recursive: true)
        ..writeAsBytesSync([1]);

      expect(
        await gateway.demoMediaBytesAwaitingChoice(),
        catalogBytes - present.byteSize!,
      );
    });

    test('a stale world is priced at the whole catalog, because entering may '
        'reseed it', () async {
      final gateway = buildGateway();
      final profile = await enterFresh(gateway);
      demoMediaCatalog.first.localFile(registry.rootFor(profile))
        ..createSync(recursive: true)
        ..writeAsBytesSync([1]);
      await markStale(profile);

      expect(await gateway.demoMediaBytesAwaitingChoice(), catalogBytes);
    });

    test('nothing awaits a choice while the demo is already active', () async {
      final gateway = buildGateway();
      final profile = await enterFresh(gateway);
      activeContext = guestContext(profile);

      expect(await gateway.demoMediaBytesAwaitingChoice(), 0);
    });

    test('a stale world wiped on entry carries the earlier choice into the '
        'reseeded one', () async {
      final gateway = buildGateway();
      final first = await enterFresh(gateway, downloadMedia: true);
      await markStale(first);

      await gateway.enterDemo(locale: const Locale('en'));

      final second = (await gateway.findDemoProfile())!;
      expect(second.id, isNot(first.id));
      expect(
        await DemoMediaConsent.isGranted(registry.rootFor(second)),
        isTrue,
      );
    });

    test('reset keeps the choice the old world carried', () async {
      final gateway = buildGateway();
      final first = await enterFresh(gateway, downloadMedia: true);

      await gateway.resetDemo(locale: const Locale('en'));

      final second = (await gateway.findDemoProfile())!;
      expect(second.id, isNot(first.id));
      expect(
        await DemoMediaConsent.isGranted(registry.rootFor(second)),
        isTrue,
      );
    });

    group('a yes to a smaller download', () {
      /// The record as it was written before the catalog grew.
      Future<Profile> enterWithOldYes(DemoModeGateway gateway) async {
        final profile = await enterFresh(gateway);
        File(
          p.join(registry.rootFor(profile).path, demoMediaConsentFileName),
        ).writeAsStringSync('{"granted": true}');
        return profile;
      }

      Future<bool> photosChosen(DemoModeGateway gateway) async =>
          DemoMediaConsent.isGranted(
            registry.rootFor((await gateway.findDemoProfile())!),
          );

      test('is asked about again on entry, at the size of today', () async {
        final gateway = buildGateway();
        await markStale(await enterWithOldYes(gateway));

        expect(await gateway.demoMediaBytesAwaitingChoice(), catalogBytes);
        await gateway.enterDemo(locale: const Locale('en'));
        expect(await photosChosen(gateway), isFalse);
      });

      test('is asked about before a reset, which takes a new yes', () async {
        final gateway = buildGateway();
        await enterWithOldYes(gateway);

        expect(await gateway.demoMediaBytesForReseed(), catalogBytes);
        await gateway.resetDemo(
          locale: const Locale('en'),
          downloadMedia: true,
        );
        expect(await photosChosen(gateway), isTrue);
        expect(await gateway.demoMediaBytesForReseed(), 0);
      });

      test('is not carried over by a reset on its own', () async {
        final gateway = buildGateway();
        await enterWithOldYes(gateway);

        await gateway.resetDemo(locale: const Locale('en'));

        expect(await photosChosen(gateway), isFalse);
      });

      for (final (answer, reseeds, photos) in [
        (true, true, true),
        (false, true, false),
        (null, false, true),
      ]) {
        test('when a stale world is refreshed, the answer $answer '
            '${reseeds ? 'reseeds it' : 'leaves it as it is'}', () async {
          final gateway = buildGateway();
          final stale = await enterWithOldYes(gateway);
          await markStale(stale);
          final handle = WorldHandle.open(registry.rootFor(stale));
          addTearDown(handle.close);
          final aiConfigs = AiConfigRepository(handle.aiConfigDb);
          when(() => world.journalDb).thenReturn(handle.journalDb);
          when(() => world.aiConfigs).thenReturn(aiConfigs);
          activeContext = guestContext(stale);
          final asked = <int>[];

          final reseeded = await gateway.refreshStaleDemoWorld(
            locale: const Locale('en'),
            confirmDownload: (bytes) async {
              asked.add(bytes);
              return answer;
            },
          );

          expect(asked, [catalogBytes]);
          expect(reseeded, reseeds);
          expect(await photosChosen(gateway), photos);
        });
      }
    });

    test('a world without the choice is asked about before a reset, which '
        'takes no yes by itself', () async {
      final gateway = buildGateway();
      await enterFresh(gateway);
      expect(await gateway.demoMediaBytesForReseed(), catalogBytes);

      await gateway.resetDemo(locale: const Locale('en'));

      final second = (await gateway.findDemoProfile())!;
      expect(
        await DemoMediaConsent.isGranted(registry.rootFor(second)),
        isFalse,
      );
    });
  });
}
