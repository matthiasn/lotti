import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

/// Reads a 16-bit PCM WAV file block by block as mono samples in -1..1, so a
/// long recording never sits in memory whole.
class WavReader {
  new _(
    this._file, {
    required this.sampleRate,
    required this._channels,
    required this._remaining,
  });

  /// Opens the file at [path], or throws a [FormatException] when it is not
  /// 16-bit PCM WAV.
  factory open(String path) {
    final file = File(path).openSync();
    try {
      return WavReader._afterHeader(file);
    } catch (_) {
      file.closeSync();
      rethrow;
    }
  }

  factory _afterHeader(RandomAccessFile file) {
    final riff = file.readSync(12);
    if (riff.length < 12 ||
        _tag(riff, 0) != 'RIFF' ||
        _tag(riff, 8) != 'WAVE') {
      throw const FormatException('Not a WAV file');
    }
    int? sampleRate;
    int? channels;
    while (true) {
      final header = file.readSync(8);
      if (header.length < 8) {
        throw const FormatException('The WAV file has no audio');
      }
      final size = ByteData.sublistView(header).getUint32(4, Endian.little);
      final start = file.positionSync();
      if (_tag(header, 0) == 'fmt ') {
        final bytes = file.readSync(math.min(size, 16));
        if (bytes.length < 16) {
          throw const FormatException('The WAV format is cut off');
        }
        final format = ByteData.sublistView(bytes);
        final encoding = format.getUint16(0, Endian.little);
        channels = format.getUint16(2, Endian.little);
        sampleRate = format.getUint32(4, Endian.little);
        // 0xFFFE is the extensible header, which PCM may use as well.
        if ((encoding != 1 && encoding != 0xFFFE) ||
            format.getUint16(14, Endian.little) != 16 ||
            channels == 0 ||
            sampleRate == 0) {
          throw const FormatException('Only 16-bit PCM WAV is supported');
        }
      } else if (_tag(header, 0) == 'data') {
        if (sampleRate == null || channels == null) {
          throw const FormatException('The WAV file does not say its format');
        }
        return WavReader._(
          file,
          sampleRate: sampleRate,
          channels: channels,
          // A writer that streamed the file may have left a size of its own
          // invention; what is on disk is what there is to read.
          remaining: math.min(size, file.lengthSync() - start),
        );
      }
      // Chunks are padded to an even length.
      file.setPositionSync(start + size + (size & 1));
    }
  }

  final RandomAccessFile _file;
  final int sampleRate;
  final int _channels;
  int _remaining;

  /// How long the audio that is not read yet lasts.
  Duration get remaining => Duration(
    microseconds:
        _remaining ~/
        (_channels * 2) *
        Duration.microsecondsPerSecond ~/
        sampleRate,
  );

  /// The next [frames] mono samples, fewer at the end, or null after it.
  Float32List? read(int frames) {
    final frameBytes = _channels * 2;
    final wanted = math.min(frames, _remaining ~/ frameBytes);
    if (wanted == 0) return null;
    final bytes = _file.readSync(wanted * frameBytes);
    _remaining -= wanted * frameBytes;
    return monoFromPcm16(bytes, channels: _channels);
  }

  void close() => _file.closeSync();
}

/// The whole frames of interleaved 16-bit little-endian PCM, as mono samples
/// in -1..1.
Float32List monoFromPcm16(Uint8List bytes, {required int channels}) {
  final frameBytes = channels * 2;
  final data = ByteData.sublistView(bytes);
  final samples = Float32List(bytes.length ~/ frameBytes);
  for (var frame = 0; frame < samples.length; frame++) {
    var sum = 0;
    for (var channel = 0; channel < channels; channel++) {
      sum += data.getInt16(frame * frameBytes + channel * 2, Endian.little);
    }
    samples[frame] = sum / (channels * 32768);
  }
  return samples;
}

String _tag(Uint8List bytes, int offset) =>
    String.fromCharCodes(bytes, offset, offset + 4);
