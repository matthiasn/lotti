import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/database/conversions.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/sync/state/conflict_decision.dart';
import 'package:lotti/features/sync/state/conflict_resolution_service.dart';
import 'package:lotti/features/sync/ui/pages/conflicts/conflict_detail_shared.dart';
import 'package:lotti/features/sync/ui/view_models/conflict_group.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';
import 'package:lotti/logic/repositories/checklist_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:meta/meta.dart';

/// One conflict page: the entry, and the version a link names (ADR 0092).
typedef ConflictPageKey = ({String entryId, String? versionKey});

/// How a save went.
enum ConflictSaveOutcome {
  /// Written, and nothing else is open about the entry.
  saved,

  /// Written, and the page has moved on to the entry's next open version.
  savedNextVersion,

  /// Refused, because the stored row moved on: the page shows it as it now is.
  changed,

  /// Not written.
  failed,
}

/// What a conflict page shows.
@immutable
sealed class ConflictPageState {
  const new();
}

class ConflictPageLoading extends ConflictPageState {
  const new();
}

class ConflictPageFailed extends ConflictPageState {
  const new(this.error);

  final Object error;
}

/// No conflict is recorded for the entry.
class ConflictPageNotFound extends ConflictPageState {
  const new();
}

/// The journal does not hold the entry.
class ConflictPageEntryNotFound extends ConflictPageState {
  const new();
}

class ConflictPageReady extends ConflictPageState {
  const new({
    required this.decision,
    required this.ownHost,
    required this.isResolved,
    this.isSaving = false,
  });

  final ConflictDecision decision;

  /// This device's host in the vector clocks.
  final String? ownHost;

  /// Whether the conflict is resolved already: the page is for reading only.
  final bool isResolved;
  final bool isSaving;

  ConflictPageReady copyWith({
    ConflictDecision? decision,
    bool? isSaving,
  }) => ConflictPageReady(
    decision: decision ?? this.decision,
    ownHost: ownHost,
    isResolved: isResolved,
    isSaving: isSaving ?? this.isSaving,
  );
}

/// What the user has decided about the conflicts not settled yet, by entry and
/// version, so that leaving a page keeps it. Lives as long as the app does.
final conflictDraftsProvider =
    Provider<Map<({String entryId, String versionKey}), ConflictDecision>>(
      (ref) => {},
      name: 'conflictDraftsProvider',
    );

/// Loads one conflict and holds what the user decides about it. An entry with
/// several open versions shows them one after the other: once the version
/// shown is settled, the next is decided against the row that wrote.
// ignore: specify_nonobvious_property_types
final conflictPageControllerProvider = NotifierProvider.autoDispose
    .family<ConflictPageController, ConflictPageState, ConflictPageKey>(
      ConflictPageController.new,
      name: 'conflictPageControllerProvider',
    );

class ConflictPageController extends Notifier<ConflictPageState> {
  new(this._key);

  final ConflictPageKey _key;

  late JournalDb _db;
  late ConflictResolutionService _service;
  late Map<({String entryId, String versionKey}), ConflictDecision> _drafts;

  /// The conflict row shown, or about to be once the entry is read.
  Conflict? _shown;

  /// The conflict row the decision in [state] is about.
  Conflict? _decided;
  bool _isSaving = false;

  /// Whether the version shown was settled here: the page is being left, and
  /// stays as it was drawn until then.
  bool _isSettled = false;

  /// The rows that arrived during a save. Another device may have settled the
  /// conflict by then: looked at once the save turns out not to have.
  List<Conflict>? _missed;

  @override
  ConflictPageState build() {
    _db = ref.watch(journalDbProvider);
    _drafts = ref.watch(conflictDraftsProvider);
    _service = ConflictResolutionService(
      journalDb: _db,
      checklistRepository: () => ref.read(checklistRepositoryProvider),
    );
    final rows = _db
        .watchConflictById(_key.entryId)
        .listen(_onRows, onError: _onError);
    ref.onDispose(rows.cancel);
    return const ConflictPageLoading();
  }

  void _onError(Object error) => state = ConflictPageFailed(error);

  Future<void> _onRows(List<Conflict> rows) async {
    if (_isSaving || _isSettled) {
      _missed = rows;
      return;
    }
    if (rows.isEmpty) {
      state = const ConflictPageNotFound();
      return;
    }
    final row = pickConflictVersion(rows, _key.versionKey);
    final isResolved = row.status == ConflictStatus.resolved.index;
    final shown = _shown;
    if (shown != null &&
        row.versionKey == shown.versionKey &&
        row.status == shown.status) {
      return;
    }
    _shown = row;
    try {
      // With its soft deletion: an edit that arrived after this device
      // deleted the entry is decided here.
      final ownHost = await ref.read(vectorClockServiceProvider).getHost();
      final stored = await _db.journalEntityByIdIncludingDeleted(_key.entryId);
      if (!ref.mounted || !identical(_shown, row)) return;
      if (_isSaving || _isSettled) {
        // The page shown is being saved: this one's turn comes after, unless
        // newer rows arrived since.
        _shown = shown;
        _missed ??= rows;
        return;
      }
      if (stored == null) {
        state = const ConflictPageEntryNotFound();
        return;
      }
      final decision = ConflictDecision.of(
        ConflictPair(local: stored, remote: fromSerialized(row.serialized)),
      );
      if (isResolved) _drafts.remove(_draftKey(row));
      final draft = _drafts[_draftKey(row)];
      _decided = row;
      state = ConflictPageReady(
        // Nothing is to be decided about a resolved one: it shows the entry
        // as this device holds it.
        decision: isResolved
            ? decision.startFrom(ConflictSide.local)
            : draft == null
            ? decision
            : draft.pair.local.meta.vectorClock == stored.meta.vectorClock
            ? draft
            : draft.rebasedOn(stored),
        ownHost: ownHost,
        isResolved: isResolved,
      );
    } on Object catch (e) {
      if (ref.mounted) _onError(e);
    }
  }

