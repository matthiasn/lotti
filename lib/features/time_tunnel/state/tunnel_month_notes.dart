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
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/utils/entry_utils.dart';

/// The notes on a month, typed and spoken, the first one first. They are
/// ordinary entries, shown as they were written or said.
final FutureProviderFamily<List<JournalEntity>, DateTime>
tunnelMonthNotesProvider = FutureProvider.autoDispose
    .family<List<JournalEntity>, DateTime>((ref, month) async {
      final monthId = tunnelMonthNotesId(month);
      // One that changes while they are read counts too. From another device
      // the link can come before its entry, whose id is not known here yet.
      final watched = {
        monthId,
        textEntryNotification,
        audioNotification,
        privateToggleNotification,
      };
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

/// What is being typed on a month, and how saving it goes.
class TunnelMonthDraft {
  new(this.month);

  final DateTime month;
  final text = TextEditingController();
  final ValueNotifier<TunnelNoteSave> save = ValueNotifier(TunnelNoteSave.idle);

  /// Keeps what is typed as a note, once: not again while that is under way.
  Future<void> send() async {
    if (save.value == TunnelNoteSave.saving) return;
    final sent = text.text;
    save.value = TunnelNoteSave.saving;
    final isSaved = await addTunnelMonthNote(month, sent);
    // Only what was saved goes, and not what was typed since.
    if (isSaved && text.text == sent) text.clear();
    save.value = isSaved ? TunnelNoteSave.idle : TunnelNoteSave.failed;
  }

  void dispose() {
    text.dispose();
    save.dispose();
  }
}

enum TunnelNoteSave { idle, saving, failed }

/// The draft of each month. It is still there on the way back from another
/// month, the flight or another tab.
final ProviderFamily<TunnelMonthDraft, DateTime> tunnelMonthDraftProvider =
    Provider.family<TunnelMonthDraft, DateTime>((ref, month) {
      final draft = TunnelMonthDraft(month);
      ref.onDispose(draft.dispose);
      return draft;
    }, name: 'tunnelMonthDraftProvider');
