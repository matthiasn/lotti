import 'dart:convert';

import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/utils/stored_instant.dart';

/// [entity] as JSON with every map's keys sorted, and without [metaFields]
/// and [dataFields]: what a merge of two concurrent versions compares when
/// both were written at the same instant.
///
/// A merge leaves out exactly the fields it joins on its own (the clock, the
/// deletion, the shown version), so the row it writes has the same key as
/// the version it took the rest from. That makes the merge associative: a
/// key read off the joined clock changes with every merge, and three devices
/// receiving the same versions in different orders kept different rows
/// under one clock. `specs/lean/LottiMerge/ConcurrentMerge.lean` proves the
/// rule and shows the counterexample.
String concurrentContentKey(
  JournalEntity entity, {
  Set<String> metaFields = const {},
  Set<String> dataFields = const {},
}) {
  final json = jsonDecode(jsonEncode(entity)) as Map<String, dynamic>;
  (json['meta'] as Map<String, dynamic>).removeWhere(
    (key, _) => metaFields.contains(key),
  );
  // Not every variant has `data`: a plain journal entry does not.
  (json['data'] as Map<String, dynamic>?)?.removeWhere(
    (key, _) => dataFields.contains(key),
  );
  return jsonEncode(_sorted(json));
}

/// The later edit of two concurrent versions [a] and [b]: by the instant
/// `meta.updatedAt` names ([editInstant]), ties broken by [key] — never by
/// the clock, which the merge itself joins — and [a] on equal keys.
///
/// Time comes first because an edit is stamped after what it edits
/// (`MetadataService.updateMetadata`): a version that succeeds one side of a
/// merged row then outranks it, as it outranks that side alone, so a device
/// that merges and one that replaces by clock keep the same row. A content
/// key alone does not order a successor after its predecessor.
T laterConcurrentEdit<T extends JournalEntity>(
  T a,
  T b,
  String Function(T entity) key,
) {
  final byTime = editInstant(
    a.meta.updatedAt,
    a.meta.utcOffset,
  ).compareTo(editInstant(b.meta.updatedAt, b.meta.utcOffset));
  if (byTime != 0) return byTime > 0 ? a : b;
  return key(a).compareTo(key(b)) >= 0 ? a : b;
}

/// [value] as JSON with every map's keys sorted: the same text on every
/// device and app version for the same value.
String sortedJsonEncode(Object? value) =>
    jsonEncode(_sorted(jsonDecode(jsonEncode(value))));

/// [value] with every map's keys sorted, so two app versions that write
/// fields in another order still produce the same key.
Object? _sorted(Object? value) => switch (value) {
  final Map<String, dynamic> map => {
    for (final key in map.keys.toList()..sort()) key: _sorted(map[key]),
  },
  final List<dynamic> list => list.map(_sorted).toList(),
  _ => value,
};
