import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/logic/apple_moments.dart';
import 'package:lotti/utils/platform.dart' as platform;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late AppleMoments moments;
  late List<String> calls;

  /// The number of the last pick, and the moment it asked for.
  late int number;
  late String? suggestion;

  AppleMoment read(Map<String, Object?> moment) =>
      AppleMoment.fromChannel(moment);

  void answer(Object? Function() reply) =>
      messenger.setMockMethodCallHandler(AppleMoments.channel, (call) async {
        calls.add(call.method);
        if (call.arguments case {
          'number': final int asked,
          'suggestion': final String? about,
        }) {
          number = asked;
          suggestion = about;
        }
        return reply();
      });

  /// What the picker sends once something is picked in it.
  Future<void> send(String method, [Object? arguments]) =>
      messenger.handlePlatformMessage(
        AppleMoments.channel.name,
        AppleMoments.channel.codec.encodeMethodCall(
          MethodCall(method, arguments),
        ),
        (_) {},
      );

  setUp(() {
    moments = AppleMoments();
    calls = [];
    final original = platform.isIOS;
    platform.isIOS = true;
    addTearDown(() {
      platform.isIOS = original;
      messenger.setMockMethodCallHandler(AppleMoments.channel, null);
      AppleMoments.channel.setMethodCallHandler(null);
    });
  });

  test('is supported only where iOS says so', () async {
    // An iOS without our channel.
    expect(await moments.isSupported(), isFalse);
    answer(() => true);
    expect(await moments.isSupported(), isTrue);

    // Other platforms are not even asked.
    platform.isIOS = false;
    calls.clear();
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(await container.read(momentsSupportedProvider.future), isFalse);
    expect(calls, isEmpty);
  });

  test('reads all there is of a moment, passing over what it does not '
      'know', () {
    final at = DateTime(2026, 7, 16, 18, 35);
    final moment = read({
      'title': ' Evening at the launch pad ',
      'from': DateTime(2026, 7, 16, 18, 30).millisecondsSinceEpoch,
      'to': DateTime(2026, 7, 16, 21).millisecondsSinceEpoch,
      'photos': [
        {'path': '/tmp/a.heic', 'at': at.millisecondsSinceEpoch},
        {'path': '/tmp/b.jpg'},
        {'path': '/tmp/c.mov', 'video': true},
        {'missing': true},
      ],
      'places': [
        {'name': 'Ice pad 4'},
        {'name': 'Harbour', 'latitude': 64.18, 'longitude': -51.72},
        {'name': 'Ice pad 4', 'latitude': 1.0, 'longitude': 2.0},
      ],
      'people': ['Pip', 'Pip', 'Skua', 7],
      'heard': [
        {'title': 'Slow Tide', 'by': 'The Rockhoppers'},
        {'title': 'Slow Tide', 'by': 'The Rockhoppers'},
        {'title': 'Krill Hour'},
        <String, Object?>{},
      ],
      'workouts': [
        {'name': 'Waddling', 'metres': 5200, 'seconds': 2520},
        <String, Object?>{},
      ],
      'steps': 8214,
      'mood': 'pleasant',
      'smell': 'krill',
    });
    expect(moment.title, 'Evening at the launch pad');
    expect(moment.from, DateTime(2026, 7, 16, 18, 30));
    expect(moment.to, DateTime(2026, 7, 16, 21));
    expect(moment.photos, [
      (path: '/tmp/a.heic', at: at, isVideo: false),
      (path: '/tmp/b.jpg', at: null, isVideo: false),
      (path: '/tmp/c.mov', at: null, isVideo: true),
    ]);
    expect(moment.missingPhotos, 1);
    expect(moment.places, ['Ice pad 4', 'Harbour']);
    expect(moment.coordinates, (latitude: 64.18, longitude: -51.72));
    expect(moment.people, ['Pip', 'Skua']);
    expect(moment.heard, ['Slow Tide, The Rockhoppers', 'Krill Hour']);
    expect(moment.workouts, [
      (
        name: 'Waddling',
        metres: 5200.0,
        duration: const Duration(minutes: 42),
      ),
      (name: null, metres: null, duration: null),
    ]);
    expect(moment.steps, 8214);
    expect(moment.mood, MomentMood.pleasant);
    expect(moment.question, isNull);
  });

  test('reads a moment with nothing in it, and a mood of a newer iOS', () {
    final moment = read({'mood': 'ecstatic'});
    expect(moment.title, isEmpty);
    expect(moment.from, isNull);
    expect(moment.photos, isEmpty);
    expect(moment.coordinates, isNull);
    expect(moment.steps, 0);
    expect(moment.mood, isNull);
    expect(
      read({'question': ' Who helped? '}).question,
      'Who helped?',
    );
  });

  test('answers what is picked, and only that', () async {
    answer(() => true);
    final picked = moments.pick();
    await pumpEventQueue();
    await send('somethingElse');
    await send('picked', {'pick': number, 'title': 'Ice walk'});
    expect((await picked)!.title, 'Ice walk');
    // Nobody waits for another one.
    await send('picked', {'pick': number, 'title': 'Fish market'});
  });

  test('one that was closed without a choice ends with the next', () async {
    answer(() => true);
    final closed = moments.pick();
    final picked = moments.pick();
    expect(await closed, isNull);
    await send('picked', {'pick': number, 'title': 'Ice walk'});
    expect((await picked)!.title, 'Ice walk');
    expect(calls, ['pick', 'pick']);
  });

  test('a slow answer to an earlier one is not taken for the last, and its '
      'photos go', () async {
    final folder = Directory.systemTemp.createTempSync('moment');
    addTearDown(() => folder.deleteSync(recursive: true));
    final copy = File('${folder.path}/a.jpg')..writeAsStringSync('photo');
    answer(() => true);
    final slow = moments.pick();
    await pumpEventQueue();
    final first = number;
    final picked = moments.pick();
    await pumpEventQueue();
    await send('picked', {
      'pick': first,
      'title': 'Fish market',
      'photos': [
        {'path': copy.path},
      ],
    });
    await send('picked', {'pick': number, 'title': 'Ice walk'});
    expect(await slow, isNull);
    expect((await picked)!.title, 'Ice walk');
    while (copy.existsSync()) {
      await pumpEventQueue();
    }
  }, timeout: const Timeout(Duration(seconds: 10)));

  test('is told of a tapped notification, and opens the picker at its '
      'moment', () async {
    var taps = 0;
    moments.listen(() => taps++);
    await send('tapped');
    expect(taps, 1);

    // An iOS that has no such notifications.
    expect(await moments.takeTapped(), isNull);
    answer(() => 'A5A193F6');
    expect(await moments.takeTapped(), 'A5A193F6');
    expect(calls, ['takeTapped']);
    answer(() => true);
    final picked = moments.pick(suggestion: 'A5A193F6');
    await pumpEventQueue();
    expect(suggestion, 'A5A193F6');
    await send('picked', {'pick': number, 'title': 'Ice walk'});
    expect((await picked)!.title, 'Ice walk');
    // Also after a pick.
    await send('tapped');
    expect(taps, 2);
  });

  test('says when the picker cannot be opened, and can be asked '
      'again', () async {
    answer(() => false);
    await expectLater(moments.pick(), throwsStateError);
    answer(() => true);
    final picked = moments.pick();
    await pumpEventQueue();
    await send('picked', {'pick': number, 'title': 'Ice walk'});
    expect((await picked)!.title, 'Ice walk');
  });

  test('deletes the copies of the photos, also those already gone', () async {
    final folder = Directory.systemTemp.createTempSync('moment');
    addTearDown(() => folder.deleteSync(recursive: true));
    final copy = File('${folder.path}/a.jpg')..writeAsStringSync('photo');
    final video = File('${folder.path}/b.mov')..writeAsStringSync('video');
    File('${video.path}.jpg').writeAsStringSync('picture');
    await moments.discard(
      AppleMoment(
        title: '',
        photos: [
          (path: '${folder.path}/gone.jpg', at: null, isVideo: false),
          (path: copy.path, at: null, isVideo: false),
          (path: video.path, at: null, isVideo: true),
        ],
      ),
    );
    // The preview picture of the video goes with it.
    expect(folder.listSync(), isEmpty);
  });
}
