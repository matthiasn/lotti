import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/audio_highlight.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/spoken_take.dart';
import 'package:lotti/logic/media/audio_metadata_extractor.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/file_utils.dart';
import 'package:lotti/utils/spoken_passage.dart';
import 'package:path/path.dart' as path;
import 'package:uuid/uuid.dart';

/// Keeps the audio of what the owner told a day's planner about their day.
///
/// Most of what is said to the planner is an instruction, and its audio is
/// gone once the words are written down. Only the planner can tell a recap
/// from "move the gym to five", so the takes of a turn wait here while it is
/// answered: writing the day's summary from them keeps them as recordings,
/// linked from the day's plan, and an answer without one lets them go.
///
/// shortcut: in memory, so takes waiting for a Retry are lost with the app;
/// their words are in the chat. Store them once that is missed.
class DayRecapKeeper {
  new({required this._persistence, required this._logger});

  final PersistenceLogic _persistence;
  final DomainLogger _logger;
  static const _uuid = Uuid();

  /// The takes of the turn each planner is answering, by its agent id.
  final Map<String, List<SpokenTake>> _waiting = {};

  /// Recaps that could not be stored, for the next try.
  final List<_Recap> _unsaved = [];

  /// Holds [takes] while the planner [agentId] answers the turn they are in.
  void hold(String agentId, List<SpokenTake> takes) {
    if (takes.isEmpty) return;
    (_waiting[agentId] ??= []).addAll(takes);
  }

  /// The planner [agentId] has answered: what it did not keep goes. A recap
  /// it kept but that could not be stored is tried again.
  Future<void> letGo(String agentId) async {
    await discard(_waiting.remove(agentId) ?? const []);
    await _store();
  }

  /// Deletes [takes] that will not be sent.
  Future<void> discard(List<SpokenTake> takes) async {
    for (final take in takes) {
      try {
        await File(take.filePath).delete();
      } on FileSystemException {
        // Gone already, or left to the system's temp cleanup.
      }
    }
  }

  /// Keeps what was said in the turn [agentId] is answering as recordings
  /// about the day [dayId], with [bestMoment] on the one that says it. It is
  /// kept when the planner says it is about the day ([isRecap]), or quotes
  /// it. Never throws: the summary stands without its audio.
  Future<void> keep({
    required String agentId,
    required String dayId,
    required DateTime day,
    required bool isRecap,
    String? bestMoment,
  }) async {
    final takes = _waiting[agentId] ?? const [];
    if (!isRecap &&
        (bestMoment == null ||
            !takes.any(
              (take) => verbatimPassage(take.transcript, bestMoment) != null,
            ))) {
      return;
    }
    _waiting.remove(agentId);
    for (final take in takes) {
      _unsaved.add(_Recap(take, dayId: dayId, day: day, quote: bestMoment));
    }
    await _store();
  }

  /// Stores every recap that waits for it. One that fails waits on, with its
  /// audio, unless that is gone.
  Future<void> _store() async {
    final due = [..._unsaved];
    _unsaved.clear();
    for (final recap in due) {
      try {
        if (recap.recordingId == null && !await _save(recap)) {
          _unsaved.add(recap);
          continue;
        }
        // A day's plan is no journal entry, so the create does not link to it.
        await _persistence.createLink(
          fromId: recap.dayId,
          toId: recap.recordingId!,
        );
        await discard([recap.take]);
      } on Object catch (error, stackTrace) {
        if (recap.recordingId != null ||
            File(recap.take.filePath).existsSync()) {
          _unsaved.add(recap);
        }
        _logger.error(
          LogDomain.persistence,
          error,
          stackTrace: stackTrace,
          subDomain: 'dayRecap.keep',
        );
      }
    }
  }

  /// Makes the recording of [recap] and notes its id.
  Future<bool> _save(_Recap recap) async {
    final _Recap(:take, :day, quote: bestMoment) = recap;
    final directory = AudioMetadataExtractor.computeRelativePath(
      take.startedAt,
    );
    final folder = await createAssetDirectory(directory);
    final name = AudioMetadataExtractor.claimAvailableFileName(
      directory: folder,
      preferredFileName: AudioMetadataExtractor.computeTargetFileName(
        take.startedAt,
        'm4a',
      ),
    );
    final file = File(path.join(folder, name));
    var saved = false;
    try {
      final bytes = await File(take.filePath).readAsBytes();
      await file.writeAsBytes(bytes, flush: true);
      final endedAt = take.startedAt.add(take.duration);
      final heardBy = take.heardBy;
      final segments = take.segments;
      final recording = JournalAudio(
        meta: await _persistence.createMetadata(
          dateFrom: take.startedAt,
          dateTo: endedAt,
        ),
        entryText: EntryText(
          plainText: take.transcript,
          markdown: take.transcript,
        ),
        data: AudioData(
          dateFrom: take.startedAt,
          dateTo: endedAt,
          audioFile: name,
          audioDirectory: directory,
          duration: take.duration,
          referencedDay: DateTime.utc(day.year, day.month, day.day),
          transcripts: [
            AudioTranscript(
              id: _uuid.v4(),
              created: endedAt,
              library: heardBy?.provider.name ?? '',
              model: heardBy?.model.providerModelId ?? '',
              detectedLanguage: '-',
              transcript: take.transcript,
            ),
          ],
          transcriptTimings: segments == null
              ? const {}
              : spokenTimings(
                  text: take.transcript,
                  audioBytes: bytes,
                  providerId: heardBy?.provider.id ?? '',
                  model: heardBy?.model.providerModelId ?? '',
                  segments: segments,
                  createdAt: endedAt,
                ),
        ),
      );
      final highlight = bestMoment == null
          ? null
          : spokenHighlight(
              recording,
              quote: bestMoment,
              source: AudioHighlightSource.agent,
            );
      saved =
          await _persistence.createDbEntity(
            recording.copyWith(
              data: recording.data.copyWith(highlight: highlight),
            ),
          ) ==
          true;
      if (saved) recap.recordingId = recording.meta.id;
      return saved;
    } finally {
      if (!saved) await file.delete();
    }
  }
}

/// What was said about a day, on its way to a recording.
class _Recap {
  new(this.take, {required this.dayId, required this.day, required this.quote});

  final SpokenTake take;
  final String dayId;
  final DateTime day;

  /// The best moment the planner chose, on the take that says it.
  final String? quote;

  /// The recording, once it is stored; only its link to the day may miss.
  String? recordingId;
}

final dayRecapKeeperProvider = Provider<DayRecapKeeper>(
  (ref) => DayRecapKeeper(
    persistence: ref.watch(persistenceLogicProvider),
    logger: ref.watch(domainLoggerProvider),
  ),
  name: 'dayRecapKeeperProvider',
);
