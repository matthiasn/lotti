part of 'sync_event_processor.dart';

/// Resolves [SyncOutboxBundle] manifest payloads into the per-child
/// envelopes consumed by the prepare-phase dispatcher.
extension _OutboxBundleHandler on SyncEventProcessor {
  /// Resolves a [SyncOutboxBundle]'s manifest payload, decodes each child's
  /// `JournalEntity`, and returns the reconstructed bundle for the unpacker
  /// to walk through prepareChild. Entities stay in memory, like those of an
  /// individually sent message: a file per child cost an fsync each.
  ///
  /// The manifest is the single artifact on the wire: it carries every
  /// child's envelope plus, for `SyncJournalEntity`, the full entity body
  /// (the database is the system of record on both ends, so the receiver
  /// does not also need a per-child file event). Inline-payload families
  /// (`SyncEntryLink`, `SyncAiConfig`, `SyncAiConfigDelete`,
  /// `SyncEntityDefinition`, `SyncThemingSelection`, `SyncBackfillRequest`,
  /// `SyncBackfillResponse`) ship their data inside the freezed envelope
  /// and need no separate `payload` field. Agent envelopes
  /// (`SyncAgentEntity`, `SyncAgentLink`) likewise carry their data inline.
  ///
  /// Vector-clock dominance is checked against the database in **one** bulk
  /// query (no N+1): when the local copy already covers the incoming
  /// envelope's clock, the apply pipeline gets the canonical local entity
  /// instead of an older bundled payload. The envelope is still surfaced to
  /// the unpacker so duplicate detection and sequence-log accounting run as
  /// they do for individually-delivered entities.
  Future<ResolvedOutboxSyncBundle?> _resolveOutboxBundleManifest(
    String? jsonPath, {
    String? attachmentEventId,
  }) async {
    // Phase-by-phase timing so a single grep on
    // `processor.resolve.outboxBundle.timing` answers "where is the time
    // going" without guesswork. Numbers in milliseconds, comparable
    // across runs and across hosts. Captured into one log line per
    // bundle so the typical observation is one row per drain — easy to
    // tail or pull into a spreadsheet.
    final totalSw = Stopwatch()..start();
    var fetchMs = 0;
    var diskFallbackMs = 0;
    var decodeMs = 0;
    var dbLookupMs = 0;
    var manifestBytes = 0;
    var entryCount = 0;
    var fromDescriptor = false;

    final jp = jsonPath;
    if (jp == null) {
      _trace(
        'outboxBundle.skipped no jsonPath',
        subDomain: 'processor.resolve.outboxBundle',
      );
      return null;
    }

    final File targetFile;
    try {
      targetFile = _resolveJsonCandidateFile(jp);
    } on FileSystemException catch (e, st) {
      _loggingService.error(
        LogDomain.sync,
        e,
        stackTrace: st,
        subDomain: 'processor.resolve.outboxBundle.invalidPath',
      );
      return null;
    }

    // Reuse the existing descriptor pipeline: the encoding header on the
    // upload tells `decodeAttachmentBytes` to gunzip the manifest bytes
    // transparently, so what comes back is the plain manifest JSON string.
    String? manifestJson;
    final fetchSw = Stopwatch()..start();
    manifestJson = await _fetchFromDescriptor(
      jsonPath: jp,
      targetFile: targetFile,
      typeName: 'outboxBundle',
      attachmentEventId: attachmentEventId,
      // Only a legacy envelope can fall back to the file.
      writeToDisk: attachmentEventId == null,
    );
    fetchMs = fetchSw.elapsedMilliseconds;
    fromDescriptor = manifestJson != null;

    if (manifestJson == null) {
      if (attachmentEventId != null) {
        throw FileSystemException(
          'attachment descriptor not yet available',
          jp,
        );
      }
      // Fall back to disk if the descriptor is not yet registered (text
      // event arrived before the file event made it through catch-up).
      // A failed read — missing file or undecodable bytes alike — surfaces
      // as the FileSystemException File.readAsString always throws, so the
      // queue retries it.
      final diskSw = Stopwatch()..start();
      manifestJson = await targetFile.readAsString();
      diskFallbackMs = diskSw.elapsedMilliseconds;
    }
    manifestBytes = manifestJson.length;

    final Map<String, dynamic> manifest;
    final decodeSw = Stopwatch()..start();
    try {
      // Offload large manifests to a worker isolate; small ones (test
      // fixtures, near-empty bundles) parse inline so the threshold-aware
      // helper saves the isolate spin-up cost when the saved time is
      // smaller than the round-trip overhead.
      final decoded = await decodeJsonStringMaybeIsolate(manifestJson);
      manifest = decoded! as Map<String, dynamic>;
    } catch (e, st) {
      _loggingService.error(
        LogDomain.sync,
        e,
        stackTrace: st,
        subDomain: 'processor.resolve.outboxBundle.parse',
      );
      return null;
    }
    decodeMs = decodeSw.elapsedMilliseconds;

    final version = manifest['version'];
    if (version != SyncTuning.outboxBundleManifestVersion) {
      _loggingService.error(
        LogDomain.sync,
        'outboxBundle manifest version=$version unsupported '
        '(expected ${SyncTuning.outboxBundleManifestVersion}) — skipping',
        subDomain: 'processor.resolve.outboxBundle.unknownVersion',
      );
      return null;
    }

    final rawEntries = manifest['entries'];
    if (rawEntries is! List) {
      _loggingService.error(
        LogDomain.sync,
        'outboxBundle manifest missing entries array',
        subDomain: 'processor.resolve.outboxBundle.malformed',
      );
      return null;
    }

    // First pass: parse envelopes and collect every SyncJournalEntity id we
    // will need a local copy of, so the bulk DB fetch below stays a single
    // round-trip even at the [SyncTuning.outboxBundleMaxSize] cap.
    final parsedEntries = <_OutboxBundleManifestEntry>[];
    final journalEntityIds = <String>{};
    // An entry from a newer build is tried again at the next start, once
    // this build may have learned it, rather than acknowledged unapplied.
    var incomplete = false;
    for (final raw in rawEntries) {
      if (raw is! Map<String, dynamic>) continue;
      final envelopeJson = raw['envelope'];
      if (envelopeJson is! Map<String, dynamic>) continue;
      final SyncMessage envelope;
      try {
        envelope = SyncMessage.fromJson(envelopeJson);
      } catch (e, st) {
        incomplete = true;
        _loggingService.error(
          LogDomain.sync,
          e,
          stackTrace: st,
          subDomain: 'processor.resolve.outboxBundle.envelopeParse',
        );
        continue;
      }
      if (envelope is SyncOutboxBundle) {
        // Defence in depth: nested bundles are rejected by the unpacker
        // too, but skipping here saves work and avoids a bogus DB lookup.
        _trace(
          'outboxBundle.entry.skipNested',
          subDomain: 'processor.resolve.outboxBundle',
        );
        continue;
      }
      parsedEntries.add(
        _OutboxBundleManifestEntry(
          envelope: envelope,
          envelopeJson: envelopeJson,
          payload: raw['payload'],
        ),
      );
      if (envelope is SyncJournalEntity) {
        journalEntityIds.add(envelope.id);
      }
    }

    entryCount = parsedEntries.length;

    // VC-dominance check uses the database as system of record. If no
    // JournalDb was injected (legacy test harness), the dominance check is
    // skipped and the incoming payload is always used; apply compares the
    // clocks again.
    final db = _journalDb;
    final dbSw = Stopwatch()..start();
    final localEntities = journalEntityIds.isEmpty || db == null
        ? const <String, JournalEntity>{}
        : await db.journalEntityMapForIds(journalEntityIds);
    dbLookupMs = dbSw.elapsedMilliseconds;

    final children = <OutboxBundleChildEnvelope>[];
    for (final parsed in parsedEntries) {
      final envelope = parsed.envelope;
      final payload = parsed.payload;
      JournalEntity? journalEntity;

      if (envelope is SyncJournalEntity) {
        final local = localEntities[envelope.id];
        final localVc = local?.meta.vectorClock;
        final incomingVc = envelope.vectorClock;
        var localDominates = false;
        if (local != null && localVc != null && incomingVc != null) {
          final cmp = VectorClock.compare(localVc, incomingVc);
          localDominates =
              cmp == VclockStatus.a_gt_b || cmp == VclockStatus.equal;
        }

        try {
          _resolveJsonCandidateFile(envelope.jsonPath);
        } on FileSystemException catch (e, st) {
          _loggingService.error(
            LogDomain.sync,
            e,
            stackTrace: st,
            subDomain: 'processor.resolve.outboxBundle.invalidEntryPath',
          );
          return null;
        }
        if (localDominates) {
          journalEntity = local;
          _trace(
            'outboxBundle.entry.localDominates id=${envelope.id} '
            'jsonPath=${envelope.jsonPath}',
            subDomain: 'processor.resolve.outboxBundle',
          );
        } else {
          if (payload is! Map<String, dynamic>) {
            // Malformed manifest: a SyncJournalEntity envelope without an
            // inline payload cannot be applied. Skipping this child would
            // ack the bundle while the entity never reaches the local DB
            // (silent loss). Drop the whole bundle instead — peers can
            // recover the entry via the sequence-log backfill path.
            _loggingService.error(
              LogDomain.sync,
              'outboxBundle entry missing payload for SyncJournalEntity '
              'id=${envelope.id} jsonPath=${envelope.jsonPath} — '
              'dropping the whole bundle so missing entries surface via '
              'the sequence-log backfill path instead of being lost',
              subDomain: 'processor.resolve.outboxBundle.missingPayload',
            );
            return null;
          }
          try {
            journalEntity = JournalEntity.fromJson(payload);
          } catch (e, st) {
            incomplete = true;
            _loggingService.error(
              LogDomain.sync,
              e,
              stackTrace: st,
              subDomain: 'processor.resolve.outboxBundle.payloadParse',
            );
            continue;
          }
        }
      }

      children.add(
        OutboxBundleChildEnvelope(
          syncMessage: envelope,
          rawJson: parsed.envelopeJson,
          journalEntity: journalEntity,
        ),
      );
    }

    _trace(
      'totalMs=${totalSw.elapsedMilliseconds} '
      'fetchMs=$fetchMs '
      'fromDescriptor=$fromDescriptor '
      'diskFallbackMs=$diskFallbackMs '
      'manifestBytes=$manifestBytes '
      'decodeMs=$decodeMs '
      'entries=$entryCount '
      'dbLookupMs=$dbLookupMs '
      'dbHits=${localEntities.length}/${journalEntityIds.length}',
      subDomain: 'processor.resolve.outboxBundle.timing',
    );

    return ResolvedOutboxSyncBundle(
      children: children,
      jsonPath: jp,
      incomplete: incomplete,
    );
  }
}

/// One parsed entry from a [SyncOutboxBundle]'s manifest: the deserialized
/// envelope plus its inline payload (only present for [SyncJournalEntity]
/// children — agent and inline-only families carry their data inside the
/// envelope itself).
class _OutboxBundleManifestEntry {
  new({
    required this.envelope,
    required this.envelopeJson,
    required this.payload,
  });

  final SyncMessage envelope;
  final Map<String, dynamic> envelopeJson;
  final Object? payload;
}
