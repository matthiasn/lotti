import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/audio_highlight.dart';
import 'package:lotti/classes/audio_note.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/spoken_passage.dart';

/// The [SpeechRepository] bound to the scope's persistence services.
final speechRepositoryProvider = Provider<SpeechRepository>(
  (ref) => SpeechRepository(
    persistenceLogic: ref.watch(persistenceLogicProvider),
    journalDb: ref.watch(journalDbProvider),
    domainLogger: ref.watch(domainLoggerProvider),
  ),
  name: 'speechRepositoryProvider',
);

/// Persistence helpers for audio journal entries — a thin layer over
/// [PersistenceLogic].
///
/// [createAudioEntry] persists a recorded `AudioNote` as a `JournalAudio` entry
/// (optionally linked to another entry and category-scoped), [updateLanguage]
/// sets the detected/selected transcription language on an entry,
/// [removeAudioTranscript] drops a transcript from an existing entry, and
/// [setBestMoment] keeps the passage of it an agent chose.
class SpeechRepository {
  new({
    required this._persistenceLogic,
    required this._journalDb,
    required this._domainLogger,
  });

  final PersistenceLogic _persistenceLogic;
  final JournalDb _journalDb;
  final DomainLogger _domainLogger;

  /// Persists [audioNote] as a `JournalAudio` entry.
  ///
  /// Derives the entry's `dateFrom`/`dateTo` from the note's creation time and
  /// duration, stamps it with import-flag metadata (with a deterministic UUIDv5
  /// keyed on the encoded audio data), and stores it via [PersistenceLogic].
  /// When [linkedId] is given the new entry is linked to that parent (e.g. a
  /// task); [categoryId] scopes it to a category. Returns the created entry, or
  /// `null` if persistence fails.
  Future<JournalAudio?> createAudioEntry(
    AudioNote audioNote, {
    String? linkedId,
    String? categoryId,
  }) async {
    try {
      final audioData = AudioData(
        audioDirectory: audioNote.audioDirectory,
        duration: audioNote.duration,
        audioFile: audioNote.audioFile,
        dateTo: audioNote.createdAt.add(audioNote.duration),
        dateFrom: audioNote.createdAt,
        dayContext: audioNote.dayContext,
        referencedDay: switch (audioNote.checkInDay) {
          final day? => DateTime.utc(day.year, day.month, day.day),
          null => null,
        },
        unconfirmed: audioNote.checkInDay == null ? null : true,
      );

      final dateFrom = audioData.dateFrom;
      final dateTo = audioData.dateTo;

      final journalEntity = JournalAudio(
        data: audioData,
        meta: await _persistenceLogic.createMetadata(
          dateFrom: dateFrom,
          dateTo: dateTo,
          uuidV5Input: json.encode(audioData),
          flag: EntryFlag.import,
          categoryId: categoryId,
        ),
      );
      final persisted = await _persistenceLogic.createDbEntity(
        journalEntity,
        linkedId: linkedId,
      );
      if (persisted != true) {
        _domainLogger.error(
          LogDomain.persistence,
          StateError('Audio journal entry was not inserted'),
          subDomain: 'createAudioEntry.rejected',
        );
        return null;
      }

      return journalEntity;
    } catch (exception, stackTrace) {
      _domainLogger.error(
        LogDomain.persistence,
        exception,
        stackTrace: stackTrace,
        subDomain: 'createAudioEntry',
      );
    }

    return null;
  }

  /// Sets the transcription [language] on the audio entry with
  /// [journalEntityId].
  ///
  /// Looks the entry up, and only mutates it when it is a `JournalAudio`
  /// (logging otherwise). The language is the user/auto-detected code used by
  /// downstream transcription; a no-op for non-audio entries.
  Future<void> updateLanguage({
    required String journalEntityId,
    required String language,
  }) async {
    try {
      final journalEntity = await _journalDb.journalEntityById(
        journalEntityId,
      );

      await journalEntity?.maybeMap(
        journalAudio: (JournalAudio item) async {
          await _persistenceLogic.updateDbEntity(
            item.copyWith(
              meta: await _persistenceLogic.updateMetadata(journalEntity.meta),
              data: item.data.copyWith(language: language),
            ),
          );
        },
        orElse: () async {
          _domainLogger.error(
            LogDomain.persistence,
            'not an audio entry',
            subDomain: 'updateLanguage',
          );
        },
      );
    } catch (exception, stackTrace) {
      _domainLogger.error(
        LogDomain.persistence,
        exception,
        stackTrace: stackTrace,
        subDomain: 'updateLanguage',
      );
    }
  }

  /// Removes [transcript] from the audio entry with [journalEntityId].
  ///
  /// Matches the transcript to drop by its `created` timestamp and rewrites the
  /// entry's transcript list without it. Returns `false` only when the entry
  /// does not exist; otherwise returns `true` (including the no-op case where
  /// the entry is not a `JournalAudio`, which is logged).
  Future<bool> removeAudioTranscript({
    required String journalEntityId,
    required AudioTranscript transcript,
  }) async {
    try {
      final journalEntity = await _journalDb.journalEntityById(
        journalEntityId,
      );

      if (journalEntity == null) {
        return false;
      }

      await journalEntity.maybeMap(
        journalAudio: (JournalAudio journalAudio) async {
          final data = journalAudio.data;
          final updatedData = journalAudio.data.copyWith(
            transcripts: data.transcripts
                ?.where((element) => element.created != transcript.created)
                .toList(),
          );

          await _persistenceLogic.updateDbEntity(
            journalAudio.copyWith(
              meta: await _persistenceLogic.updateMetadata(journalEntity.meta),
              data: updatedData,
            ),
          );
        },
        orElse: () async {
          _domainLogger.error(
            LogDomain.persistence,
            'not an audio entry',
            subDomain: 'removeAudioTranscript',
          );
        },
      );
    } catch (exception, stackTrace) {
      _domainLogger.error(
        LogDomain.persistence,
        exception,
        stackTrace: stackTrace,
        subDomain: 'removeAudioTranscript',
      );
    }
    return true;
  }

  /// Keeps [quote] as the best moment of the recording [journalEntityId],
  /// chosen by an agent. The recording has to say it word for word, as it is
  /// stored now, and one that has a best moment, or whose owner wants none,
  /// keeps what it has. Returns whether [quote] is now stored.
  Future<bool> setBestMoment(String journalEntityId, String quote) async {
    try {
      // Reset per run: the update can call this again on a newer version.
      var taken = false;
      final written = await _persistenceLogic.updateEntity(
        journalEntityId,
        (stored) {
          taken = false;
          if (stored is! JournalAudio || stored.data.highlight != null) {
            return null;
          }
          final highlight = spokenHighlight(
            stored,
            quote: quote,
            source: AudioHighlightSource.agent,
          );
          if (highlight == null) return null;
          taken = true;
          return stored.copyWith(
            data: stored.data.copyWith(highlight: highlight),
          );
        },
      );
      return taken && written;
    } catch (exception, stackTrace) {
      _domainLogger.error(
        LogDomain.persistence,
        exception,
        stackTrace: stackTrace,
        subDomain: 'setBestMoment',
      );
      return false;
    }
  }
}
