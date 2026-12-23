import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/front_agent/state/front_listen_on_open.dart';

void main() {
  test('nothing is asked until someone asks', () {
    expect(FrontListenOnOpen().take(), isFalse);
  });

  test('a request is used up by the first chat that takes it', () {
    final listen = FrontListenOnOpen()..request();

    expect(listen.take(), isTrue);
    // A second chat, or the same one rebuilt, must not start recording.
    expect(listen.take(), isFalse);
  });

  test('a withdrawn request is gone', () {
    final listen = FrontListenOnOpen()
      ..request()
      ..clear();

    expect(listen.take(), isFalse);
  });

  test('one request object serves a whole scope', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    container.read(frontListenOnOpenProvider).request();

    expect(container.read(frontListenOnOpenProvider).take(), isTrue);
  });
}
