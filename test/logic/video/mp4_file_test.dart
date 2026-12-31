import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/logic/video/mp4_file.dart';

import 'mp4_reader.dart';

void main() {
  final sequence = Uint8List.fromList([0x67, 66, 0xC0, 40, 1]);
  final pictures = Uint8List.fromList([0x68, 2]);
  final samples = <VideoSample>[
    (nal: Uint8List.fromList([0x65, 1, 2, 3]), isWhole: true),
    (nal: Uint8List.fromList([0x41, 4]), isWhole: false),
    (nal: Uint8List.fromList([0x65, 5, 6]), isWhole: true),
  ];
  final file = mp4Of(
    samples,
    sequence: sequence,
    pictures: pictures,
    width: 90,
    height: 160,
    framesPerSecond: 30,
  );

  test('begins with what a player needs, so that it can start at once', () {
    expect(
      [for (final (type, _) in mp4Boxes(file)) type],
      ['ftyp', 'moov', 'mdat'],
    );
  });

  test('says how large and how long it is', () {
    final video = readMp4(file);
    expect((video.width, video.height), (90, 160));
    expect(video.seconds, closeTo(0.1, 0.001));
  });

  test('has every picture where it says, and which ones are whole', () {
    final video = readMp4(file);
    expect(video.samples, [for (final sample in samples) sample.nal]);
    expect(video.whole, [1, 3]);
  });

  test('says nothing of when or by what it was made', () {
    final text = latin1.decode(file);
    expect(text, isNot(contains('udta')));
    // Every time in it is zero.
    final head = ByteData.sublistView(mp4Box(file, ['moov', 'mvhd']));
    expect((head.getUint32(4), head.getUint32(8)), (0, 0));
  });
}
