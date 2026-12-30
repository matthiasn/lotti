import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/events/logic/pictures_to_pdf.dart';

void main() {
  final jpegs = [
    Uint8List.fromList([0xFF, 0xD8, 1, 2, 3, 0xFF, 0xD9]),
    Uint8List.fromList([0xFF, 0xD8, 4, 0xFF, 0xD9]),
  ];
  final bytes = picturesToPdf(jpegs, width: 20, height: 28, title: 'Gala 🐧');
  final text = latin1.decode(bytes);

  test('has a page of A4 for each picture, with its bytes as they are', () {
    expect(text, startsWith('%PDF-1.4\n'));
    expect(text.trimRight(), endsWith('%%EOF'));
    expect(text, contains('/Count 2/Kids[4 0 R 7 0 R]'));
    expect('/MediaBox[0 0 595.28 841.89]'.allMatches(text), hasLength(2));
    for (final jpeg in jpegs) {
      expect(
        text,
        contains('stream\n${latin1.decode(jpeg)}\nendstream'),
      );
    }
  });

  test('its table says where every object begins', () {
    final table = int.parse(
      RegExp(r'startxref\n(\d+)').firstMatch(text)!.group(1)!,
    );
    expect(text.substring(table), startsWith('xref\n'));
    final entries = RegExp(
      r'(\d{10}) 00000 n',
    ).allMatches(text.substring(table)).toList();
    expect(entries, hasLength(9));
    for (final (index, entry) in entries.indexed) {
      expect(
        text.substring(int.parse(entry.group(1)!)),
        startsWith('${index + 1} 0 obj\n'),
      );
    }
  });

  test('the title is one in any script', () {
    // UTF-16 with its mark, as PDF wants it.
    expect(text, contains('/Title<feff00470061006c00610020d83ddc27>'));
  });
}
