import 'dart:convert';

import 'package:delta_markdown/delta_markdown.dart';
import 'package:flutter_quill/quill_delta.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/membership_list.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/features/journal/ui/widgets/editor/editor_tools.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_details.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';

/// The fields a resolution can take from any version. The others that
/// differ (an audio's duration, the [EntryField.other] catch-all) follow the
/// version it starts from.
final Set<EntryField> mergeableFields = {
  EntryField.title,
  EntryField.body,
  EntryField.category,
  EntryField.dateFrom,
  EntryField.dateTo,
  EntryField.starred,
  EntryField.private,
  EntryField.flag,
  EntryField.status,
  EntryField.priority,
  EntryField.estimate,
  EntryField.dueDate,
  EntryField.labels,
  ...entryDetailFields,
};

/// Whether [field] of [entity] can be taken from any version. What a goal is
/// called and counts cannot: the journal holds a copy of it, which every start
/// of the app writes anew from the one its coach keeps (`GoalMirrorService`).
bool canPick(EntryField field, JournalEntity entity) =>
    mergeableFields.contains(field) && !isKeptByCoach(field, entity);

/// Whether [field] of [entity] is a copy of what the coach of a goal keeps.
bool isKeptByCoach(EntryField field, JournalEntity entity) =>
    entity is GoalEntry &&
    (field == EntryField.title || field == EntryField.goal);

/// Assembles the resolved [JournalEntity] for a conflict. Pure: callers feed it
/// every version the user was shown and their choices, each a position in that
/// list, and it returns the entity to write.
///
/// Every result carries the join of the clocks of all of them, so the written
/// version follows every one and all their conflicts resolve at once
/// (ADR 0225).

/// The version at [position] of [versions] as it is, stamped with the joined
/// clock.
JournalEntity resolveToVersion(List<JournalEntity> versions, int position) =>
    _resolved(versions[position], versions);

/// Starts from the version at [base] — which supplies the structural payload
/// (typed `data`, geolocation, and any field not individually modelled) — then
/// overrides each field named in [choices] with the value of the version
/// chosen for it.
///
/// Only the [mergeableFields] are honoured (ADR 0107, ADR 0224). Other
/// differences ([EntryField.other], audio duration, …) follow [base].
///
/// [text] is a finished text, joined or edited: it takes the place of the one
/// any version has.
JournalEntity buildMergedEntity({
  required List<JournalEntity> versions,
  required int base,
  required Map<EntryField, int> choices,
  EntryText? text,
}) {
  final start = versions[base];

  var meta = start.meta;
  void overrideMeta(
    EntryField field,
    Metadata Function(Metadata current, Metadata source) apply,
  ) {
    final choice = choices[field];
    if (choice == null || choice == base) return;
    meta = apply(meta, versions[choice].meta);
  }

  overrideMeta(
    EntryField.category,
    (m, src) => m.copyWith(categoryId: src.categoryId),
  );
  overrideMeta(
    EntryField.starred,
    (m, src) => m.copyWith(starred: src.starred),
  );
  overrideMeta(
    EntryField.private,
    (m, src) => m.copyWith(private: src.private),
  );
  overrideMeta(EntryField.flag, (m, src) => m.copyWith(flag: src.flag));
  overrideMeta(
    EntryField.dateFrom,
    (m, src) => m.copyWith(dateFrom: src.dateFrom),
  );
  overrideMeta(EntryField.dateTo, (m, src) => m.copyWith(dateTo: src.dateTo));
  overrideMeta(
    EntryField.labels,
    (m, src) => m.copyWith(labelIds: src.labelIds),
  );

  var result = start.copyWith(meta: meta);

  final bodyChoice = choices[EntryField.body];
  if (text != null) {
    result = result.copyWith(entryText: text);
  } else if (bodyChoice != null && bodyChoice != base) {
    result = result.copyWith(entryText: versions[bodyChoice].entryText);
  }

  final titleChoice = choices[EntryField.title];
  if (titleChoice != null && titleChoice != base) {
    result = _withTitleFrom(result, versions[titleChoice]);
  }

  if (result is Task) {
    var data = result.data;
    void overrideTask(
      EntryField field,
      TaskData Function(TaskData current, TaskData source) apply,
    ) {
      final choice = choices[field];
      if (choice == null || choice == base) return;
      if (versions[choice] case final Task source) {
        data = apply(data, source.data);
      }
    }

    overrideTask(
      EntryField.status,
      (d, src) => d.copyWith(status: src.status),
    );
    overrideTask(
      EntryField.priority,
      (d, src) => d.copyWith(priority: src.priority),
    );
    overrideTask(
      EntryField.estimate,
      (d, src) => d.copyWith(estimate: src.estimate),
    );
    overrideTask(EntryField.dueDate, (d, src) => d.copyWith(due: src.due));
    result = result.copyWith(data: data);
  }

  result = withEntryDetails(result, {
    for (final MapEntry(key: field, value: choice) in choices.entries)
      if (choice != base && entryDetailFields.contains(field))
        field: versions[choice],
  });

  return _resolved(result, versions);
}

/// [first] and, after an empty line, [second], each with its formatting. The
/// place it was written at stays that of [first].
EntryText joinEntryTexts(EntryText first, EntryText second) => entryTextOf(
  joinTextDocuments(textDocumentOf(first), textDocumentOf(second)),
).copyWith(geolocation: first.geolocation);

/// [document] as a text to store, in every form one has.
EntryText entryTextOf(Delta document) =>
    entryTextFromQuillJson(jsonEncode(document.toJson()));

