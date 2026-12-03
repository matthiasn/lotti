import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/notification_entity.dart';
import 'package:lotti/classes/notification_merge.dart';
import 'package:lotti/classes/vector_clock.dart';

import '../helpers/realistic_history.dart';
import 'notification_merge_test_helpers.dart';

/// A synced notification message, applied to the row a device holds: a full
/// row (`NotificationsDb.upsertNotification`) or a lifecycle patch
/// (`NotificationsDb.mergeState`).
typedef _Message = NotificationEntity Function(NotificationEntity held);

/// Notifications reworded and marked along histories that can happen, as
/// `NotificationRepository` writes them, must leave every device with the
/// same row whatever order the messages arrive in (#5239).
void main() {
  glados.Glados(
    glados.any.intInRange(0, 1 << 30),
    glados.ExploreConfig(numRuns: 120),
  ).test(
    'notifications: every device converges on one row',
    (seed) async {
      final history = RealisticHistory<_Message>(Random(seed));
      final first = buildNotification(
        id: 'notification',
        updatedAt: RealisticHistory.epoch,
        scheduledFor: RealisticHistory.epoch.add(const Duration(days: 1)),
        vectorClock: const VectorClock({'A': 1}),
        originatingHostId: 'A',
      );
      final held = {
        for (final device in RealisticHistory.devices) device: first,
      };

      await history.play(
        write: (host, now) {
          final (row, message) = _write(history, host, held[host]!, now);
          if (message == null) return null;
          held[host] = row;
          return message;
        },
        receive: (device, message) => held[device] = message(held[device]!),
      );

      // Which host last sent a patch is arrival-dependent by design
      // (`NotificationMerge`); everything else must agree.
      NotificationEntity comparable(NotificationEntity row) =>
          row.copyWithMeta(row.meta.copyWith(originatingHostId: ''));
      final reference = comparable(held[RealisticHistory.fresh]!);
      for (final device in RealisticHistory.devices) {
        expect(
          comparable(held[device]!),
          reference,
          reason: '$device diverged; seed $seed',
        );
      }
    },
    tags: 'glados',
  );
}

/// One local write by [host] on the row it holds, as
/// `NotificationRepository` makes it, or no message when the write would
/// change nothing.
(NotificationEntity, _Message?) _write(
  RealisticHistory<_Message> history,
  String host,
  NotificationEntity held,
  DateTime now,
) {
  final meta = held.meta;
  final clock = history.nextClock(host, meta.vectorClock);
  switch (history.rnd.nextInt(4)) {
    case 0:
      // `restateOpenRows`: only an open row still ahead is reworded, and it
      // syncs as a full row, the stored row merged with the reword.
      if (meta.seenAt != null ||
          meta.actedOnAt != null ||
          meta.deletedAt != null ||
          !meta.scheduledFor.isAfter(now)) {
        return (held, null);
      }
      final reworded = held
          .copyWithCopy(title: history.label(), body: history.label())
          .copyWithMeta(
            meta.copyWith(
              updatedAt: now,
              vectorClock: clock,
              contentVectorClock: clock,
              originatingHostId: host,
            ),
          );
      final saved = NotificationMerge.mergeFull(held, reworded);
      return (saved, (row) => NotificationMerge.mergeFull(row, saved));
    case final mark:
      // `markSeen`, `markTaskSuggestionsActedOn`, `retract`: a patch only
      // when it sets a mark the row lacks.
      final seenAt = mark == 1 && meta.seenAt == null ? now : null;
      final actedOnAt = mark == 2 && meta.actedOnAt == null ? now : null;
      final deletedAt = mark == 3 && meta.deletedAt == null ? now : null;
      if (seenAt == null && actedOnAt == null && deletedAt == null) {
        return (held, null);
      }
      NotificationEntity patch(NotificationEntity row) =>
          NotificationMerge.mergeState(
            row,
            seenAt: seenAt,
            actedOnAt: actedOnAt,
            deletedAt: deletedAt,
            vectorClock: clock,
            originatingHostId: host,
          );
      return (patch(held), patch);
  }
}