  void startFrom(ConflictSide side) => _decide((d) => d.startFrom(side));

  void pick(EntryField field, ConflictSide side) =>
      _decide((d) => d.pick(field, side));

  void see(Iterable<EntryField> fields) => _decide((d) => d.see(fields));

  /// Keeps both texts, or only the one picked.
  void useBothTexts({required bool useBoth}) =>
      _decide((d) => d.useBothTexts(useBoth: useBoth));

  /// Takes [text] as the user wrote it.
  void edit(EntryText text) => _decide((d) => d.edit(text));

  static ({String entryId, String versionKey}) _draftKey(Conflict row) =>
      (entryId: row.id, versionKey: row.versionKey);

  void _decide(ConflictDecision Function(ConflictDecision) change) {
    final current = state;
    if (current is! ConflictPageReady || current.isResolved || _isSaving) {
      return;
    }
    final decision = change(current.decision);
    if (_decided case final row?) _drafts[_draftKey(row)] = decision;
    state = current.copyWith(decision: decision);
  }

  /// Writes the entry the page shows.
  Future<ConflictSaveOutcome> save() => _write(
    (decision) => _service.combine(
      decision.pair,
      baseSide: decision.start,
      choices: decision.picks,
      text: decision.ownText,
    ),
  );

  /// Keeps the deletion of a [ConflictQuestion.deletion].
  Future<ConflictSaveOutcome> deleteEverywhere() => _write(
    (decision) => _service.keepSide(
      decision.pair,
      decision.liveSide == ConflictSide.local
          ? ConflictSide.remote
          : ConflictSide.local,
    ),
  );

  Future<ConflictSaveOutcome> _write(
    Future<bool> Function(ConflictDecision) write,
  ) async {
    final current = state;
    if (current is! ConflictPageReady || _isSaving) {
      return ConflictSaveOutcome.failed;
    }
    _isSaving = true;
    state = current.copyWith(isSaving: true);
    var decision = current.decision;
    try {
      if (await write(decision)) {
        _isSettled = true;
        if (_decided case final row?) _drafts.remove(_draftKey(row));
        final List<Conflict> rows;
        try {
          rows = await _db.conflictsForEntry(_key.entryId);
        } on Object {
          // The entry is saved. Another open version of it stays in the list.
          return ConflictSaveOutcome.saved;
        }
        final isOpen = rows.any(
          (row) => row.status == ConflictStatus.unresolved.index,
        );
        if (!isOpen || !ref.mounted) return ConflictSaveOutcome.saved;
        _isSaving = _isSettled = false;
        _missed = null;
        await _onRows(rows);
        return ConflictSaveOutcome.savedNextVersion;
      }
      final stored = await _db.journalEntityByIdIncludingDeleted(_key.entryId);
      final shown = decision.pair.local.meta.vectorClock;
      if (stored == null || stored.meta.vectorClock == shown) {
        return ConflictSaveOutcome.failed;
      }
      decision = decision.rebasedOn(stored);
      if (_decided case final row?) _drafts[_draftKey(row)] = decision;
      return ConflictSaveOutcome.changed;
    } finally {
      _isSaving = false;
      final drawn = state;
      if (ref.mounted && drawn is ConflictPageReady && drawn.isSaving) {
        state = drawn.copyWith(decision: decision, isSaving: false);
      }
      final missed = _missed;
      _missed = null;
      if (ref.mounted && missed != null) await _onRows(missed);
    }
  }
}

/// The conflict row of one entry the page shows, from [rows] ordered newest
/// first: the one [versionKey] names while it is unresolved, else the oldest
/// unresolved, else the newest.
@visibleForTesting
Conflict pickConflictVersion(List<Conflict> rows, String? versionKey) {
  bool unresolved(Conflict c) => c.status == ConflictStatus.unresolved.index;
  return rows.firstWhereOrNull(
        (c) => unresolved(c) && c.versionKey == versionKey,
      ) ??
      rows.lastWhereOrNull(unresolved) ??
      rows.first;
}

/// The entries with an open conflict, in the order of the conflicts list.
final StreamProvider<List<String>> openConflictEntriesProvider =
    StreamProvider.autoDispose<List<String>>(
      (ref) => ref
          .watch(journalDbProvider)
          .watchConflicts(ConflictStatus.unresolved)
          .map(
            (conflicts) => [
              for (final group in groupConflicts(conflicts, stored: const {}))
                group.id,
            ],
          ),
      name: 'openConflictEntriesProvider',
    );

/// The entry to decide after [entryId]: the next one of [open], or its first
/// once the end is reached; `null` when no other is open.
String? nextConflictAfter(String entryId, List<String> open) {
  final index = open.indexOf(entryId);
  final rest = [...open.skip(index + 1), ...open.take(index < 0 ? 0 : index)];
  return rest.firstOrNull;
}

/// What the conflict settled last kept, for the page that follows to say.
typedef SettledConflict = ({String name, bool isDeletion});

/// The last conflict settled, until the user opens another by themselves.
final lastSettledConflictProvider =
    NotifierProvider<LastSettledConflict, SettledConflict?>(
      LastSettledConflict.new,
      name: 'lastSettledConflictProvider',
    );

class LastSettledConflict extends Notifier<SettledConflict?> {
  @override
  SettledConflict? build() => null;

  // ignore: use_setters_to_change_properties
  void settle(SettledConflict settled) => state = settled;

  void clear() => state = null;
}
