import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/logic/video/bit_writer.dart';

void main() {
  String bitsOf(void Function(BitWriter bits) write) {
    final bits = BitWriter();
    write(bits);
    bits.finish();
    return [
      for (final byte in bits.takeNal(0).skip(1))
        byte.toRadixString(2).padLeft(8, '0'),
    ].join();
  }

  test('writes numbers in as many bits as asked for, the first one first', () {
    expect(
      bitsOf(
        (bits) => bits
          ..write(5, 3)
          ..write(1, 6),
      ),
      '1010000011000000',
    );
    expect(bitsOf((bits) => bits.write(0x80000001, 32)), startsWith('1000'));
  });

  test('writes numbers so that small ones are short', () {
    for (final (value, code) in [
      (0, '1'),
      (1, '010'),
      (2, '011'),
      (3, '00100'),
      (7, '0001000'),
    ]) {
      expect(bitsOf((bits) => bits.writeUnsigned(value)), startsWith(code));
    }
    for (final (value, code) in [
      (0, '1'),
      (1, '010'),
      (-1, '011'),
      (2, '00100'),
      (-2, '00101'),
    ]) {
      expect(bitsOf((bits) => bits.writeSigned(value)), startsWith(code));
    }
  });

  test('never has what a player takes for the start of the next unit', () {
    final bits = BitWriter()
      ..write(0, 24)
      ..write(1, 8)
      ..write(0, 16)
      ..write(3, 8)
      ..finish();
    expect(
      bits.takeNal(0x65),
      [0x65, 0, 0, 3, 0, 1, 0, 0, 3, 3, 0x80],
    );
  });
}