/// [text] as the document its page draws: its Quill document, or else its
/// Markdown.
Delta textDocumentOf(EntryText text) {
  final quill = text.quill;
  final stored = quill == null || quill == '[]'
      ? markdownToDelta(text.markdown ?? text.plainText)
      : quill;
  final document = Delta.fromJson(jsonDecode(stored) as List<dynamic>);
  // Quill takes no document without a line.
  return document.isEmpty ? (Delta()..insert('\n')) : document;
}

/// [first] and, after an empty line, [second].
Delta joinTextDocuments(Delta first, Delta second) {
  final start = _withoutBlankEnd(first);
  if (start.isEmpty) return second;
  final end = _withoutBlankEnd(second);
  if (end.isEmpty) return first;
  // The line break that ends a line carries its block format, a list's say:
  // a line that has one is ended already.
  bool isEnded(Delta delta) => switch (delta.last.data) {
    final String text => text.endsWith('\n'),
    _ => false,
  };
  if (!isEnded(start)) start.insert('\n');
  start.insert('\n');
  final joined = start.concat(end);
  if (!isEnded(joined)) joined.insert('\n');
  return joined;
}

/// [document] without the empty lines at its end.
Delta _withoutBlankEnd(Delta document) {
  final operations = document.toList();
  while (operations.isNotEmpty) {
    final last = operations.last;
    final data = last.data;
    if (data is! String || last.attributes != null) break;
    operations.removeLast();
    final kept = data.trimRight();
    if (kept.isNotEmpty) {
      operations.add(Operation.insert(kept));
      break;
    }
  }
  return Delta.fromOperations(operations);
}

/// [entity] as the resolution of [versions]: the joined clock; for a task,
/// every applied change any of them records — whichever version's fields the
/// user kept, a change that landed on one must not apply again
/// (`TaskData.appliedChangeEffects`, ADR 0098), every status any history
/// records (`TaskDataOnStored.withHistoryOf`), pull request tracking when any
/// turned it on (`TaskDataOnStored.withTrackingOf`), and every checklist any
/// lists; for a checklist, every item any lists (ADR 0105). Keeping one
/// version's list would drop what another device added: a checklist nobody
/// sees any more, or an item listed nowhere.
///
/// Joined in the order of the clocks: what is appended to a list does not
/// depend on the device the user decides on.
JournalEntity _resolved(JournalEntity entity, List<JournalEntity> versions) {
  VectorClock clockOf(JournalEntity version) =>
      version.meta.vectorClock ?? const VectorClock({});
  final ordered = [...versions]
    ..sort(
      (a, b) => VectorClock.compareCanonically(clockOf(a), clockOf(b)),
    );
  final joined = ordered.fold(
    entity,
    (joined, version) => switch ((joined, version)) {
      (final Task e, final Task v) => e.copyWith(
        data: e.data
            .withEffectsOf(v.data)
            .withHistoryOf(v.data)
            .withTrackingOf(v.data)
            .copyWith(
              // Not those the kept version has after all.
              aiSuppressedLabelIds: _suppressedLabels(e, v),
              checklistIds: switch ((
                e.data.checklistIds,
                v.data.checklistIds,
              )) {
                (null, null) => null,
                (final kept, final other) => joinMembers(
                  kept ?? const [],
                  other ?? const [],
                ),
              },
            ),
      ),
      (final Checklist e, final Checklist v) => e.copyWith(
        data: e.data.copyWith(
          linkedChecklistItems: joinMembers(
            e.data.linkedChecklistItems,
            v.data.linkedChecklistItems,
          ),
        ),
      ),
      _ => withGrownListsOf(joined, version),
    },
  );
  if (versions.every((version) => version.meta.vectorClock == null)) {
    return joined;
  }
  return joined.copyWith(
    meta: joined.meta.copyWith(
      vectorClock: ordered.map(clockOf).reduce(VectorClock.merge),
    ),
  );
}

/// The labels the agent is not to set again, from [kept] and [other], without
/// those [kept] has.
Set<String>? _suppressedLabels(Task kept, Task other) =>
    switch (withGrownListsOf(kept, other)) {
      Task(:final data) => data.aiSuppressedLabelIds?.difference({
        ...?kept.meta.labelIds,
      }),
      _ => null,
    };

/// Copies the structured title from [source] onto [base]. Both are the same
/// runtime type for any real conflict (a type change is resolved as a binary,
/// never combined), so the non-matching record-pattern arms are unreachable
/// and fall through to [base] unchanged.
JournalEntity _withTitleFrom(JournalEntity base, JournalEntity source) {
  return switch ((base, source)) {
    (final Task b, final Task s) => b.copyWith(
      data: b.data.copyWith(title: s.data.title),
    ),
    (final JournalEvent b, final JournalEvent s) => b.copyWith(
      data: b.data.copyWith(title: s.data.title),
    ),
    (final ProjectEntry b, final ProjectEntry s) => b.copyWith(
      data: b.data.copyWith(title: s.data.title),
    ),
    (final Checklist b, final Checklist s) => b.copyWith(
      data: b.data.copyWith(title: s.data.title),
    ),
    (final ChecklistItem b, final ChecklistItem s) => b.copyWith(
      data: b.data.copyWith(
        title: s.data.title,
        titleSetAt: s.data.titleSetAt,
      ),
    ),
    (final RelationshipEntry b, final RelationshipEntry s) => b.copyWith(
      data: b.data.copyWith(title: s.data.title),
    ),
    (final GoalEntry b, final GoalEntry s) => b.copyWith(
      data: b.data.copyWith(title: s.data.title),
    ),
    (final TaskDocumentEntry b, final TaskDocumentEntry s) => b.copyWith(
      data: b.data.copyWith(title: s.data.title),
    ),
    _ => base,
  };
}
