import 'dart:io';

import 'package:lotti/features/ai/speech/wav_resampler.dart';
import 'package:lotti/features/ai/util/audio_converter_channel.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/platform.dart';

/// Saves the take at a temp path to the journal as a recording, answering
/// whether it is now safely there.
typedef ChatFailedTakeKeeper = Future<bool> Function(String filePath);

/// Looks after the file of a take that must outlive its transcription: one
/// whose words could not be read, or one its host asked for; and makes long
/// ones small enough to read.
///
/// The journal stores M4A only, so a take recorded as WAV is encoded first.
class ChatTakeKeeper {
  const new({
    required this.logger,
    required this.encodeM4a,
    required this.keep,
    this.shrink = shrinkWav,
    this.maxReadBytes = 60 * 1000 * 1000,
    this.maxAndroidEncodeBytes = 100 * 1000 * 1000,
  });

  final DomainLogger logger;
  final AudioPathConverter encodeM4a;
  final ChatFailedTakeKeeper keep;
  final AudioPathConverter shrink;

  /// The largest WAV that is read as it is, about ten minutes.
  final int maxReadBytes;

  /// The largest WAV that Android's encoder is given: it holds all of the
  /// sound in memory, and running out there ends the app. About fifty minutes
  /// once made smaller.
  final int maxAndroidEncodeBytes;

  /// Makes a long WAV smaller in its place, before it is read: transcription
  /// holds the file in memory more than once, and so do some encoders. One
  /// that cannot be is left as it is. Never throws.
  Future<void> shrinkLong(String filePath) async {
    final smaller = '$filePath.small';
    try {
      final file = File(filePath);
      if (await file.length() <= maxReadBytes) return;
      await shrink(inputPath: filePath, outputPath: smaller);
      // Not if the take was cancelled, and its file deleted, meanwhile.
      if (file.existsSync()) {
        File(smaller).renameSync(filePath);
        return;
      }
    } catch (e, s) {
      logger.error(
        LogDomain.chat,
        e,
        stackTrace: s,
        subDomain: 'shrinkTake',
        message: 'Could not make a long dictation take smaller',
      );
    }
    await discard(smaller);
  }

  /// Saves a take whose transcription failed to the journal, unlinked — it
  /// was words for a text field, not a check-in on anything. Never throws.
  ///
  /// The caller has handed the file over: nothing else deletes it. Once the
  /// journal holds its own copy the temp file is removed here. When the
  /// journal cannot take it, the file is moved beside the recorder's temp
  /// directory; and if even that fails it is left where it is — the
  /// directory is only ever removed when empty, so it stays on disk.
  Future<bool> keepFailed(String filePath) async {
    var takePath = filePath;
    try {
      takePath = await _asM4a(filePath);
      if (await keep(takePath)) {
        await discard(takePath);
        return true;
      }
    } catch (e, s) {
      logger.error(
        LogDomain.chat,
        e,
        stackTrace: s,
        subDomain: 'keepFailedTake',
        message: 'Could not save a failed dictation take to the journal',
      );
    }
    await _setAside(takePath);
    return false;
  }

  /// The take at [filePath] as the M4A its host stores, or null when it could
  /// not be made one; the recording is then set aside, not lost. A take that
  /// is no longer [wanted] by then leaves nothing.
  Future<String?> handOver(
    String filePath, {
    required bool Function() wanted,
  }) async {
    try {
      final encoded = await _asM4a(filePath);
      if (wanted()) return encoded;
      await discard(encoded);
      return null;
    } catch (e, s) {
      logger.error(
        LogDomain.chat,
        e,
        stackTrace: s,
        subDomain: 'handOverTake',
        message: 'Could not encode a dictation take',
      );
      await (wanted() ? _setAside(filePath) : discard(filePath));
      return null;
    }
  }

  /// Encodes a WAV take as an M4A in its place. A take that is one already is
  /// left as it is.
  Future<String> _asM4a(String filePath) async {
    const wav = '.wav';
    if (!filePath.endsWith(wav)) return filePath;
    if (isAndroid) {
      final bytes = await File(filePath).length();
      if (bytes > maxAndroidEncodeBytes) {
        throw StateError('A take of $bytes bytes is too long to encode');
      }
    }
    final encoded =
        '${filePath.substring(0, filePath.length - wav.length)}.m4a';
    try {
      await encodeM4a(inputPath: filePath, outputPath: encoded);
    } catch (_) {
      await discard(encoded);
      rethrow;
    }
    await discard(filePath);
    return encoded;
  }

  /// Moves a take nobody could store out of the way of the cleanup.
  Future<void> _setAside(String filePath) async {
    try {
      final file = File(filePath);
      final aside =
          '${file.parent.parent.path}/lotti_unsaved_${file.uri.pathSegments.last}';
      await file.rename(aside);
      logger.error(
        LogDomain.chat,
        'A dictation take could not be saved to the journal; left at $aside',
        subDomain: 'keepFailedTake',
      );
    } catch (e, s) {
      logger.error(
        LogDomain.chat,
        e,
        stackTrace: s,
        subDomain: 'keepFailedTake.setAside',
      );
    }
  }

  /// Deletes a file whose sound is safe elsewhere, or was never written; a
  /// leftover temp file loses nothing.
  Future<void> discard(String path) async {
    try {
      await File(path).delete();
    } catch (_) {
      // A stray temp copy is harmless, and the system clears it in time.
    }
  }
}
