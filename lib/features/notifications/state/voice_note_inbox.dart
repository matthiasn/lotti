import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/consts.dart';

/// How far back a voice note without a task is still offered. Older ones
/// leave the bell without being dismissed: they stay in the logbook.
const voiceNoteInboxWindow = Duration(days: 14);

/// How many voice notes the bell offers at once, newest first.
const voiceNoteInboxLimit = 5;

/// Settings key holding the ids the user dismissed, as a JSON list, newest
/// last. Kept on this device only.
const voiceNoteInboxDismissedKey = 'VOICE_NOTE_INBOX_DISMISSED';

/// How many dismissed ids are remembered. More than the window can hold in
/// practice; the oldest fall off first, long after their notes left the
/// window on their own.
const voiceNoteInboxDismissedCap = 200;

/// Whether the voice notes are withheld from the bell whatever the flag
/// says. A seam: lockdown ranks above this feature, so the composition root
/// binds it (`appFeatureWiringOverrides`). The list is not narrowed by
/// category, so under lockdown it would show what a note from any category
/// says.
final voiceNoteInboxWithheldProvider = Provider<bool>(
  (ref) => false,
  name: 'voiceNoteInboxWithheldProvider',
);

/// The voice notes the bell offers beside the alerts: recordings from the
/// last [voiceNoteInboxWindow] that nothing links to
/// (`JournalDb.getUnlinkedAudioSince`), minus the ones dismissed here.
///
/// Empty while `enable_voice_note_inbox` is off or the list is withheld
/// ([voiceNoteInboxWithheldProvider]). Re-read when a recording or a link
/// changes — a note that gets a task leaves at once — when the private
/// switch flips, and when the bell is opened ([VoiceNoteInbox.refresh]), so
/// a note that aged out of the window is gone by the time the list shows.
final voiceNoteInboxProvider =
    AsyncNotifierProvider<VoiceNoteInbox, List<JournalAudio>>(
      VoiceNoteInbox.new,
      name: 'voiceNoteInboxProvider',
    );

class VoiceNoteInbox extends AsyncNotifier<List<JournalAudio>> {
  StreamSubscription<Set<String>>? _sub;
  int _refreshEpoch = 0;

  /// The last change to the dismissed list. Each change reads the list,
  /// edits it and writes it back, so two in a row must not overlap or the
  /// second would write back a list without the first one's id.
  Future<void> _dismissedWrites = Future<void>.value();

  /// Ids whose dismissal is not saved yet. Left out of every read until it
  /// is, so a re-read in between does not bring the row back for a moment.
  final Set<String> _dismissing = {};

  static const Set<String> _watched = {
    audioNotification,
    linkNotification,
    privateToggleNotification,
  };

  @override
  Future<List<JournalAudio>> build() async {
    final offered =
        (ref.watch(configFlagProvider(enableVoiceNoteInboxFlag)).value ??
            false) &&
        !ref.watch(voiceNoteInboxWithheldProvider);
    // A read begun before this rebuild — the flag just flipped — must not
    // land on top of what this build returns.
    _refreshEpoch++;
    ref.onDispose(() => _sub?.cancel());
    if (!offered) return const [];
    _sub = ref.read(updateNotificationsProvider).updateStream.listen((
      affectedIds,
    ) async {
      if (!affectedIds.any(_watched.contains)) return;
      if (affectedIds.contains(privateToggleNotification)) {
        // Private notes go before the read, not after it: if the switch
        // went off they must not stay up meanwhile, and if it went on the
        // read brings them.
        _keepWhere((note) => !(note.meta.private ?? false));
      }
      await _refresh();
    });
    // A re-read that started and landed while this first read was under way
    // is the newer one: read again rather than return over it.
    while (true) {
      final epoch = _refreshEpoch;
      final notes = await _fetch();
      if (epoch == _refreshEpoch || !ref.mounted) return notes;
    }
  }

  /// Whether the list is offered at all: the flag on and nothing withholding
  /// it. Read, not watched: [build] does the watching.
  bool get _offered =>
      (ref.read(configFlagProvider(enableVoiceNoteInboxFlag)).value ?? false) &&
      !ref.read(voiceNoteInboxWithheldProvider);

  Future<List<JournalAudio>> _fetch() async {
    final dismissed = await _dismissed();
    final notes = await ref
        .read(journalDbProvider)
        .getUnlinkedAudioSince(
          clock.now().subtract(voiceNoteInboxWindow),
          limit: voiceNoteInboxLimit,
          excludeIds: {...dismissed, ..._dismissing},
        );
    // A dismissal begun while the query was out is not in what it excluded.
    if (!notes.any((note) => _dismissing.contains(note.meta.id))) return notes;
    return [
      for (final note in notes)
        if (!_dismissing.contains(note.meta.id)) note,
    ];
  }

