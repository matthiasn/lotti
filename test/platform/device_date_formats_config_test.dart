import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/utils/device_region.dart';

/// The native sides of `DeviceRegion.dateFormats`, checked against the real
/// sources. Dart falls back silently when one is missing or answers without
/// one of the patterns, so a renamed key would bring back American dates
/// without a single error.
void main() {
  const runner = 'android/app/src/main/kotlin/com/matthiasn/lotti';
  final sides = {
    'macOS': (
      'macos/Runner/DeviceRegion.swift',
      'macos/Runner/MainFlutterWindow.swift',
      'DeviceRegion.register',
    ),
    'iOS': (
      'ios/Runner/DeviceRegion.swift',
      'ios/Runner/AppDelegate.swift',
      'DeviceRegion.register',
    ),
    'Android': (
      '$runner/DeviceRegionPlugin.kt',
      '$runner/MainActivity.kt',
      'DeviceRegionPlugin()',
    ),
  };

  for (final MapEntry(key: platform, value: (source, host, registration))
      in sides.entries) {
    test('$platform answers with every pattern and is registered', () {
      final code = File(source).readAsStringSync();
      expect(code, contains('"$deviceRegionChannelName"'));
      expect(code, contains('"getDateFormats"'));
      for (final key in [
        'locale',
        'date',
        'time',
        'dateTime',
        'longDateTime',
      ]) {
        expect(code, contains('"$key"'));
      }
      expect(File(host).readAsStringSync(), contains(registration));
    });
  }

  test('iOS and macOS compile the file', () {
    for (final platform in ['ios', 'macos']) {
      expect(
        File('$platform/Runner.xcodeproj/project.pbxproj').readAsStringSync(),
        contains('DeviceRegion.swift in Sources */,'),
        reason: platform,
      );
    }
  });
}
