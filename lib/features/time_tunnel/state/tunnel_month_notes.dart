import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/utils/entry_utils.dart';

/// The notes on a month, typed and spoken, the first one first. They are
/// ordinary entries, shown as they were written or said.
final FutureProviderFamily<List<JournalEntity>, DateTime>
tunnelMonthNotesProvider = FutureProvider.autoDispose
    .family<List<JournalEntity>, DateTime>((ref, month) async {
      final monthId = tunnelMonthNotesId(month);
      // One that changes while they are read counts too.
      final watched = {monthId};
      final changes = ref
          .watch(updateNotificationsProvider)
          .updateStream
          .where((ids) => ids.any(watched.contains))
          .listen((_) => ref.invalidateSelf());
      ref.onDispose(changes.cancel);
      final linked = await ref
          .watch(journalDbProvider)
          .getLinkedEntities(monthId);
      final notes = linked
          .where((it) => it is JournalEntry || it is JournalAudio)
          .sortedBy((it) => it.meta.dateFrom);
      watched.addAll(notes.map((it) => it.meta.id));
      return notes;
    }, name: 'tunnelMonthNotesProvider');

/// Keeps [text] as a note on [month]. Returns whether it was saved.
Future<bool> addTunnelMonthNote(DateTime month, String text) async =>
    await JournalRepository.createTextEntry(
      entryTextFromPlain(text.trim())!,
      started: clock.now(),
      linkedId: tunnelMonthNotesId(month),
    ) !=
    null;

/// What is being typed on each month. It is still there on the way back from
/// another month, the flight or another tab.
final tunnelMonthDraftsProvider =
    Provider<Map<DateTime, TextEditingController>>((ref) {
      final drafts = <DateTime, TextEditingController>{};
      ref.onDispose(() {
        for (final draft in drafts.values) {
          draft.dispose();
        }
      });
      return drafts;
    }, name: 'tunnelMonthDraftsProvider');
