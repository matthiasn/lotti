import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/logic/media/open_video.dart';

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
}
