import 'dart:typed_data';

/// Writes numbers of any number of bits one after the other.
class BitWriter {
  Uint8List _bytes = Uint8List(1024);
  int _length = 0;
  int _held = 0;
  int _heldBits = 0;

  void write(int value, int bits) {
    _held = (_held << bits) | value;
    _heldBits += bits;
    while (_heldBits >= 8) {
      _heldBits -= 8;
      if (_length == _bytes.length) {
        _bytes = Uint8List(_length * 2)..setRange(0, _length, _bytes);
      }
      _bytes[_length++] = (_held >> _heldBits) & 0xFF;
    }
    _held &= (1 << _heldBits) - 1;
  }

  /// Exp-Golomb: small numbers get few bits.
  void writeUnsigned(int value) {
    final bits = (value + 1).bitLength;
    write(0, bits - 1);
    write(value + 1, bits);
  }

  void writeSigned(int value) =>
      writeUnsigned(value > 0 ? 2 * value - 1 : -2 * value);

  /// Fills up the last byte.
  void finish() {
    write(1, 1);
    if (_heldBits > 0) write(0, 8 - _heldBits);
  }

  /// The bytes with [head] before them. Two zeros in a row begin something new
  /// in a stream, so a 3 is put where they would by chance.
  Uint8List takeNal(int head) {
    final nal = Uint8List(1 + _length + _length ~/ 2);
    nal[0] = head;
    var length = 1;
    var zeros = 0;
    for (var i = 0; i < _length; i++) {
      final byte = _bytes[i];
      if (zeros == 2 && byte <= 3) {
        nal[length++] = 3;
        zeros = 0;
      }
      nal[length++] = byte;
      zeros = byte == 0 ? zeros + 1 : 0;
    }
    return Uint8List.sublistView(nal, 0, length);
  }
}
