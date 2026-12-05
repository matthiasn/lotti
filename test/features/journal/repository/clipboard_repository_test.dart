import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/journal/repository/clipboard_repository.dart';
import 'package:riverpod/riverpod.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the reader returns the image pasteboard hands over', () async {
    final png = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 1, 2]);
    const channel = MethodChannel('pasteboard');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          ..setMockMethodCallHandler(
            channel,
            (call) async => call.method == 'image' ? png : null,
          );
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(await container.read(clipboardImageReaderProvider)(), png);
  });
}
