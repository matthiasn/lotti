import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/providers/service_providers.dart';

/// Settings key holding the voice notes a capture about a person saved but
/// never finished sorting, as `{audioId: relationshipId}`.
///
/// Device-local, like the post-call marker (`pendingInteractionKey`): the
/// capture ran on this device, and only this device knows it never got to
/// its review. It lives in `settings.sqlite`, which does not sync.
const unsortedCapturesKey = 'RELATIONSHIP_UNSORTED_CAPTURES';

/// The voice notes *Speak about Pip* put on a person's timeline whose sort
/// never reached an ending the user saw — the app was closed, or the sheet
/// swiped away, while the words were coming or being sorted, or during the
/// review. The person's page offers to sort each again
/// (`UnsortedCaptureOffer`).
///
/// The sheet itself only lives in memory, so without this a capture killed
/// mid-sort stayed a plain voice note and no check-in was ever offered for
/// it.
// shortcut: a marker whose voice note or person was deleted is never pruned
// (one short settings row); prune on read if the map ever grows.
class UnsortedCaptures extends AsyncNotifier<Map<String, String>> {
  @override
  Future<Map<String, String>> build() async {
    final raw = await ref
        .read(settingsDbProvider)
        .itemByKey(
          unsortedCapturesKey,
        );
    if (raw == null || raw.isEmpty) return const {};
    try {
      return Map<String, String>.from(jsonDecode(raw) as Map);
    } on Object {
      // A convenience offer: an unreadable value is no marker at all.
      return const {};
    }
  }

  /// Marks voice note [audioId] about [relationshipId] as waiting for its
  /// sort.
  Future<void> add({
    required String audioId,
    required String relationshipId,
  }) async => _write({...await future, audioId: relationshipId});

  /// The capture of [audioId] reached an ending: nothing to offer any more.
  Future<void> remove(String audioId) async {
    final current = await future;
    if (!current.containsKey(audioId)) return;
    await _write({...current}..remove(audioId));
  }

  Future<void> _write(Map<String, String> next) async {
    state = AsyncData(next);
    await ref
        .read(settingsDbProvider)
        .saveSettingsItem(unsortedCapturesKey, jsonEncode(next));
  }
}

final unsortedCapturesProvider =
    AsyncNotifierProvider<UnsortedCaptures, Map<String, String>>(
      UnsortedCaptures.new,
      name: 'unsortedCapturesProvider',
    );
