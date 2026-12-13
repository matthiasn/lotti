import 'dart:io';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai/skill_type.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/features/ai/database/ai_api_key_storage.dart';
import 'package:lotti/features/ai/database/ai_config_db.dart';
import 'package:sqlite3/sqlite3.dart';

/// Versions of AI configurations are stamped, and a receiver keeps only the
/// newest (ADR 0094).
void main() {
  final created = DateTime(2026, 9, 27, 9);
  final now = DateTime(2026, 9, 27, 12);
  final nowMs = now.millisecondsSinceEpoch;

  AiConfig profile(String name) => AiConfig.inferenceProfile(
    id: 'profile-1',
    name: name,
    createdAt: created,
    thinkingModelId: 'model-1',
  );

  AiConfig provider(String apiKey) => AiConfig.inferenceProvider(
    id: 'provider-1',
    baseUrl: 'https://example.com',
    apiKey: apiKey,
    name: 'Provider',
    createdAt: created,
    inferenceProviderType: InferenceProviderType.genericOpenAi,
  );

  late AiApiKeyStorage storage;
  late AiConfigDb db;

  setUp(() {
    storage = AiApiKeyStorage.inMemory();
    db = AiConfigDb(inMemoryDatabase: true, apiKeyStorage: storage);
  });

  tearDown(() => db.close());

  Future<T> atNow<T>(Future<T> Function() body) =>
      withClock(Clock.fixed(now), body);

  group('local writes', () {
    test('stamp the current time, then one past it while the clock stands '
        'still', () async {
      final first = await atNow(() => db.saveConfig(profile('a')));
      final second = await atNow(() => db.saveConfig(profile('b')));
      final deletion = await atNow(() => db.deleteConfig('profile-1'));

      expect([first, second, deletion], [nowMs, nowMs + 1, nowMs + 2]);
      expect(await db.versionStamp('profile-1'), nowMs + 2);
      expect(await db.getConfigById('profile-1'), isNull);
    });

    test(
      'outrank a received version stamped ahead of the local clock',
      () async {
        await db.applyConfigVersion(profile('peer'), stamp: nowMs + 500);

        final stamp = await atNow(() => db.saveConfig(profile('local')));

        expect(stamp, nowMs + 501);
      },
    );

    test('are raised to notBefore, and never lowered by it', () async {
      final raised = await atNow(
        () => db.saveConfig(profile('a'), notBefore: nowMs + 300),
      );
      final unaffected = await atNow(
        () => db.saveConfig(profile('b'), notBefore: nowMs),
      );

      expect([raised, unaffected], [nowMs + 300, nowMs + 301]);
      expect(await db.versionStamp('profile-1'), nowMs + 301);
    });
  });

  group('applyConfigVersion', () {
    test('drops a version that lands after a newer one', () async {
      expect(await db.applyConfigVersion(profile('v2'), stamp: 20), isTrue);

      // The timed-out send of v1 lands last.
      expect(await db.applyConfigVersion(profile('v1'), stamp: 10), isFalse);

      expect((await db.getConfigById('profile-1'))!.name, 'v2');
      expect(await db.versionStamp('profile-1'), 20);
    });

    test('applies a newer version over an older one', () async {
      await db.applyConfigVersion(profile('v1'), stamp: 10);

      expect(await db.applyConfigVersion(profile('v2'), stamp: 20), isTrue);

      expect((await db.getConfigById('profile-1'))!.name, 'v2');
      expect(await db.versionStamp('profile-1'), 20);
    });

    test('treats an identical copy as a no-op', () async {
      await db.applyConfigVersion(profile('v1'), stamp: 10);

      expect(await db.applyConfigVersion(profile('v1'), stamp: 10), isFalse);
    });

    test(
      'orders two configs with one stamp the same way on every device',
      () async {
        final other = AiConfigDb(
          inMemoryDatabase: true,
          apiKeyStorage: AiApiKeyStorage.inMemory(),
        );
        addTearDown(other.close);

        // Each device holds one, then receives the other.
        await db.applyConfigVersion(profile('alpha'), stamp: 10);
        await other.applyConfigVersion(profile('beta'), stamp: 10);
        final dbApplied = await db.applyConfigVersion(
          profile('beta'),
          stamp: 10,
        );
        final otherApplied = await other.applyConfigVersion(
          profile('alpha'),
          stamp: 10,
        );

        expect({dbApplied, otherApplied}, {true, false});
        expect(
          (await db.getConfigById('profile-1'))!.name,
          (await other.getConfigById('profile-1'))!.name,
        );
      },
    );

    test(
      'a relayed copy that lost a field never beats the copy that has it, '
      'whichever arrives first',
      () async {
        AiConfig skill({String? model}) => AiConfig.skill(
          id: 'document-skill-custom-skill-doc-meeting-summary-001',
          name: 'Huddle recap',
          createdAt: DateTime(2026, 12, 12),
          skillType: SkillType.promptGeneration,
          requiredInputModalities: const [Modality.text],
          systemInstructions: 'Recap the huddle.',
          userInstructions: '{{task}}',
          preferredModelId: model,
        );
        final other = AiConfigDb(
          inMemoryDatabase: true,
          apiKeyStorage: AiApiKeyStorage.inMemory(),
        );
        addTearDown(other.close);

        // This device holds the assignment and then hears the relayed copy;
        // the other hears the relayed copy first.
        await db.applyConfigVersion(skill(model: 'writer'), stamp: 10);
        expect(await db.applyConfigVersion(skill(), stamp: 10), isFalse);
        await other.applyConfigVersion(skill(), stamp: 10);
        expect(
          await other.applyConfigVersion(skill(model: 'writer'), stamp: 10),
          isTrue,
        );

        for (final device in [db, other]) {
          final held = await device.getConfigById(skill().id);
          expect((held! as AiConfigSkill).preferredModelId, 'writer');
        }
      },
    );

    test('writes no credential for a dropped provider version', () async {
      await db.applyConfigVersion(provider('new-key'), stamp: 20);

      await db.applyConfigVersion(provider('old-key'), stamp: 10);

      final held = (await db.getConfigById('provider-1'))!;
      expect((held as AiConfigInferenceProvider).apiKey, 'new-key');
    });
  });

  group('deletions', () {
    test(
      'a copy sent before a deletion does not bring the config back',
      () async {
        await db.applyConfigVersion(profile('v1'), stamp: 10);
        expect(await db.applyConfigDeletion('profile-1', stamp: 20), isTrue);

        expect(await db.applyConfigVersion(profile('v1'), stamp: 10), isFalse);

        expect(await db.getConfigById('profile-1'), isNull);
      },
    );

    test('a deletion wins a tie with a config', () async {
      await db.applyConfigDeletion('profile-1', stamp: 10);

      expect(await db.applyConfigVersion(profile('v1'), stamp: 10), isFalse);
      expect(await db.getConfigById('profile-1'), isNull);

      await db.applyConfigVersion(profile('v2'), stamp: 11);
      expect(await db.applyConfigDeletion('profile-1', stamp: 11), isTrue);
      expect(await db.getConfigById('profile-1'), isNull);
    });

    test('a deletion older than the held version is dropped', () async {
      await db.applyConfigVersion(profile('recreated'), stamp: 30);

      expect(await db.applyConfigDeletion('profile-1', stamp: 20), isFalse);

      expect((await db.getConfigById('profile-1'))!.name, 'recreated');
    });

    test('a deletion removes the provider credential', () async {
      await db.applyConfigVersion(provider('key'), stamp: 10);

      await db.applyConfigDeletion('provider-1', stamp: 20);

      expect(
        await storage.read(apiKeyStorageKeyFor('provider-1')),
        isNull,
      );
    });

    test('forgetConfig lets the same version apply again', () async {
      await db.applyConfigVersion(profile('v1'), stamp: 10);

      await db.forgetConfig('profile-1');

      expect(await db.versionStamp('profile-1'), isNull);
      expect(await db.applyConfigVersion(profile('v1'), stamp: 10), isTrue);
    });

    test('hardDeletionStamps lists every stamp without a row', () async {
      await db.applyConfigVersion(profile('kept'), stamp: 10);
      await db.applyConfigVersion(provider('key'), stamp: 11);
      final local = await atNow(() => db.deleteConfig('provider-1'));
      await db.applyConfigDeletion('never-held', stamp: 7);

      expect(await db.hardDeletionStamps(), {
        'provider-1': local,
        'never-held': 7,
      });

      // A forgotten deletion is no longer one, and a re-created row is not.
      await db.forgetConfig('never-held');
      await db.applyConfigVersion(provider('again'), stamp: local + 1);
      expect(await db.hardDeletionStamps(), isEmpty);
    });
  });

  test(
    'migrating from schema 1 stamps every row with its last write',
    () async {
      final directory = Directory.systemTemp.createTempSync('ai_config_v1_');
      addTearDown(() => directory.deleteSync(recursive: true));
      sqlite3.open('${directory.path}/$aiConfigDbFileName')
        ..execute('''
        CREATE TABLE ai_configs (
          id TEXT NOT NULL PRIMARY KEY,
          type TEXT NOT NULL,
          name TEXT NOT NULL,
          serialized TEXT NOT NULL,
          created_at INTEGER NOT NULL,
          updated_at INTEGER
        );
        INSERT INTO ai_configs VALUES ('edited', 'prompt', 'e', '{}', 100, 250);
        INSERT INTO ai_configs VALUES ('fresh', 'prompt', 'f', '{}', 300, NULL);
        PRAGMA user_version = 1;
      ''')
        ..close();

      final migrated = AiConfigDb(
        apiKeyStorage: AiApiKeyStorage.inMemory(),
        documentsDirectoryProvider: () async => directory,
        tempDirectoryProvider: () async => directory,
      );
      addTearDown(migrated.close);

      expect(await migrated.versionStamp('edited'), 250000);
      expect(await migrated.versionStamp('fresh'), 300000);
      expect(migrated.schemaVersion, 3);
      expect(await migrated.versionClock('edited'), isNull);
    },
  );

  test('migrating from schema 2 keeps every stamp and adds no clock', () async {
    final directory = Directory.systemTemp.createTempSync('ai_config_v2_');
    addTearDown(() => directory.deleteSync(recursive: true));
    sqlite3.open('${directory.path}/$aiConfigDbFileName')
      ..execute('''
        CREATE TABLE ai_configs (
          id TEXT NOT NULL PRIMARY KEY,
          type TEXT NOT NULL,
          name TEXT NOT NULL,
          serialized TEXT NOT NULL,
          created_at INTEGER NOT NULL,
          updated_at INTEGER
        );
        CREATE TABLE ai_config_versions (
          id TEXT NOT NULL PRIMARY KEY,
          stamp INTEGER NOT NULL
        );
        INSERT INTO ai_config_versions VALUES ('deleted', 42);
        PRAGMA user_version = 2;
      ''')
      ..close();

    final migrated = AiConfigDb(
      apiKeyStorage: AiApiKeyStorage.inMemory(),
      documentsDirectoryProvider: () async => directory,
      tempDirectoryProvider: () async => directory,
    );
    addTearDown(migrated.close);

    expect(await migrated.versionStamp('deleted'), 42);
    expect(await migrated.versionClock('deleted'), isNull);
  });

  group('vector clocks (ADR 0136)', () {
    const first = VectorClock({'host-a': 1});
    const second = VectorClock({'host-a': 2});
    const peer = VectorClock({'host-b': 1});

    test('every version, deletions included, streams with its clock for the '
        'sequence log population', () async {
      await db.saveConfig(profile('a'), vectorClock: first);
      await db.applyConfigDeletion('gone', stamp: 5, vectorClock: peer);

      final records = (await db.streamVersionsWithVectorClock().toList())
          .expand((page) => page);

      expect(
        [
          for (final r in records) [r.id, r.vectorClock],
        ],
        [
          ['gone', peer.vclock],
          ['profile-1', first.vclock],
        ],
      );
      expect(await db.countAllVersions(), 2);
    });

    test('a write without a clock holds none', () async {
      await db.saveConfig(profile('a'));
      expect(await db.versionClock('profile-1'), isNull);
      expect(await db.versionClock('never-held'), isNull);
    });

    test('each write joins its clock into the one held', () async {
      await db.saveConfig(profile('a'), vectorClock: first);
      await db.applyConfigVersion(
        profile('b'),
        stamp: nowMs * 2,
        vectorClock: peer,
      );
      expect(
        await db.versionClock('profile-1'),
        const VectorClock({'host-a': 1, 'host-b': 1}),
      );
    });

    test('a copy that loses on its stamp still joins its clock, so the held '
        'version answers for its counters', () async {
      await db.applyConfigVersion(
        profile('newer'),
        stamp: 20,
        vectorClock: second,
      );

      expect(
        await db.applyConfigVersion(
          profile('older'),
          stamp: 10,
          vectorClock: peer,
        ),
        isFalse,
      );
      expect(await db.versionStamp('profile-1'), 20);
      expect((await db.getConfigById('profile-1'))!.name, 'newer');
      expect(
        await db.versionClock('profile-1'),
        const VectorClock({'host-a': 2, 'host-b': 1}),
      );
    });

    test('a copy tying a held deletion, or losing the content order, still '
        'joins its clock', () async {
      await db.applyConfigDeletion('profile-1', stamp: 10, vectorClock: first);
      expect(
        await db.applyConfigVersion(
          profile('late'),
          stamp: 10,
          vectorClock: peer,
        ),
        isFalse,
      );
      expect(
        await db.versionClock('profile-1'),
        const VectorClock({'host-a': 1, 'host-b': 1}),
      );

      await db.applyConfigVersion(profile('z'), stamp: 30);
      expect(
        await db.applyConfigVersion(
          profile('a'),
          stamp: 30,
          vectorClock: const VectorClock({'host-c': 1}),
        ),
        isFalse,
      );
      expect(
        await db.versionClock('profile-1'),
        const VectorClock({'host-a': 1, 'host-b': 1, 'host-c': 1}),
      );
    });

    test('a deletion carries and joins clocks like a version', () async {
      await db.saveConfig(profile('a'), vectorClock: first);
      await atNow(() => db.deleteConfig('profile-1', vectorClock: second));
      expect(await db.versionClock('profile-1'), second);
      expect(await db.hardDeletionStamps(), contains('profile-1'));

      // A late deletion copy that loses still joins.
      expect(
        await db.applyConfigDeletion('profile-1', stamp: 1, vectorClock: peer),
        isFalse,
      );
      expect(
        await db.versionClock('profile-1'),
        const VectorClock({'host-a': 2, 'host-b': 1}),
      );
    });

    test('a clock with nothing held to join changes nothing, and an '
        'unreadable stored clock reads as none', () async {
      expect(
        await db.applyConfigDeletion('gone', stamp: 5, vectorClock: peer),
        isTrue,
      );
      await db.customStatement(
        "UPDATE ai_config_versions SET vector_clock = 'not json' "
        "WHERE id = 'gone'",
      );
      expect(await db.versionClock('gone'), isNull);
      // Forgetting drops the clock with the version.
      await db.forgetConfig('gone');
      expect(
        await db.applyConfigDeletion('gone', stamp: 1, vectorClock: first),
        isTrue,
      );
      expect(await db.versionClock('gone'), first);
    });
  });
}
