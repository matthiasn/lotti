import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/ui/chat/chat_take_keeper.dart';
import 'package:lotti/utils/platform.dart';

import '../../../../mocks/mocks.dart';

void main() {
  late Directory outer;
  late File wav;
  late List<String> kept;
  Error? encodeError;
  Error? shrinkError;
  void Function()? whileShrinking;

  setUp(() {
    outer = Directory.systemTemp.createTempSync('take-keeper-');
    addTearDown(() => outer.deleteSync(recursive: true));
    final takes = Directory('${outer.path}/takes')..createSync();
    wav = File('${takes.path}/take.wav')..writeAsStringSync('sound');
    kept = [];
    encodeError = null;
    shrinkError = null;
    whileShrinking = null;
  });

  ChatTakeKeeper keeper({
    bool keeps = true,
    int maxReadBytes = 100,
    int maxAndroidEncodeBytes = 100,
  }) => ChatTakeKeeper(
    logger: MockDomainLogger(),
    maxReadBytes: maxReadBytes,
    maxAndroidEncodeBytes: maxAndroidEncodeBytes,
    shrink: ({required inputPath, required outputPath}) async {
      File(outputPath).writeAsStringSync(
        'small ${File(inputPath).readAsStringSync()}',
      );
      whileShrinking?.call();
      if (shrinkError case final error?) throw error;
    },
    encodeM4a: ({required inputPath, required outputPath}) async {
      File(outputPath).writeAsStringSync('half');
      if (encodeError case final error?) throw error;
      File(outputPath).writeAsStringSync(
        'm4a of ${File(inputPath).readAsStringSync()}',
      );
    },
    keep: (path) async {
      kept.add('${path.split('/').last}: ${File(path).readAsStringSync()}');
      return keeps;
    },
  );

  Map<String, String> files() => {
    for (final entity in outer.listSync(recursive: true))
      if (entity is File)
        entity.path.substring(outer.path.length + 1): entity.readAsStringSync(),
  };

  group('before reading', () {
    test('a short WAV stays as it is', () async {
      await keeper(maxReadBytes: 5).shrinkLong(wav.path);
      expect(files(), {'takes/take.wav': 'sound'});
    });

    test('a long one is made smaller in its place', () async {
      await keeper(maxReadBytes: 4).shrinkLong(wav.path);
      expect(files(), {'takes/take.wav': 'small sound'});
    });

    test('a long one that cannot be is left as it is', () async {
      shrinkError = StateError('no room');
      await keeper(maxReadBytes: 4).shrinkLong(wav.path);
      expect(files(), {'takes/take.wav': 'sound'});
    });

    test('one deleted meanwhile does not come back', () async {
      whileShrinking = () => wav.deleteSync();
      await keeper(maxReadBytes: 4).shrinkLong(wav.path);
      expect(files(), isEmpty);
    });
  });

  test('a WAV is kept as M4A, and no copy is left', () async {
    expect(await keeper().keepFailed(wav.path), isTrue);
    expect(kept, ['take.m4a: m4a of sound']);
    expect(files(), isEmpty);
  });

  test('an M4A is kept as it is', () async {
    final m4a = wav.renameSync('${wav.parent.path}/take.m4a');
    expect(await keeper().keepFailed(m4a.path), isTrue);
    expect(kept, ['take.m4a: sound']);
  });

  test('an M4A the journal refuses is set aside', () async {
    expect(await keeper(keeps: false).keepFailed(wav.path), isFalse);
    expect(files(), {'lotti_unsaved_take.m4a': 'm4a of sound'});
  });

  test('a WAV that cannot be encoded is set aside, without the half-made '
      'M4A', () async {
    encodeError = StateError('no encoder');
    expect(await keeper().keepFailed(wav.path), isFalse);
    expect(kept, isEmpty);
    expect(files(), {'lotti_unsaved_take.wav': 'sound'});
  });

  test('a host is handed the M4A in place of the WAV', () async {
    final path = await keeper().handOver(wav.path, wanted: () => true);
    expect(path, endsWith('/takes/take.m4a'));
    expect(files(), {'takes/take.m4a': 'm4a of sound'});
  });

  test('a host is handed nothing when encoding fails, and the WAV is set '
      'aside', () async {
    encodeError = StateError('no encoder');
    expect(await keeper().handOver(wav.path, wanted: () => true), isNull);
    expect(files(), {'lotti_unsaved_take.wav': 'sound'});
  });

  for (final encodes in [true, false]) {
    test('a take nobody wants any more leaves nothing, whether it '
        '${encodes ? 'was' : 'could not be'} encoded', () async {
      if (!encodes) encodeError = StateError('no encoder');
      expect(await keeper().handOver(wav.path, wanted: () => false), isNull);
      expect(files(), isEmpty);
    });
  }

  for (final android in [true, false]) {
    test('a take too long for the Android encoder is '
        '${android ? 'set aside whole' : 'encoded elsewhere'}', () async {
      final before = isAndroid;
      addTearDown(() => isAndroid = before);
      isAndroid = android;
      expect(
        await keeper(maxAndroidEncodeBytes: 4).keepFailed(wav.path),
        !android,
      );
      expect(files(), android ? {'lotti_unsaved_take.wav': 'sound'} : isEmpty);
    });
  }
}
