import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/logic/media/open_video.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_video.dart';
import '../../helpers/fallbacks.dart';

void main() {
  setUpAll(registerAllFallbackValues);
  tearDown(OpenVideo.close);

  test('opening another video closes the one before', () async {
    final first = FakeVideoPlayer();
    final second = FakeVideoPlayer();
    final closed = <String>[];

    OpenVideo.opened(first, onClosed: () => closed.add('first'));
    OpenVideo.opened(second, onClosed: () => closed.add('second'));

    expect(closed, ['first']);
    expect(first.disposed, isTrue);
    expect(second.disposed, isFalse);
  });

  test('closing disposes the open player, once', () async {
    final player = FakeVideoPlayer();
    var closed = 0;
    OpenVideo.opened(player, onClosed: () => closed++);

    await OpenVideo.close();
    await OpenVideo.close();

    expect(closed, 1);
    expect(player.disposed, isTrue);
  });

  test('closing waits for every player that is still going away', () async {
    final leaving = [Completer<void>(), Completer<void>()];
    for (final gone in leaving) {
      final player = FakeVideoPlayer();
      when(player.dispose).thenAnswer((_) => gone.future);
      OpenVideo.opened(player, onClosed: () {});
    }
    var closed = false;
    unawaited(OpenVideo.close());
    final waiting = OpenVideo.close().then((_) => closed = true);

    leaving.last.complete();
    await pumpEventQueue();
    expect(closed, isFalse);

    leaving.first.complete();
    await waiting;
    expect(closed, isTrue);
  });
}
