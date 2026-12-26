import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/conversions.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/sync/state/conflict_passages.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_merge.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/title_diff.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/checklist_repository.dart';
import 'package:lotti/services/vector_clock_service.dart';

/// The versions of an entry the user decides between: the one stored in the
/// journal, then every open conflict's version the page shows. A version is
/// named by its position in this list.
class ConflictVersions {
  new({required this.stored, required List<JournalEntity> open})
    : all = [stored, ...open];

  final JournalEntity stored;
  final List<JournalEntity> all;

  JournalEntity operator [](int position) => all[position];

  /// Where the open version written under [clock] is; `null` when it is not
  /// one of these.
  int? positionOfOpen(VectorClock? clock) {
    final position = all.indexWhere((v) => v.meta.vectorClock == clock, 1);
    return position < 0 ? null : position;
  }

  /// Where the open version is that replaced the one written under [clock];
  /// `null` when none did.
  int? positionOfSuccessor(VectorClock? clock) {
    if (clock == null) return null;
    final position = all.indexWhere((v) {
      final later = v.meta.vectorClock;
      return later != null &&
          VectorClock.compare(later, clock) == VclockStatus.a_gt_b;
    }, 1);
    return position < 0 ? null : position;
  }

  /// Whether [other] is the same row with the same open versions.
  bool isSameAs(ConflictVersions other) =>
      stored.meta.vectorClock == other.stored.meta.vectorClock &&
      all.length == other.all.length &&
      all
          .skip(1)
          .every((v) => other.positionOfOpen(v.meta.vectorClock) != null);

  /// Whether any open version is in both: [other] is these versions read
  /// again, and not another conflict of the entry.
  bool sharesOpenWith(ConflictVersions other) =>
      all.skip(1).any((v) => other.positionOfOpen(v.meta.vectorClock) != null);

  /// Whether a save over these versions, which carries their joined clock and
  /// the next counter of [ownHost], would settle one of [open] that is not
  /// among them. This device's next counter is past every one it gave out.
  bool settlesUnshown(
    Iterable<JournalEntity> open, {
    required String? ownHost,
  }) {
    final joined = all.map((v) => v.meta.vectorClock).reduce(VectorClock.merge);
    return open
        .map((version) => version.meta.vectorClock)
        .where((clock) => positionOfOpen(clock) == null)
        .any(
          // The database settles a version without a clock with any write.
          (clock) =>
              clock == null ||
              clock.vclock.entries.every(
                (e) =>
                    e.key == ownHost ||
                    e.value <= (joined?.vclock[e.key] ?? -1),
              ),
        );
  }

  final _diffs = <(int, int), EntryDiff>{};
  final _marks = <(EntryField, int, int), List<TitleDiffSegment>?>{};

  /// What the versions at [a] and [b] do not both say.
  EntryDiff diffOf(int a, int b) =>
      _diffs[(a, b)] ??= computeEntryDiff(all[a], all[b]);

  /// The words the version at [position] has for the text [field], told apart
  /// into those the one at [against] shares and those it does not; `null`
  /// where one of them has none, or both are too long. Kept, since it costs
  /// the product of both lengths.
  List<TitleDiffSegment>? wordsOf(
    EntryField field,
    int position, {
    required int against,
  }) => _marks.putIfAbsent(
    (field, position, against),
    () => compareWords(
      entryFieldValue(field, all[position]) ?? '',
      entryFieldValue(field, all[against]) ?? '',
    ),
  );

  final _passages = <int, TextPassages?>{};

  /// The texts of the versions at [positions] by passage, each compared with
  /// the one at [start]; `null` where only the whole text can be chosen.
  TextPassages? passagesFrom(int start, {required List<int> positions}) =>
      _passages.putIfAbsent(
        start,
        () => TextPassages.of(
          {
            for (final position in positions)
              position:
                  all[position].entryText ?? const EntryText(plainText: ''),
          },
          start: start,
        ),
      );
}

/// Loads and resolves sync conflicts. Thin orchestration over the DB and
/// persistence layers plus the pure [resolveToVersion] / [buildMergedEntity]
/// logic — so it is fully unit-testable without widgets.
///
/// Resolution always writes through [PersistenceLogic.updateJournalEntity];
/// because the written entity carries the joined clock of every version shown
/// it follows all of them, the write applies, and their conflict rows resolve
/// with it (ADR 0225). A resolved checklist is written through
/// [ChecklistRepository.resolveConflict], which also lists a kept checklist on
/// its task, or deletes the items of one whose deletion was kept (ADR 0105).
///
/// A resolution is built on the versions the user was shown, so it applies
/// only while nothing else would be settled by it:
///
/// - The stored row is still the one shown. A version stored since — the task
///   agent setting a field, a checklist listed on the task — would otherwise
///   be replaced by the joined clock without anyone having seen it
///   (`specs/tla/TaskFieldWrites.tla`, ResolveOnStored).
/// - The written clock includes no open version the page did not show: one
///   that arrived since can be older than the clocks joined here and would be
///   marked resolved unseen (`specs/tla/JournalReplication.tla`,
///   RefuseUnshown). One it does not include stays open.
///
/// Refused, the resolution answers false, and the page reads the versions
/// again.
class ConflictResolutionService {
  new({
    required this._journalDb,
    required ChecklistRepository Function() checklistRepository,
    required this._vectorClockService,
    PersistenceLogic? persistenceLogic,
  }) : _persistence = persistenceLogic ?? getIt<PersistenceLogic>(),
       _checklistRepositoryOf = checklistRepository;

  final PersistenceLogic _persistence;
  final JournalDb _journalDb;
  final VectorClockService _vectorClockService;
  final ChecklistRepository Function() _checklistRepositoryOf;

  /// Resolved on first use: only a checklist's resolution needs it.
  late final ChecklistRepository _checklistRepository =
      _checklistRepositoryOf();

  /// Keeps the version at [position] as it is.
  Future<bool> keep(ConflictVersions versions, int position) =>
      _write(resolveToVersion(versions.all, position), versions);

  /// Writes the version at [base] with the fields of [choices] taken from the
  /// versions named there, and [text] in place of the body of any.
  Future<bool> combine(
    ConflictVersions versions, {
    required int base,
    required Map<EntryField, int> choices,
    EntryText? text,
  }) => _write(
    buildMergedEntity(
      versions: versions.all,
      base: base,
      choices: choices,
      text: text,
    ),
    versions,
  );

  Future<bool> _write(
    JournalEntity resolved,
    ConflictVersions versions,
  ) async {
    final ownHost = await _vectorClockService.getHost();
    Future<bool> isShown() async {
      // Read with its soft deletion, as the page read it: a delete-versus-
      // edit conflict is resolved over the local tombstone.
      final stored = await _journalDb.journalEntityByIdIncludingDeleted(
        resolved.id,
      );
      if (stored?.meta.vectorClock != versions.stored.meta.vectorClock) {
        return false;
      }
      final open = [
        for (final row in await _journalDb.conflictsForEntry(resolved.id))
          if (row.status == ConflictStatus.unresolved.index)
            fromSerialized(row.serialized),
      ];
      return !versions.settlesUnshown(open, ownHost: ownHost);
    }

    Future<bool> write() => _persistence.updateJournalEntity(
      resolved,
      resolved.meta,
      precondition: isShown,
      keepStoredLabels: false,
    );
    if (resolved is! Checklist) return write();
    return _checklistRepository.resolveConflict(resolved, write);
  }
}
