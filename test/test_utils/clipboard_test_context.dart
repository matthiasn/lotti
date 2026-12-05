import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

TestDefaultBinaryMessenger get _messenger =>
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

/// Records the text of every `Clipboard.setData` until the current test ends.
List<String> recordClipboardText() {
  final written = <String>[];
  _messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'Clipboard.setData') {
      written.add((call.arguments as Map<Object?, Object?>)['text']! as String);
    }
    return null;
  });
  addTearDown(
    () => _messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
  return written;
}

/// Records every call on `package:pasteboard`'s channel (`writeImage`,
/// `writeFiles`, …) until the current test ends.
List<MethodCall> recordPasteboardCalls() {
  const channel = MethodChannel('pasteboard');
  final calls = <MethodCall>[];
  _messenger.setMockMethodCallHandler(channel, (call) async {
    calls.add(call);
    return null;
  });
  addTearDown(() => _messenger.setMockMethodCallHandler(channel, null));
  return calls;
}
