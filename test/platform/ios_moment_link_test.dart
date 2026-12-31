import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Apple's notification opens Lotti by a link that is spelled out in three
/// places. Where they differ, a tap on it opens the browser.
void main() {
  test('the link of the journaling notification is the same everywhere', () {
    final url = Uri.parse(
      RegExp(r'<key>JSNotificationURLFormat</key>\s*<string>([^<]+)</string>')
          .firstMatch(File('ios/Runner/Info.plist').readAsStringSync())!
          .group(1)!,
    );
    expect(url.scheme, 'https');
    expect(url.queryParameters, {'suggestion': '{journaling-suggestion-id}'});

    final native = File('ios/Runner/AppleMoments.swift').readAsStringSync();
    expect(native, contains('url.path == "${url.path}"'));
    expect(native, contains(r'$0.name == "suggestion"'));

    for (final name in ['Runner', 'RunnerDebug', 'RunnerRelease']) {
      expect(
        File('ios/Runner/$name.entitlements').readAsStringSync(),
        contains('<string>applinks:${url.host}</string>'),
        reason: name,
      );
    }
  });
}
