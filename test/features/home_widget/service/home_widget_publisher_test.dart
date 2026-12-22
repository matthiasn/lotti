import 'dart:async';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/home_widget/model/home_widget_snapshot.dart';
import 'package:lotti/features/home_widget/service/companion_portrait.dart';
import 'package:lotti/features/home_widget/service/home_widget_publisher.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import '../../../mocks/mocks.dart';
import '../test_bridge.dart';

HomeWidgetSnapshot _snapshot(int due) => HomeWidgetSnapshot(
  days: [
    HomeWidgetDay(
      day: '2024-03-15',
      tasks: const [],
      dueCount: due,
      overdueCount: 0,
      habitsDone: 0,
      habitsTotal: 0,
    ),
  ],
  labels: const {},
);

void main() {
  late FakeHomeWidgetBridge bridge;
  late List<Object> errors;
  late int due;
  late int builds;

  setUp(() {
    bridge = FakeHomeWidgetBridge();
    errors = [];
    due = 1;
    builds = 0;
  });

  HomeWidgetPublisher publisher() => HomeWidgetPublisher(
    bridge: bridge,
    onError: (error, _) => errors.add(error),
    build: () async {
      builds++;
      return _snapshot(due);
    },
  );

  test('a burst of changes becomes one write and one reload per widget', () {
    fakeAsync((async) {
      publisher()
        ..schedule()
        ..schedule();
      async.elapse(const Duration(seconds: 1));
      expect(builds, 0);

      async.elapse(const Duration(seconds: 1));

      expect(builds, 1);
      expect(bridge.appGroupId, homeWidgetAppGroupId);
      expect(bridge.saved.single, contains('"dueCount":1'));
      expect(bridge.reloaded, homeWidgetKinds);
    });
  });

  test('an unchanged snapshot is not written or reloaded again', () async {
    final subject = publisher();
    await subject.publish();
    await subject.publish();
    due = 2;
    await subject.publish();

    expect(bridge.saved, hasLength(2));
    expect(bridge.reloaded, hasLength(2 * homeWidgetKinds.length));
  });

  test('a failed write is reported and tried again next time', () async {
    final subject = publisher();
    bridge.saveError = PlatformException(code: 'no-group');

    await subject.publish();
    bridge.saveError = null;
    await subject.publish();

    expect(errors, hasLength(1));
    expect(bridge.saved, hasLength(1));
  });

  test('a refresh that fails takes the old snapshot away', () async {
    final subject = publisher();
    await subject.publish();
    bridge.reloaded.clear();

    due = 2;
    bridge.saveError = PlatformException(code: 'no-group');
    await subject.publish();

    // Nothing stale is left for the widgets, and they are told.
    expect(bridge.cleared, [homeWidgetSnapshotKey]);
    expect(bridge.reloaded, homeWidgetKinds);

    // The same numbers as before the failure are written again.
    bridge.saveError = null;
    due = 1;
    await subject.publish();
    expect(bridge.saved, hasLength(2));
  });

  test('a snapshot that cannot be taken away either is reported', () async {
    final subject = publisher();
    bridge
      ..saveError = PlatformException(code: 'no-group')
      ..clearError = PlatformException(code: 'no-group');

    await subject.publish();

    expect(errors, hasLength(2));
    expect(bridge.cleared, isEmpty);
  });

  test('each portrait is filed for the widgets, with one reload', () async {
    await publisher().publishPortraits(
      (portrait) async => Uint8List.fromList([portrait.index]),
    );

    expect(bridge.appGroupId, homeWidgetAppGroupId);
    expect(bridge.images, {
      'companion_companion': [0],
      'companion_voice': [1],
      'companion_note': [2],
      'companion_photo': [3],
      'companion_task': [4],
    });
    expect(bridge.reloaded, homeWidgetKinds);
  });

  test('no portraits takes the filed ones away', () async {
    final subject = publisher();
    await subject.publishPortraits((_) async => Uint8List(1));

    await subject.publishPortraits(null);

    expect(bridge.images, isEmpty);
    expect(bridge.cleared, hasLength(CompanionPortrait.values.length));
    expect(bridge.reloaded, hasLength(2 * homeWidgetKinds.length));
  });

  test('a portrait that cannot be drawn is reported', () async {
    await publisher().publishPortraits(
      (_) async => throw StateError('rig'),
    );

    expect(errors.single, isA<StateError>());
    expect(bridge.images, isEmpty);
  });

  test('a publisher disposed while she is drawn writes nothing more', () async {
    final subject = publisher();
    final drawn = Completer<Uint8List>();
    final done = subject.publishPortraits((_) => drawn.future);
    await pumpEventQueue();

    subject.dispose();
    drawn.complete(Uint8List(1));
    await done;

    expect(bridge.images, isEmpty);
    expect(bridge.reloaded, isEmpty);
    expect(errors, isEmpty);
  });

  test('a retiring publisher takes its snapshot away and stops', () async {
    final subject = publisher();
    await subject.publish();
    bridge.reloaded.clear();

    await subject.retire();
    due = 2;
    await subject.publish();

    expect(bridge.cleared, [homeWidgetSnapshotKey]);
    expect(bridge.reloaded, homeWidgetKinds);
    expect(bridge.saved, hasLength(1));
  });

  test('a slow retirement cannot clear what the next publisher wrote', () {
    fakeAsync((async) {
      final building = Completer<HomeWidgetSnapshot>();
      final leaving = HomeWidgetPublisher(
        bridge: bridge,
        onError: (error, _) => errors.add(error),
        build: () => building.future,
      )..publish();
      async.flushMicrotasks();

      // The host leaves while its build is still out; the next one starts
      // and its debounce runs out long before that build returns.
      leaving.retire();
      final next = publisher()..schedule();
      async.elapse(const Duration(seconds: 5));
      expect(bridge.saved, isEmpty);

      building.complete(_snapshot(9));
      async.flushMicrotasks();

      // Retired first, then written: the snapshot is the next publisher's.
      expect(bridge.cleared, [homeWidgetSnapshotKey]);
      expect(bridge.saved, hasLength(1));
      expect(bridge.data[homeWidgetSnapshotKey], contains('"dueCount":1'));

      // An unchanged publish skips the write, and the snapshot is still there.
      next.publish();
      async.flushMicrotasks();
      expect(bridge.saved, hasLength(1));
      expect(bridge.data[homeWidgetSnapshotKey], contains('"dueCount":1'));
      expect(errors, isEmpty);
    });
  });

  test('a snapshot that cannot be retired is reported', () async {
    final subject = publisher();
    bridge.clearError = PlatformException(code: 'no-group');

    await subject.retire();

    expect(errors.single, isA<PlatformException>());
    expect(bridge.reloaded, isEmpty);
  });

  test('a disposed publisher that fails leaves the snapshot alone', () async {
    final building = Completer<HomeWidgetSnapshot>();
    final subject = HomeWidgetPublisher(
      bridge: bridge,
      onError: (error, _) => errors.add(error),
      build: () => building.future,
    );
    final done = subject.publish();
    await pumpEventQueue();

    subject.dispose();
    building.completeError(StateError('closed'));
    await done;

    // Reported, but what a successor has written since is not cleared.
    expect(errors.single, isA<StateError>());
    expect(bridge.cleared, isEmpty);
    expect(bridge.reloaded, isEmpty);
  });

  test(
    'a widget that cannot be reloaded does not hold back the others',
    () async {
      bridge.reloadFailing = homeWidgetKinds.first;

      await publisher().publishPortraits(null);

      expect(bridge.reloaded, homeWidgetKinds);
      expect(errors.single, isA<StateError>());
    },
  );

  test('a publisher disposed while it reloads stops there', () async {
    bridge.reloadGate = Completer<void>();
    final subject = publisher();
    final done = subject.publish();
    await pumpEventQueue();
    expect(bridge.reloaded, [homeWidgetKinds.first]);

    subject.dispose();
    bridge.reloadGate!.complete();
    await done;

    expect(bridge.reloaded, [homeWidgetKinds.first]);
    expect(errors, isEmpty);
  });

  test('a publisher disposed while it sets up writes nothing', () async {
    for (final start in <Future<void> Function(HomeWidgetPublisher)>[
      (subject) => subject.publish(),
      (subject) => subject.publishPortraits(null),
      (subject) => subject.publishPortraits((_) async => Uint8List(1)),
    ]) {
      final subject = publisher();
      bridge.groupGate = Completer<void>();
      final done = start(subject);
      await pumpEventQueue();

      subject.dispose();
      bridge.groupGate!.complete();
      await done;
    }

    expect(bridge.saved, isEmpty);
    expect(bridge.images, isEmpty);
    expect(bridge.cleared, isEmpty);
    expect(bridge.reloaded, isEmpty);
    expect(errors, isEmpty);
  });

  test('the plugin bridge passes each call on to the plugin', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const channel = MethodChannel('home_widget');
    final calls = <MethodCall>[];
    final stored = <Object?, Object?>{};
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      final arguments = call.arguments;
      switch (call.method) {
        case 'initiallyLaunchedFromHomeWidget':
          return 'lotti://habits?homeWidget';
        case 'getWidgetData':
          return stored[(arguments as Map)['id']];
        case 'saveWidgetData':
          stored[(arguments as Map)['id']] = arguments['data'];
      }
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final directory = Directory.systemTemp.createTempSync('home_widget_test');
    addTearDown(() => directory.deleteSync(recursive: true));
    final original = PathProviderPlatform.instance;
    final paths = MockPathProviderPlatform();
    when(paths.getApplicationSupportPath).thenAnswer(
      (_) async => directory.path,
    );
    PathProviderPlatform.instance = paths;
    addTearDown(() => PathProviderPlatform.instance = original);
    const subject = PluginHomeWidgetBridge();

    await subject.setAppGroupId(homeWidgetAppGroupId);
    await subject.saveData(homeWidgetSnapshotKey, '{}');
    await subject.saveImage('companion_voice', Uint8List.fromList([1, 2]));
    final picture = File('${directory.path}/home_widget/companion_voice.png');
    expect(picture.readAsBytesSync(), [1, 2]);
    await subject.clear('companion_voice');
    await subject.reload('LottiTasks');
    final launch = await subject.initialLaunchUri();

    expect(launch, Uri.parse('lotti://habits?homeWidget'));
    // Clearing a portrait takes its file with it.
    expect(picture.existsSync(), isFalse);
    expect(stored['companion_voice'], isNull);
    expect(calls.map((call) => call.method), [
      'setAppGroupId',
      'saveWidgetData',
      'saveWidgetData',
      'getWidgetData',
      'saveWidgetData',
      'updateWidget',
      'initiallyLaunchedFromHomeWidget',
    ]);
    expect(calls[0].arguments, {'groupId': homeWidgetAppGroupId});
    expect(
      (calls[1].arguments as Map)['data'],
      '{}',
    );
    expect((calls[4].arguments as Map)['data'], isNull);
    expect((calls[5].arguments as Map)['ios'], 'LottiTasks');
    expect(subject.clicks, isA<Stream<Uri?>>());
  });

  test('nothing is built or written after dispose', () {
    fakeAsync((async) {
      publisher()
        ..schedule()
        ..dispose()
        ..schedule()
        ..publish()
        ..publishPortraits((_) async => Uint8List(1));
      async.elapse(const Duration(seconds: 5));

      expect(builds, 0);
      expect(bridge.saved, isEmpty);
      expect(bridge.images, isEmpty);
    });
  });
}
