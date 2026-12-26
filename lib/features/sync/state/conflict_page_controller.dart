import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/conversions.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/sync/state/conflict_decision.dart';
import 'package:lotti/features/sync/state/conflict_resolution_service.dart';
import 'package:lotti/features/sync/ui/view_models/conflict_group.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';
import 'package:lotti/logic/repositories/checklist_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/vector_clock_service.dart';
import 'package:meta/meta.dart';

/// How a save went.
enum ConflictSaveOutcome {
  /// Written, and nothing else is open about the entry.
  saved,

  /// Written, and the page has moved on to a version of the entry that came in
  /// meanwhile.
  savedNextVersion,

  /// Refused, because the stored row moved on or the save would have settled a
  /// version the page did not show: the page shows them as they now are.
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

/// What the user has decided about the conflicts not settled yet, by entry, so
/// that leaving a page keeps it. Lives as long as the app does.
final conflictDraftsProvider = Provider<Map<String, ConflictDecision>>(
  (ref) => {},
  name: 'conflictDraftsProvider',
);

/// Loads the conflicts of one entry and holds what the user decides about
/// them: the stored row and every version open are decided together, and one
/// save settles them all (ADR 0225).
// ignore: specify_nonobvious_property_types
final conflictPageControllerProvider = NotifierProvider.autoDispose
    .family<ConflictPageController, ConflictPageState, String>(
      ConflictPageController.new,
      name: 'conflictPageControllerProvider',
    );

class ConflictPageController extends Notifier<ConflictPageState> {
  new(this._entryId);

  final String _entryId;

  late JournalDb _db;
  late ConflictResolutionService _service;
  late VectorClockService _vectorClockService;
  late Map<String, ConflictDecision> _drafts;

  /// The open conflicts shown, or about to be once the entry is read, by
  /// version key; none for one that is resolved already.
  Set<String>? _shown;
  bool _isSaving = false;

  /// Whether the conflict shown was settled here: the page is being left, and
  /// stays as it was drawn until then.
  bool _isSettled = false;

  /// The rows that arrived during a save. Another device may have settled the
  /// conflict by then: looked at once the save turns out not to have.
  List<Conflict>? _missed;

  @override
  ConflictPageState build() {
    _db = ref.watch(journalDbProvider);
    _drafts = ref.watch(conflictDraftsProvider);
    _vectorClockService = ref.watch(vectorClockServiceProvider);
    _service = ConflictResolutionService(
      journalDb: _db,
      vectorClockService: _vectorClockService,
      checklistRepository: () => ref.read(checklistRepositoryProvider),
    );
    final rows = _db
        .watchConflictById(_entryId)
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
    final open = _openOf(rows);
    final keys = {for (final row in open) row.versionKey};
    final shown = _shown;
    // A version that comes in while the user decides does not change what
    // they see: it stays open, or the save is refused for it.
    if (shown != null &&
        (shown.isEmpty ? keys.isEmpty : keys.containsAll(shown))) {
      return;
    }
    _shown = keys;
    try {
      // With its soft deletion: an edit that arrived after this device
      // deleted the entry is decided here.
      final ownHost = await _vectorClockService.getHost();
      final stored = await _db.journalEntityByIdIncludingDeleted(_entryId);
      if (!ref.mounted || !identical(_shown, keys)) return;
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
      final isResolved = open.isEmpty;
      final versions = _versionsOf(stored, isResolved ? [rows.first] : open);
      final draft = _drafts[_entryId];
      // What was decided about a conflict that is settled is over.
      final isDecided =
          !isResolved &&
          draft != null &&
          draft.versions.sharesOpenWith(versions);
      if (!isDecided) _drafts.remove(_entryId);
      state = ConflictPageReady(
        // Nothing is to be decided about a resolved one: it shows the entry
        // as this device holds it.
        decision: isResolved
            ? ConflictDecision.of(versions).startFrom(0)
            : !isDecided
            ? ConflictDecision.of(versions)
            : draft.versions.isSameAs(versions)
            ? draft
            : draft.rebasedOn(versions),
        ownHost: ownHost,
        isResolved: isResolved,
      );
    } on Object catch (e) {
      if (ref.mounted) _onError(e);
    }
  }

  /// The open ones of [rows], which are newest first: the oldest first here,
  /// so that one that comes in later stands behind those already shown.
  static List<Conflict> _openOf(List<Conflict> rows) => [
    for (final row in rows.reversed)
      if (row.status == ConflictStatus.unresolved.index) row,
  ];

  static ConflictVersions _versionsOf(
    JournalEntity stored,
    List<Conflict> rows,
  ) => ConflictVersions(
    stored: stored,
    open: [for (final row in rows) fromSerialized(row.serialized)],
  );

  void startFrom(int version) => _decide((d) => d.startFrom(version));

  void pick(EntryField field, int version) =>
      _decide((d) => d.pick(field, version));

  /// Takes what [version] has at [slot] of the text.
  void pickPassage(int slot, int version) =>
      _decide((d) => d.pickPassage(slot, version));

  void seePassage(int slot) => _decide((d) => d.seePassage(slot));

  void see(Iterable<EntryField> fields) => _decide((d) => d.see(fields));

  /// Keeps the entry other devices deleted, and goes on to its parts.
  void keepEntry() => _decide((d) => d.keepEntry());

  /// Keeps every text, or only the one picked.
  void useAllTexts({required bool useAll}) =>
      _decide((d) => d.useAllTexts(useAll: useAll));

  /// Takes [text] as the user wrote it.
  void edit(EntryText text) => _decide((d) => d.edit(text));

  void _decide(ConflictDecision Function(ConflictDecision) change) {
    final current = state;
    if (current is! ConflictPageReady || current.isResolved || _isSaving) {
      return;
    }
    final decision = _drafts[_entryId] = change(current.decision);
    state = current.copyWith(decision: decision);
  }

  /// Writes the entry the page shows.
  Future<ConflictSaveOutcome> save() => _write(
    (decision) => _service.combine(
      decision.versions,
      base: decision.start,
      choices: decision.picks,
      text: decision.ownText,
    ),
  );

  /// Keeps the deletion of a [ConflictQuestion.deletion].
  Future<ConflictSaveOutcome> deleteEverywhere() => _write(
    (decision) => _service.keep(
      decision.versions,
      newestVersion(decision.versions, decision.deletions),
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
        _drafts.remove(_entryId);
        final List<Conflict> rows;
        try {
          rows = await _db.conflictsForEntry(_entryId);
        } on Object {
          // The entry is saved. A version still open stays in the list.
          return ConflictSaveOutcome.saved;
        }
        if (_openOf(rows).isEmpty || !ref.mounted) {
          return ConflictSaveOutcome.saved;
        }
        _isSaving = _isSettled = false;
        _missed = null;
        await _onRows(rows);
        return ConflictSaveOutcome.savedNextVersion;
      }
      final stored = await _db.journalEntityByIdIncludingDeleted(_entryId);
      final rows = await _db.conflictsForEntry(_entryId);
      if (stored == null) return ConflictSaveOutcome.failed;
      final open = _openOf(rows);
      // Settled by another device meanwhile: shown so once this is over.
      if (open.isEmpty) {
        _missed ??= rows;
        return ConflictSaveOutcome.changed;
      }
      final versions = _versionsOf(stored, open);
      if (decision.versions.isSameAs(versions)) {
        return ConflictSaveOutcome.failed;
      }
      _shown = {for (final row in open) row.versionKey};
      decision = _drafts[_entryId] = decision.rebasedOn(versions);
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
