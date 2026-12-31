import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Writes 16-bit PCM to a WAV file as it is recorded. The header, which says
/// how much audio there is, is written by [close].
class WavWriter {
  new(String path, {required this.sampleRate, required this.channels})
    : _file = File(path).openSync(mode: FileMode.write) {
    try {
      _file.writeFromSync(Uint8List(_headerBytes));
    } catch (_) {
      _file.closeSync();
      rethrow;
    }
  }

  static const _headerBytes = 44;

  final RandomAccessFile _file;

  /// What the audio turned out to be, if the microphone could not give what
  /// was asked for; the header says what these hold when it is written.
  int sampleRate;
  int channels;

  int _audioBytes = 0;
  bool _closed = false;

  void add(Uint8List pcm) {
    _file.writeFromSync(pcm);
    _audioBytes += pcm.length;
  }

  /// Completes the file. A second call does nothing.
  void close() {
    if (_closed) return;
    _closed = true;
    try {
      final frameBytes = channels * 2;
      final header = ByteData(_headerBytes)
        ..setUint32(4, _headerBytes - 8 + _audioBytes, Endian.little)
        ..setUint32(16, 16, Endian.little)
        ..setUint16(20, 1, Endian.little)
        ..setUint16(22, channels, Endian.little)
        ..setUint32(24, sampleRate, Endian.little)
        ..setUint32(28, sampleRate * frameBytes, Endian.little)
        ..setUint16(32, frameBytes, Endian.little)
        ..setUint16(34, 16, Endian.little)
        ..setUint32(40, _audioBytes, Endian.little);
      final bytes = header.buffer.asUint8List()
        ..setAll(0, ascii.encode('RIFF'))
        ..setAll(8, ascii.encode('WAVEfmt '))
        ..setAll(36, ascii.encode('data'));
      _file
        ..setPositionSync(0)
        ..writeFromSync(bytes);
    } finally {
      _file.closeSync();
    }
  }
}