  /// Drops the listed notes [keep] refuses, at once, ahead of any read.
  void _keepWhere(bool Function(JournalAudio note) keep) {
    final current = state.value;
    if (current == null || current.every(keep)) return;
    state = AsyncData(current.where(keep).toList());
  }

  /// Takes [id] off the list at once because something now holds it — a
  /// task was just made from it — and reads again, which also overtakes any
  /// read begun before the link was written. Without this the row would
  /// stay tappable until the link's own notification had been answered.
  Future<void> held(String id) {
    _keepWhere((note) => note.meta.id != id);
    return _refresh();
  }

  /// Reads the list again. The bell asks when it opens: the window moves
  /// with the clock, and no change in the journal marks a note leaving it.
  ///
  /// A listed note already past the window goes at once, ahead of the read,
  /// so the opening list never shows it.
  Future<void> refresh() {
    final cutoff = clock.now().subtract(voiceNoteInboxWindow);
    _keepWhere((note) => !note.meta.dateFrom.isBefore(cutoff));
    return _refresh();
  }

  Future<List<String>> _dismissed() async {
    final raw = await ref
        .read(settingsDbProvider)
        .itemByKey(voiceNoteInboxDismissedKey);
    if (raw == null) return const [];
    try {
      return (jsonDecode(raw) as List).whereType<String>().toList();
    } on Object {
      // A value this build cannot read is no reason to hide the notes.
      return const [];
    }
  }

  // Stale completion order and errors are handled as the alert list does
  // (see `UnseenNotificationCount`).
  Future<void> _refresh() async {
    // Nothing to read while the list is not offered: a dismissal saved after
    // the flag went off must not bring the notes back.
    if (!ref.mounted || !_offered) return;
    final epoch = ++_refreshEpoch;
    try {
      final next = await _fetch();
      if (epoch != _refreshEpoch || !ref.mounted) return;
      state = AsyncData(next);
    } catch (error, stackTrace) {
      if (epoch != _refreshEpoch || !ref.mounted) return;
      state = AsyncError(error, stackTrace);
    }
  }

  /// Takes [id] out of the bell for good, on this device. The recording
  /// itself is untouched and stays in the logbook.
  ///
  /// The row goes at once. Should the write fail, the list is read again —
  /// the row is back — and the failure is the caller's to report.
  Future<void> dismiss(String id) {
    final current = state.value;
    if (current != null) {
      state = AsyncData([
        for (final note in current)
          if (note.meta.id != id) note,
      ]);
    }
    _dismissing.add(id);
    return _changeDismissed(
      (dismissed) => [
        for (final other in dismissed)
          if (other != id) other,
        id,
      ],
      settles: id,
    );
  }

  /// Takes a dismissal back: [id] is offered again if it still qualifies.
  Future<void> restore(String id) => _changeDismissed(
    (dismissed) => [
      for (final other in dismissed)
        if (other != id) other,
    ],
  );

  /// Applies [edit] to the stored list, after any change already under way.
  Future<void> _changeDismissed(
    List<String> Function(List<String> dismissed) edit, {
    String? settles,
  }) {
    Future<void> run() async {
      if (!ref.mounted) {
        _dismissing.remove(settles);
        return;
      }
      try {
        final edited = edit(await _dismissed());
        final kept = edited.length > voiceNoteInboxDismissedCap
            ? edited.sublist(edited.length - voiceNoteInboxDismissedCap)
            : edited;
        await ref
            .read(settingsDbProvider)
            .saveSettingsItem(voiceNoteInboxDismissedKey, jsonEncode(kept));
      } catch (error, stackTrace) {
        // Callers stay quiet about it (the row simply comes back), so this
        // is the one place the failure is recorded.
        ref
            .read(domainLoggerProvider)
            .error(
              LogDomain.notifications,
              error,
              stackTrace: stackTrace,
              subDomain: 'voiceNoteInbox',
              message: 'Could not save the dismissed voice notes',
            );
        rethrow;
      } finally {
        // Saved, the stored list leaves it out from here on; failed, the
        // read that follows brings the row back.
        _dismissing.remove(settles);
      }
    }

    // Runs after the previous change whether that one failed or not; its
    // failure was the previous caller's.
    final change = _dismissedWrites.then((_) => run(), onError: (_) => run());
    _dismissedWrites = change;
    // The read that shows the outcome is the caller's to wait for, not the
    // next change's: a slow read must not hold up the next save.
    return change.whenComplete(() async {
      if (ref.mounted) await _refresh();
    });
  }
}
