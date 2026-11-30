import 'package:clock/clock.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/sync_sequence_payload_type.dart';
import 'package:lotti/services/vector_clock_service.dart';
import 'package:lotti/utils/stored_instant.dart';
import 'package:lotti/utils/timezone.dart';
import 'package:uuid/uuid.dart';

/// Service responsible for creating and updating journal entry metadata.
///
/// This service handles:
/// - UUID generation (v1 for unique entries, v5 for deterministic deduplication)
/// - Vector clock management via [VectorClockService]
/// - Timezone and UTC offset handling
///
/// By extracting metadata operations into a dedicated service, we improve
/// testability and maintain single responsibility in `PersistenceLogic`.
class MetadataService {
  MetadataService({
    required this._vectorClockService,
  });

  final VectorClockService _vectorClockService;
  final _uuid = const Uuid();

  /// Creates a [Metadata] object with a caller-chosen [id], or else with
  /// either a random UUID v1 ID or a deterministic UUID v5 ID.
  ///
  /// If [id] is provided it is the entry's id, and [uuidV5Input] is ignored.
  /// Otherwise, if [uuidV5Input] is provided, it will be used as the basis for
  /// the UUID v5 ID. This is useful for deduplicating entries (e.g., health
  /// data imports).
  ///
  /// The id is chosen here, before the vector clock is reserved, because the
  /// reservation names it: after a crash, settlement looks that id up to prove
  /// whether the write landed. Never replace the returned id with
  /// `copyWith(id: ...)` — the reservation would name an entry that is never
  /// written, and settlement would burn a counter whose entry is on disk.
  ///
  /// The [dateFrom] and [dateTo] parameters are optional and will default to
  /// the current date and time if not provided. They can differ when importing
  /// photos from the camera roll, for example.
  Future<Metadata> createMetadata({
    DateTime? dateFrom,
    DateTime? dateTo,
    String? uuidV5Input,
    bool? private,
    List<String>? labelIds,
    String? categoryId,
    bool? starred,
    EntryFlag? flag,
    String? id,
  }) async {
    final now = clock.now();
    final entryId = id ?? generateId(uuidV5Input: uuidV5Input);
    final vc = await _vectorClockService.getNextVectorClock(
      payload: (id: entryId, type: SyncSequencePayloadType.journalEntity),
    );

    return Metadata(
      createdAt: now,
      updatedAt: now,
      dateFrom: dateFrom ?? now,
      dateTo: dateTo ?? now,
      id: entryId,
      vectorClock: vc,
      private: private,
      labelIds: labelIds,
      categoryId: categoryId,
      starred: starred,
      timezone: await getLocalTimezone(clock: clock.now),
      utcOffset: now.timeZoneOffset.inMinutes,
      flag: flag,
    );
  }

  /// Generates an ID for a journal entry.
  ///
  /// If [uuidV5Input] is provided, returns a deterministic UUID v5 based on the
  /// input string. This prevents inserting the same external entity multiple times.
  ///
  /// If [uuidV5Input] is null, returns a random UUID v1.
  String generateId({String? uuidV5Input}) {
    if (uuidV5Input != null) return deterministicId(uuidV5Input);
    return _uuid.v1();
  }

  /// The id [generateId] derives from [uuidV5Input]: the same on every device,
  /// so a caller can look the entity up before it creates it.
  static String deterministicId(String uuidV5Input) =>
      const Uuid().v5(Namespace.nil.value, uuidV5Input);

  /// Updates existing [Metadata] with a new vector clock and optional field changes.
  ///
  /// Always increments the vector clock based on the previous clock.
  /// The `updatedAt` timestamp is set to the current time — or just after
  /// the instant the previous `updatedAt` names ([editInstant]), when this
  /// device's clock is behind the one that wrote it. An edit must be later than what it edits: the merges of
  /// concurrent versions keep the later edit, and a successor stamped
  /// before its predecessor let three devices keep different rows
  /// (`specs/lean/README.md`). `utcOffset`
  /// and `timezone` to this device's: the pair describes the stamp beside
  /// it, as it does at creation. Kept from creation, a check-in touched from
  /// another zone carried a new `updatedAt` beside the old offset, and every
  /// device read the touch as an instant hours off — before the briefing it
  /// should have made stale (`storedInstant`, ADR 0114). A
  /// `dateFrom`'s own instant was never recoverable from the offset: a
  /// backdated entry carries the offset of the day it was saved, not of the
  /// day it names, which is why the cadence reads `dateFrom` by its
  /// calendar components.
  ///
  /// Use [clearCategoryId] to explicitly clear the category (set to null).
  /// Use [clearLabelIds] to explicitly clear the labels (set to null).
  Future<Metadata> updateMetadata(
    Metadata metadata, {
    DateTime? dateFrom,
    DateTime? dateTo,
    String? categoryId,
    bool clearCategoryId = false,
    DateTime? deletedAt,
    List<String>? labelIds,
    bool clearLabelIds = false,
  }) async {
    final now = clock.now();
    // The instant the previous stamp names, not its components: a peer in a
    // zone ahead writes later-looking components for an earlier instant.
    final previous = editInstant(metadata.updatedAt, metadata.utcOffset);
    final stamp = now.isAfter(previous)
        ? now
        : now.add(previous.difference(now) + const Duration(microseconds: 1));
    return metadata.copyWith(
      updatedAt: stamp,
      // The stamp's own offset and zone: a clamp across a daylight-saving
      // change lands in another offset than now's.
      utcOffset: stamp.timeZoneOffset.inMinutes,
      timezone: await getLocalTimezone(clock: () => stamp),
      vectorClock: await _vectorClockService.getNextVectorClock(
        previous: metadata.vectorClock,
        payload: (
          id: metadata.id,
          type: SyncSequencePayloadType.journalEntity,
        ),
      ),
      dateFrom: dateFrom ?? metadata.dateFrom,
      dateTo: dateTo ?? metadata.dateTo,
      categoryId: clearCategoryId ? null : categoryId ?? metadata.categoryId,
      deletedAt: deletedAt ?? metadata.deletedAt,
      labelIds: clearLabelIds ? null : labelIds ?? metadata.labelIds,
    );
  }
}
