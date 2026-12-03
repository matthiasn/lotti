import 'dart:math';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/features/ai/database/ai_api_key_storage.dart';
import 'package:lotti/features/ai/database/ai_config_db.dart';

import '../../../helpers/realistic_history.dart';

/// A sent AI config message: a version, or a deletion when `config` is null,
/// with the stamp and clock it carries (ADR 0094, ADR 0136).
typedef _Message = ({
  AiConfig? config,
  String id,
  int stamp,
  VectorClock clock,
});

/// AI configs saved and deleted along histories that can happen, as
/// `AiConfigRepository` writes them, and received through
/// [AiConfigDb.applyConfigVersion] and [AiConfigDb.applyConfigDeletion],
/// must leave every device with the same config, stamp and clock whatever
/// order the messages arrive in (#5239).
void main() {
  final devices = <String, AiConfigDb>{};
  // Each run writes a config of its own, so the databases are opened once.
  var run = 0;

  setUpAll(() {
    for (final device in RealisticHistory.devices) {
      devices[device] = AiConfigDb(
        inMemoryDatabase: true,
        apiKeyStorage: AiApiKeyStorage.inMemory(),
      );
    }
  });

  tearDownAll(() async {
    for (final db in devices.values) {
      await db.close();
    }
  });

  Future<void> receive(String device, _Message message) async {
    final db = devices[device]!;
    final config = message.config;
    if (config == null) {
      await db.applyConfigDeletion(
        message.id,
        stamp: message.stamp,
        vectorClock: message.clock,
      );
    } else {
      await db.applyConfigVersion(
        config,
        stamp: message.stamp,
        vectorClock: message.clock,
      );
    }
  }

  glados.Glados(
    glados.any.intInRange(0, 1 << 30),
    glados.ExploreConfig(numRuns: 120),
  ).test(
    'AI configs: every device converges on one version',
    (seed) async {
      final id = 'profile-${run++}';
      final history = RealisticHistory<_Message>(Random(seed));
      final first = AiConfig.inferenceProfile(
        id: id,
        name: 'Daily',
        createdAt: RealisticHistory.epoch,
        thinkingModelId: 'model-1',
      );
      for (final device in RealisticHistory.devices) {
        await receive(device, (
          config: first,
          id: id,
          stamp: RealisticHistory.epoch.millisecondsSinceEpoch,
          clock: const VectorClock({'A': 1}),
        ));
      }

      await history.play(
        write: (host, now) => withClock(Clock.fixed(now), () async {
          final db = devices[host]!;
          final held = await db.getConfigById(id);
          // Only a config the user sees can be edited or deleted.
          if (held == null) return null;
          // `AiConfigRepository._nextClock`: the next own counter on top of
          // the clock held for the id.
          final clock = history.nextClock(host, await db.versionClock(id));
          if (history.rnd.nextInt(3) == 0) {
            final stamp = await db.deleteConfig(id, vectorClock: clock);
            return (config: null, id: id, stamp: stamp, clock: clock);
          }
          final edited = held.copyWith(
            name: history.label(),
            updatedAt: now,
          );
          final stamp = await db.saveConfig(edited, vectorClock: clock);
          return (config: edited, id: id, stamp: stamp, clock: clock);
        }),
        receive: receive,
      );

      Future<Object?> state(AiConfigDb db) async => (
        await db.getConfigById(id),
        await db.versionStamp(id),
        await db.versionClock(id),
      );
      final reference = await state(devices[RealisticHistory.fresh]!);
      for (final MapEntry(key: device, value: db) in devices.entries) {
        expect(
          await state(db),
          reference,
          reason: '$device diverged; seed $seed',
        );
      }
    },
    tags: 'glados',
  );
}
